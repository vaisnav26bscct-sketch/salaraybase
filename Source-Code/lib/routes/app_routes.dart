import 'package:flutter/material.dart';

import '../screens/add_entry_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/payslips_screen.dart';
import '../screens/settings_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String payslips = '/payslips';
  static const String addEntry = '/add-entry';
  static const String settings = '/settings';

  static Map<String, WidgetBuilder> get routes => {
        payslips: (_) => const PayslipsScreen(),
        addEntry: (_) => const AddEntryScreen(),
        settings: (_) => const SettingsScreen(),
      };

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    final builder = routes[routeSettings.name];
    if (builder != null) {
      return MaterialPageRoute(
        builder: builder,
        settings: routeSettings,
      );
    }
    return MaterialPageRoute(
      builder: (_) => const DashboardScreen(),
      settings: routeSettings,
    );
  }
}
