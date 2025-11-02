import 'package:flutter/material.dart';
import 'package:hairly/screens/welcome_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Hairstyle App',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFee2b8c),
          brightness: Brightness.light,
        ),
        fontFamily: 'PlusJakartaSans',
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFee2b8c),
          brightness: Brightness.dark,
        ),
        fontFamily: 'PlusJakartaSans',
      ),
      home: WelcomeScreen(),
    );
  }
}
