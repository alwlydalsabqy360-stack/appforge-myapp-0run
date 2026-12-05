import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _alarms = [];

  void _addAlarm() {
    setState(() {
      _alarms.add("منبه ${DateTime.now().hour}:${DateTime.now().minute}");
    });
  }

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
        body: _alarms.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.alarm, size: 100, color: Color(0xFF5C4D42)),
                    const SizedBox(height: 20),
                    const Text('لا توجد منبهات حالياً', style: TextStyle(fontSize: 20, color: Color(0xFF5C4D42))),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _alarms.length,
                itemBuilder: (context, index) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const Icon(Icons.alarm, color: Color(0xFF5C4D42)),
                    title: Text(_alarms[index]),
                    trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => _alarms.removeAt(index))),
                  ),
                ),
              ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color(0xFF5C4D42),
          foregroundColor: Colors.white,
          onPressed: _addAlarm,
          label: const Text('إضافة منبه جديد'),
          icon: const Icon(Icons.add),
        ),
      ),
    );
  }
}