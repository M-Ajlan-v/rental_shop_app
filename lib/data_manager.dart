import 'package:shared_preferences/shared_preferences.dart';

class DataManager {
  // Helper to get SharedPreferences instance (reuse to avoid bugs)
  static Future<SharedPreferences> _getPrefs() async => await SharedPreferences.getInstance();

  // Get list of all tool names
  static Future<List<String>> getTools() async {
    final prefs = await _getPrefs();
    return prefs.getStringList('tools') ?? [];
  }

  // Save list of tool names
  static Future<void> saveTools(List<String> tools) async {
    final prefs = await _getPrefs();
    await prefs.setStringList('tools', tools);
  }

  // Get rent for a tool
  static Future<int> getRent(String tool) async {
    final prefs = await _getPrefs();
    return prefs.getInt('rent_$tool') ?? 0;
  }

  // Set rent for a tool
  static Future<void> setRent(String tool, int rent) async {
    final prefs = await _getPrefs();
    await prefs.setInt('rent_$tool', rent);
  }

  // Get total stock for a tool
  static Future<int> getTotalStock(String tool) async {
    final prefs = await _getPrefs();
    return prefs.getInt('totalStock_$tool') ?? 0;
  }

  // Set total stock for a tool
  static Future<void> setTotalStock(String tool, int total) async {
    final prefs = await _getPrefs();
    await prefs.setInt('totalStock_$tool', total);
  }

  // Get available (current) stock for a tool
  static Future<int> getCurrentStock(String tool) async {
    final prefs = await _getPrefs();
    return prefs.getInt('currentStock_$tool') ?? 0;
  }

  // Set available (current) stock for a tool
  static Future<void> setCurrentStock(String tool, int current) async {
    final prefs = await _getPrefs();
    await prefs.setInt('currentStock_$tool', current);
  }

  // Create a new tool (prevents duplicates/invalids, sets available = total)
  static Future<void> createTool(String name, int rent, int total) async {
    if (name.isEmpty || rent <= 0 || total <= 0) return; // Prevent invalid inputs
    List<String> tools = await getTools();
    if (tools.contains(name)) return; // Prevent duplicates
    tools.add(name);
    await saveTools(tools);
    await setRent(name, rent);
    await setTotalStock(name, total);
    await setCurrentStock(name, total); // Available starts as total
  }

  // Edit a tool (handles name change, prevents duplicates, adjusts stock if total decreases)
  static Future<void> editTool(String oldName, String newName, int newRent, int newTotal) async {
    if (newName.isEmpty || newRent <= 0 || newTotal <= 0) return; // Prevent invalid
    List<String> tools = await getTools();
    if (newName != oldName && tools.contains(newName)) return; // Prevent duplicate names
    int current = await getCurrentStock(oldName);
    if (newTotal < current) current = newTotal; // Prevent available > total
    if (newName != oldName) {
      tools.remove(oldName);
      tools.add(newName);
      await saveTools(tools);
      // Remove old keys to avoid data leaks
      final prefs = await _getPrefs();
      await prefs.remove('rent_$oldName');
      await prefs.remove('totalStock_$oldName');
      await prefs.remove('currentStock_$oldName');
    }
    await setRent(newName != oldName ? newName : oldName, newRent);
    await setTotalStock(newName != oldName ? newName : oldName, newTotal);
    await setCurrentStock(newName != oldName ? newName : oldName, current);
  }

  // Delete a tool (removes all data)
  static Future<void> deleteTool(String name) async {
    List<String> tools = await getTools();
    if (!tools.contains(name)) return; // Safety check
    tools.remove(name);
    await saveTools(tools);
    final prefs = await _getPrefs();
    await prefs.remove('rent_$name');
    await prefs.remove('totalStock_$name');
    await prefs.remove('currentStock_$name');
  }

  // Update stock (add returned, subtract rented, clamp to 0-total to prevent bugs)
  static Future<void> updateStock(String tool, int rented, int returned) async {
    int current = await getCurrentStock(tool);
    int total = await getTotalStock(tool);
    current += returned - rented;
    if (current < 0) current = 0; // Prevent negative
    if (current > total) current = total; // Prevent exceed total
    await setCurrentStock(tool, current);
  }
}