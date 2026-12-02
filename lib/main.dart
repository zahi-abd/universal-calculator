
import 'package:flutter/material.dart';
import 'home.dart';

void main() {
  runApp(const UniversalConverterApp());
}

class UniversalConverterApp extends StatelessWidget {
  const UniversalConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Universal Converter',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3927D9),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F9FE),
      ),
      home: const Home(),
    );
  }
}
