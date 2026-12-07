import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/analytics_screen.dart';
import 'screens/camera_scan_screen.dart';
import 'screens/food_database_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'state/nutrition_controller.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NutriGreenApp());
}

class NutriGreenApp extends StatefulWidget {
  const NutriGreenApp({super.key});

  @override
  State<NutriGreenApp> createState() => _NutriGreenAppState();
}

class _NutriGreenAppState extends State<NutriGreenApp> {
  final NutritionController _controller = NutritionController();

  @override
  void initState() {
    super.initState();
    _controller.init();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'NutriGreen',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: MainShell(controller: _controller),
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  final NutritionController controller;

  const MainShell({super.key, required this.controller});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        controller: widget.controller,
        onOpenCamera: () => setState(() => _index = 2),
        onOpenDatabase: () => setState(() => _index = 1),
      ),
      FoodDatabaseScreen(controller: widget.controller),
      CameraScanScreen(controller: widget.controller),
      AnalyticsScreen(controller: widget.controller),
      SettingsScreen(controller: widget.controller),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.primaryGreen),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon:
                Icon(Icons.restaurant_menu_rounded, color: AppColors.primaryGreen),
            label: 'الأطعمة',
          ),
          NavigationDestination(
            icon: Icon(Icons.camera_alt_outlined),
            selectedIcon:
                Icon(Icons.camera_alt_rounded, color: AppColors.primaryGreen),
            label: 'الكاميرا',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon:
                Icon(Icons.bar_chart_rounded, color: AppColors.primaryGreen),
            label: 'التحليلات',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune_rounded, color: AppColors.primaryGreen),
            label: 'الأهداف',
          ),
        ],
      ),
    );
  }
}