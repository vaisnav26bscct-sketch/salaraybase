import 'package:flutter/material.dart';

import '../screens/achievements_screen.dart';
import '../screens/add_entry_screen.dart';
import '../screens/analytics_screen.dart';
import '../screens/checklist_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/evidence_builder_screen.dart';
import '../screens/hr_responses_screen.dart';
import '../screens/login_screen.dart';
import '../screens/negotiation_history_screen.dart';
import '../screens/negotiation_outcome_screen.dart';
import '../screens/negotiation_practice_screen.dart';
import '../screens/negotiation_script_screen.dart';
import '../screens/payslips_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/register_screen.dart';
import '../screens/reminders_screen.dart';
import '../screens/salary_calculator_screen.dart';
import '../screens/salary_comparison_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/welcome_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String calculator = '/calculator';
  static const String comparison = '/comparison';
  static const String achievements = '/achievements';
  static const String evidenceBuilder = '/evidence-builder';
  static const String scripts = '/scripts';
  static const String hrResponses = '/hr-responses';
  static const String practice = '/practice';
  static const String outcome = '/outcome';
  static const String history = '/history';
  static const String checklist = '/checklist';
  static const String analytics = '/analytics';
  static const String reminders = '/reminders';
  static const String profile = '/profile';
  static const String payslips = '/payslips';
  static const String addEntry = '/add-entry';
  static const String settings = '/settings';

  static Map<String, WidgetBuilder> get routes => {
        welcome: (_) => const WelcomeScreen(),
        login: (_) => const LoginScreen(),
        register: (_) => const RegisterScreen(),
        calculator: (_) => const SalaryCalculatorScreen(),
        comparison: (_) => const SalaryComparisonScreen(),
        achievements: (_) => const AchievementsScreen(),
        evidenceBuilder: (_) => const EvidenceBuilderScreen(),
        scripts: (_) => const NegotiationScriptScreen(),
        hrResponses: (_) => const HrResponsesScreen(),
        practice: (_) => const NegotiationPracticeScreen(),
        outcome: (_) => const NegotiationOutcomeScreen(),
        history: (_) => const NegotiationHistoryScreen(),
        checklist: (_) => const ChecklistScreen(),
        analytics: (_) => const AnalyticsScreen(),
        reminders: (_) => const RemindersScreen(),
        profile: (_) => const ProfileScreen(),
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
