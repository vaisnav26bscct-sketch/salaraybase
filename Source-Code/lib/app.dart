import 'package:flutter/material.dart';

import 'routes/app_routes.dart';
import 'screens/add_entry_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/payslips_screen.dart';
import 'screens/register_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

enum _AuthFlow { welcome, login, register, app }

class SalaryBaseApp extends StatefulWidget {
  const SalaryBaseApp({super.key});

  @override
  State<SalaryBaseApp> createState() => _SalaryBaseAppState();
}

class _SalaryBaseAppState extends State<SalaryBaseApp> {
  ThemeMode _themeMode = ThemeMode.system;
  _AuthFlow _flow = _AuthFlow.welcome;
  int _selectedIndex = 0;

  void _setTab(int index) {
    setState(() => _selectedIndex = index);
  }

  void _enterApp({int tabIndex = 0}) {
    setState(() {
      _flow = _AuthFlow.app;
      _selectedIndex = tabIndex;
    });
  }

  Widget _buildHome() {
    switch (_flow) {
      case _AuthFlow.welcome:
        return WelcomeScreen(
          onGetStarted: () => setState(() => _flow = _AuthFlow.register),
          onLogin: () => setState(() => _flow = _AuthFlow.login),
        );
      case _AuthFlow.login:
        return LoginScreen(
          onLoggedIn: () => _enterApp(tabIndex: 0),
          onRegisterTap: () => setState(() => _flow = _AuthFlow.register),
        );
      case _AuthFlow.register:
        return RegisterScreen(
          onRegistered: () => _enterApp(tabIndex: 0),
          onLoginTap: () => setState(() => _flow = _AuthFlow.login),
        );
      case _AuthFlow.app:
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
            onLogout: () => setState(() => _flow = _AuthFlow.welcome),
          ),
        ];

        return Scaffold(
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
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SalaryBase',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      home: _buildHome(),
    );
  }
}
