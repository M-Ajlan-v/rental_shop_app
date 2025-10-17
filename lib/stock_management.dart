import 'package:flutter/material.dart';
import 'data_manager.dart';

class StockManagementPage extends StatefulWidget {
  const StockManagementPage({super.key});

  @override
  _StockManagementPageState createState() => _StockManagementPageState();
}

class _StockManagementPageState extends State<StockManagementPage> {
  final Map<String, int> totalStock = {};
  final Map<String, int> currentStock = {};
  List<String> tools = [];

  @override
  void initState() {
    super.initState();
    loadStock();
  }

  Future<void> loadStock() async {
    tools = await DataManager.getTools();
    totalStock.clear();
    currentStock.clear();
    for (var tool in tools) {
      totalStock[tool] = await DataManager.getTotalStock(tool);
      currentStock[tool] = await DataManager.getCurrentStock(tool);
    }
    setState(() {});
  }

  void updateStock(String tool, int rented, int returned) {
    DataManager.updateStock(tool, rented, returned);
    loadStock();
  }

  void showInputDialog(String tool) {
    final rentedController = TextEditingController();
    final returnedController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: Text('$tool - Update Stock', style: const TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: rentedController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Rented Quantity'),
                style: const TextStyle(color: Colors.white),
              ),
              TextField(
                controller: returnedController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Returned Quantity'),
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                int rented = int.tryParse(rentedController.text) ?? 0;
                int returned = int.tryParse(returnedController.text) ?? 0;
                int available = await DataManager.getCurrentStock(tool);
                int total = await DataManager.getTotalStock(tool);
                if (available - rented < 0 || available + returned > total) {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: Colors.grey[900],
                      title: const Text('Error', style: TextStyle(color: Colors.white)),
                      content: const Text('Invalid quantities: Cannot go negative or exceed total.', style: TextStyle(color: Colors.white)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('OK', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                  return;
                }
                updateStock(tool, rented, returned);
                Navigator.pop(context);
              },
              child: const Text('Update', style: TextStyle(color: Colors.white)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Stock Management"),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Update Stock',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tools.length,
                itemBuilder: (context, index) {
                  String tool = tools[index];
                  int rentedQty = totalStock[tool]! - currentStock[tool]!;
                  Color titleColor = currentStock[tool]! < 5 ? Colors.red : Colors.white;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Card(
                      child: ListTile(
                        leading: const Icon(Icons.build, color: Colors.blueAccent),
                        title: Text(
                          tool,
                          style: TextStyle(
                            color: titleColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Total: ',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${totalStock[tool]}',
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                const Text(
                                  'Available: ',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${currentStock[tool]}',
                                  style: TextStyle(
                                    color: currentStock[tool]! < 5 ? Colors.red : Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                const Text(
                                  'Rented: ',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '$rentedQty',
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.edit, color: Colors.blueAccent),
                        onTap: () => showInputDialog(tool),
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