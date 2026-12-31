import 'package:flutter/material.dart';

import 'routes/app_routes.dart';
import 'screens/add_entry_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/payslips_screen.dart';
import 'screens/settings_screen.dart';
import 'theme/app_theme.dart';

class SalaryBaseApp extends StatefulWidget {
  const SalaryBaseApp({super.key});

  @override
  State<SalaryBaseApp> createState() => _SalaryBaseAppState();
}

class _SalaryBaseAppState extends State<SalaryBaseApp> {
  ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;

  void _setTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardScreen(
        onAddEntry: () => _setTab(2),
        onViewPayslips: () => _setTab(1),
      ),
      PayslipsScreen(onAddEntry: () => _setTab(2)),
      const AddEntryScreen(),
      SettingsScreen(
        themeMode: _themeMode,
        onThemeModeChanged: (mode) => setState(() => _themeMode = mode),
      ),
    ];

    return MaterialApp(
      title: 'SalaryBase',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _setTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.description_outlined),
              selectedIcon: Icon(Icons.description),
              label: 'Payslips',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              selectedIcon: Icon(Icons.add_circle),
              label: 'Add',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
