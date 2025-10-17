import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'data_manager.dart';

class RentCalculatorPage extends StatefulWidget {
  const RentCalculatorPage({super.key});

  @override
  _RentCalculatorPageState createState() => _RentCalculatorPageState();
}

class _RentCalculatorPageState extends State<RentCalculatorPage> {
  List<String> tools = [];
  Map<String, int> toolRates = {};
  final Map<String, int> rentedQuantities = {};
  final Map<String, TextEditingController> quantityControllers = {};
  String customerName = '';
  DateTime? startDate;
  DateTime? endDate;
  int discount = 0;
  int oldBalance = 0;

  // Indian number formatter (without ₹ symbol)
  final NumberFormat numberFormatter = NumberFormat.decimalPattern('en_IN');

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    tools = await DataManager.getTools();
    toolRates.clear();
    rentedQuantities.clear();
    quantityControllers.clear();
    for (var tool in tools) {
      toolRates[tool] = await DataManager.getRent(tool);
      rentedQuantities[tool] = 0;
      quantityControllers[tool] = TextEditingController(text: '');
    }
    setState(() {});
  }

  int calculateAmount(String tool) {
    if (startDate != null && endDate != null) {
      int rentedDays = endDate!.difference(startDate!).inDays;
      return (rentedQuantities[tool] ?? 0) * rentedDays * toolRates[tool]!;
    }
    return 0;
  }

  int calculateTotal() {
    int sum = rentedQuantities.keys.fold(0, (sum, tool) => sum + calculateAmount(tool));
    int total = sum - discount + oldBalance;
    print('Calculate Total: sum=$sum, discount=$discount, oldBalance=$oldBalance, total=$total');
    return total;
  }

  Future<void> selectStartDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null && pickedDate != startDate) {
      setState(() {
        startDate = pickedDate;
      });
    }
  }

  Future<void> selectEndDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: startDate ?? DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null && pickedDate != endDate) {
      setState(() {
        endDate = pickedDate;
      });
    }
  }

  void addNewTool() async {
    String newToolName = '';
    String newToolRent = '';
    String newToolTotal = '';
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text("Add New Tool", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: "Tool Name"),
                onChanged: (value) {
                  newToolName = value;
                },
                style: const TextStyle(color: Colors.white),
              ),
              TextField(
                decoration: const InputDecoration(labelText: "Daily Rent"),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  newToolRent = value;
                },
                style: const TextStyle(color: Colors.white),
              ),
              TextField(
                decoration: const InputDecoration(labelText: "Total Quantity"),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  newToolTotal = value;
                },
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel", style: TextStyle(color: Colors.white)),
            ),
            TextButton(
              onPressed: () async {
                if (newToolName.isNotEmpty &&
                    int.tryParse(newToolRent) != null &&
                    int.tryParse(newToolTotal) != null) {
                  await DataManager.createTool(
                    newToolName,
                    int.parse(newToolRent),
                    int.parse(newToolTotal),
                  );
                  await loadData();
                }
                Navigator.pop(context);
              },
              child: const Text("Add", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> generateBill() async {
    if (startDate == null || endDate == null || customerName.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('Error', style: TextStyle(color: Colors.white)),
          content: const Text('Please fill customer name and dates.', style: TextStyle(color: Colors.white)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK', style: TextStyle(color: Colors.white))),
          ],
        ),
      );
      return;
    }
    int rentedDays = endDate!.difference(startDate!).inDays;
    if (rentedDays <= 0) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('Error', style: TextStyle(color: Colors.white)),
          content: const Text('End date must be after start date.', style: TextStyle(color: Colors.white)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK', style: TextStyle(color: Colors.white))),
          ],
        ),
      );
      return;
    }

    // Check stock availability
    bool canRent = true;
    for (var tool in tools) {
      int qty = rentedQuantities[tool] ?? 0;
      if (qty > 0) {
        int available = await DataManager.getCurrentStock(tool);
        if (qty > available) {
          canRent = false;
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: Colors.grey[900],
              title: const Text('Stock Error', style: TextStyle(color: Colors.white)),
              content: Text('Not enough stock for $tool. Available: $available', style: const TextStyle(color: Colors.white)),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK', style: TextStyle(color: Colors.white))),
              ],
            ),
          );
          break;
        }
      }
    }
    if (!canRent) return;

    // Debug: Print rented quantities
    print('Rented Quantities: $rentedQuantities');

    // Check if any tools are selected
    final selectedTools = tools.where((tool) => (rentedQuantities[tool] ?? 0) > 0).toList();
    if (selectedTools.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('Error', style: TextStyle(color: Colors.white)),
          content: const Text('No tools selected with quantity greater than 0.', style: TextStyle(color: Colors.white)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK', style: TextStyle(color: Colors.white))),
          ],
        ),
      );
      return;
    }

    // Generate PDF
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'To: $customerName',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16),
              ),
              pw.Text(
                'Rented: ${DateFormat('dd-MM-yyyy').format(startDate!)}',
                style: pw.TextStyle(fontSize: 16),
              ),
              pw.Text(
                'Return: ${DateFormat('dd-MM-yyyy').format(endDate!)}',
                style: pw.TextStyle(fontSize: 16),
              ),
              pw.Text(
                'Duration: $rentedDays days',
                style: pw.TextStyle(fontSize: 16),
              ),
              pw.SizedBox(height: 10),
              pw.Table.fromTextArray(
                headers: ['Tools', 'Qty', 'Rent', 'Days', 'Amount'],
                headerStyle: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                cellStyle: pw.TextStyle(fontSize: 16),
                data: tools.where((tool) => (rentedQuantities[tool] ?? 0) > 0).map((tool) {
                  int qty = rentedQuantities[tool]!;
                  int rent = toolRates[tool]!;
                  int amount = qty * rent * rentedDays;
                  return [tool, qty.toString(), numberFormatter.format(rent), rentedDays.toString(), numberFormatter.format(amount)];
                }).toList(),
              ),
              pw.SizedBox(height: 10),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'Discount: -${numberFormatter.format(discount)}',
                  style: pw.TextStyle(fontSize: 16),
                ),
              ),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'Old Balance: +${numberFormatter.format(oldBalance)}',
                  style: pw.TextStyle(fontSize: 16),
                ),
              ),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'Total: ${numberFormatter.format(calculateTotal())}',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 20),
                ),
              ),
            ],
          );
        },
      ),
    );

    // Save and share PDF
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/bill_${customerName}_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File(path);
    await file.writeAsBytes(await pdf.save());
    await Share.shareXFiles([XFile(path)], text: 'Your rental bill');

    // Reset fields and controllers
    setState(() {
      rentedQuantities.clear();
      for (var tool in tools) {
        quantityControllers[tool]?.text = '';
        rentedQuantities[tool] = 0;
      }
      discount = 0;
      oldBalance = 0;
      customerName = '';
      startDate = null;
      endDate = null;
    });
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Success', style: TextStyle(color: Colors.white)),
        content: const Text('Bill generated successfully.', style: TextStyle(color: Colors.white)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK', style: TextStyle(color: Colors.white))),
        ],
      ),
    );
  }

  @override
  void dispose() {
    quantityControllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Rent Calculator", style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Customer Name Row
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        labelText: 'Customer Name',
                        prefixIcon: Icon(Icons.person, color: Colors.blueAccent),
                      ),
                      onChanged: (value) {
                        setState(() {
                          customerName = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Dates Row
              Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      icon: const Icon(Icons.calendar_today, color: Colors.blueAccent),
                      label: Text(
                        startDate == null ? 'Start Date' : DateFormat('dd-MM-yyyy').format(startDate!),
                      ),
                      onPressed: selectStartDate,
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.grey[800],
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextButton.icon(
                      icon: const Icon(Icons.calendar_month, color: Colors.blueAccent),
                      label: Text(
                        endDate == null ? 'End Date' : DateFormat('dd-MM-yyyy').format(endDate!),
                      ),
                      onPressed: selectEndDate,
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.grey[800],
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Discount and Old Balance Row
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        labelText: 'Discount',
                        prefixIcon: Icon(Icons.discount, color: Colors.blueAccent),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        setState(() {
                          discount = int.tryParse(value) ?? 0;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        labelText: 'Old Balance',
                        prefixIcon: Icon(Icons.add_circle, color: Colors.blueAccent),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        setState(() {
                          oldBalance = int.tryParse(value) ?? 0;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Buttons Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text("Add New Tool"),
                      onPressed: addNewTool,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.receipt),
                      label: const Text("Generate Bill"),
                      onPressed: generateBill,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Tools Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.8,
                ),
                itemCount: tools.length,
                itemBuilder: (context, index) {
                  String tool = tools[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            tool,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: 'Qty',
                              hintStyle: const TextStyle(color: Colors.white70),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            style: const TextStyle(color: Colors.white),
                            controller: quantityControllers[tool],
                            onChanged: (value) {
                              setState(() {
                                rentedQuantities[tool] = int.tryParse(value) ?? 0;
                                print('Updated $tool: ${rentedQuantities[tool]}');
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}