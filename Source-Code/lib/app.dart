import 'package:flutter/material.dart';
import 'state/habit_hive_controller.dart';
import 'theme/app_theme.dart';
import 'screens/today_screen.dart';
import 'screens/hives_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/login_screen.dart';

class HabitHiveApp extends StatefulWidget {
  const HabitHiveApp({super.key});

  @override
  State<HabitHiveApp> createState() => _HabitHiveAppState();
}

class _HabitHiveAppState extends State<HabitHiveApp> {
  ThemeMode _themeMode = ThemeMode.system;
  Color _seedColor = AppTheme.primaryGreen;
  bool _isLoggedIn = false;
  String _loggedInUser = 'HabitHive Member';
  late final HabitHiveController _controller;

  @override
  void initState() {
    super.initState();
    _controller = HabitHiveController()..init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleTheme(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void _changeColor(Color color) {
    setState(() {
      _seedColor = color;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HabitHive',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(seedColor: _seedColor),
      darkTheme: AppTheme.dark(seedColor: _seedColor),
      themeMode: _themeMode,
      home: _isLoggedIn
          ? MainShell(
              controller: _controller,
              onThemeChanged: _toggleTheme,
              selectedColor: _seedColor,
              onColorChanged: _changeColor,
              userName: _loggedInUser,
            )
          : LoginScreen(
              onLoginSuccess: (name) => setState(() {
                _loggedInUser = name;
                _isLoggedIn = true;
              }),
            ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.controller,
    required this.onThemeChanged,
    required this.selectedColor,
    required this.onColorChanged,
    required this.userName,
  });

  final HabitHiveController controller;
  final ValueChanged<bool> onThemeChanged;
  final Color selectedColor;
  final ValueChanged<Color> onColorChanged;
  final String userName;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final screens = [
          TodayScreen(
            controller: widget.controller,
            onOpenSettings: () => setState(() => _currentIndex = 3),
          ),
          HivesScreen(controller: widget.controller),
          AnalyticsScreen(controller: widget.controller),
          ProfileScreen(
            controller: widget.controller,
            onThemeChanged: widget.onThemeChanged,
            selectedColor: widget.selectedColor,
            onColorChanged: widget.onColorChanged,
            userName: widget.userName,
          ),
        ];

        return Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: screens,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() => _currentIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.today_outlined),
                selectedIcon: Icon(Icons.today),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.hive_outlined),
                selectedIcon: Icon(Icons.hive),
                label: 'Hives',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart),
                label: 'Analytics',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}
