import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('منبهي الذكي'),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.alarm, size: 100, color: Color(0xFF5C4D42)),
              const SizedBox(height: 20),
              const Text('لا توجد منبهات حالياً', style: TextStyle(fontSize: 20, color: Color(0xFF5C4D42))),
              const SizedBox(height: 40),
              FloatingActionButton.extended(
                backgroundColor: const Color(0xFF5C4D42),
                foregroundColor: Colors.white,
                onPressed: () {},
                label: const Text('إضافة منبه جديد'),
                icon: const Icon(Icons.add),
              )
            ],
          ),
        ),
      ),
    );
  }
}