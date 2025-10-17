import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'rent_calculator.dart';
import 'stock_management.dart';
import 'tool_management.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // ✅ Removed the debug banner
      title: 'Rental Shop Management',
      theme: ThemeData(
        brightness: Brightness.dark,  // Enables dark mode
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.black,  // Black background for all pages
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,  // Black AppBar
          titleTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,  // Blue buttons
            foregroundColor: Colors.white,  // White text on buttons
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 5,  // Shadow for depth
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Colors.blueAccent,  // Blue text for text buttons
          ),
        ),
        cardTheme:  CardTheme(
          color: Colors.grey[900],  // Dark grey cards for visibility
          elevation: 5,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),  // White text by default
          titleMedium: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[800],  // Dark grey input fields
          labelStyle: const TextStyle(color: Colors.white70),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.blueAccent),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
          ),
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/rent': (context) => RentCalculatorPage(),
        '/stock': (context) => StockManagementPage(),
        '/tools': (context) => ToolManagementPage(),
      },
    );
  }
}
