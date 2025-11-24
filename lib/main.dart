import 'package:flutter/material.dart';
import 'pages/game_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Game Price Checker',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const GamePage(),
    );
  }
}
