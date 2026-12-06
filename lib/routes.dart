import 'package:flutter/material.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/guest_entry.dart';
import 'screens/home/home_screen.dart';
import 'screens/report/report_form_screen.dart';
import 'screens/details/report_details_screen.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/admin/admin_reports_screen.dart';
import 'screens/admin/admin_heat_map_screen.dart';
import 'screens/admin/admin_users_screen.dart';
import 'models/waste_report.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String guest = '/guest';
  static const String home = '/home';
  static const String reportForm = '/report_form';
  static const String reportDetails = '/report_details';
  static const String adminDashboard = '/admin_dashboard';
  static const String adminReports = '/admin_reports';
  static const String adminHeatMap = '/admin_heat_map';
  static const String adminUsers = '/admin_users';

  static Map<String, WidgetBuilder> get routes => {
        splash: (context) => const SplashScreen(),
        login: (context) => const LoginScreen(),
        signup: (context) => const SignupScreen(),
        guest: (context) => const GuestEntryScreen(),
        home: (context) => const HomeScreen(),
        reportForm: (context) => const ReportFormScreen(),
        adminDashboard: (context) => const AdminDashboard(),
        adminReports: (context) => const AdminReportsScreen(),
        adminHeatMap: (context) => const AdminHeatMapScreen(),
        adminUsers: (context) => const AdminUsersScreen(),
      };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == reportDetails) {
      final report = settings.arguments as WasteReport;
      return MaterialPageRoute(
        builder: (context) => ReportDetailsScreen(report: report),
      );
    }
    return null;
  }
}
