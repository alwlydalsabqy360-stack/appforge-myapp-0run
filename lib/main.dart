import 'package:flutter/material.dart';
import 'package:alarm_app/screens/home_screen.dart';

void main() => runApp(const AlarmApp());

class AlarmApp extends StatelessWidget {
  const AlarmApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تطبيق منبه',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF5C4D42),
        scaffoldBackgroundColor: const Color(0xFFFAF7F2),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF1A1A1A),
        colorScheme: const ColorScheme.dark(primary: Color(0xFFD2B48C)),
      ),
      home: const HomeScreen(),
    );
  }
}