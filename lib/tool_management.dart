import 'package:flutter/material.dart';
import 'data_manager.dart';

class ToolManagementPage extends StatefulWidget {
  const ToolManagementPage({super.key});

  @override
  _ToolManagementPageState createState() => _ToolManagementPageState();
}

class _ToolManagementPageState extends State<ToolManagementPage> {
  List<String> tools = [];

  @override
  void initState() {
    super.initState();
    loadTools();
  }

  Future<void> loadTools() async {
    tools = await DataManager.getTools();
    setState(() {});
  }

  void createTool() async {
    String name = '';
    String rentStr = '';
    String totalStr = '';
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Create Tool', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Tool Name'),
              onChanged: (v) => name = v,
              style: const TextStyle(color: Colors.white),
            ),
            TextField(
              decoration: const InputDecoration(labelText: 'Daily Rent (₹)'),
              keyboardType: TextInputType.number,
              onChanged: (v) => rentStr = v,
              style: const TextStyle(color: Colors.white),
            ),
            TextField(
              decoration: const InputDecoration(labelText: 'Total Quantity'),
              keyboardType: TextInputType.number,
              onChanged: (v) => totalStr = v,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () async {
              int rent = int.tryParse(rentStr) ?? 0;
              int total = int.tryParse(totalStr) ?? 0;
              await DataManager.createTool(name, rent, total);
              await loadTools();
              Navigator.pop(context);
            },
            child: const Text('Create', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void editTool(String oldName) async {
    TextEditingController nameController = TextEditingController(text: oldName);
    TextEditingController rentController = TextEditingController(text: (await DataManager.getRent(oldName)).toString());
    TextEditingController totalController = TextEditingController(text: (await DataManager.getTotalStock(oldName)).toString());
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Edit Tool', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Tool Name'),
              style: const TextStyle(color: Colors.white),
            ),
            TextField(
              controller: rentController,
              decoration: const InputDecoration(labelText: 'Daily Rent (₹)'),
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
            ),
            TextField(
              controller: totalController,
              decoration: const InputDecoration(labelText: 'Total Quantity'),
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () async {
              String newName = nameController.text;
              int newRent = int.tryParse(rentController.text) ?? 0;
              int newTotal = int.tryParse(totalController.text) ?? 0;
              await DataManager.editTool(oldName, newName, newRent, newTotal);
              await loadTools();
              Navigator.pop(context);
            },
            child: const Text('Update', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void deleteTool(String tool) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Confirm Delete', style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to delete this tool? This cannot be undone.', style: TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await DataManager.deleteTool(tool);
      await loadTools();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tool Management'),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.add_circle),
                label: const Text('Create New Tool'),
                onPressed: createTool,
              ),
              const SizedBox(height: 24),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tools.length,
                itemBuilder: (context, index) {
                  String tool = tools[index];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.build, color: Colors.blueAccent),  // Fixed: Icons.tools to Icons.build
                      title: Text(tool, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blueAccent),
                            onPressed: () => editTool(tool),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => deleteTool(tool),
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