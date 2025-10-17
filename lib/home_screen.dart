import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Rental Shop Management"),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildModernButton(
              context,
              label: "Rent Calculator",
              icon: Icons.calculate,
              onPressed: () {
                Navigator.pushNamed(context, '/rent');
              },
            ),
            const SizedBox(height: 20),
            _buildModernButton(
              context,
              label: "Stock Management",
              icon: Icons.inventory,
              onPressed: () {
                Navigator.pushNamed(context, '/stock');
              },
            ),
            const SizedBox(height: 20),
            _buildModernButton(
              context,
              label: "Tool Management",
              icon: Icons.build,
              onPressed: () {
                Navigator.pushNamed(context, '/tools');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernButton(BuildContext context, {required String label, required IconData icon, required VoidCallback onPressed}) {
    return ElevatedButton.icon(
      icon: Icon(icon, color: Colors.white),
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: 10,
      ),
    );
  }
}