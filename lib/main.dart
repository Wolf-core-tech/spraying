import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/pilot_dashboard_screen.dart';
import 'screens/owner_monthly_overview_screen.dart';
import 'screens/owner_financial_report_screen.dart';
import 'screens/task_assignment_screen.dart';
import 'screens/profile_settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AgriDroneApp());
}

class AgriDroneApp extends StatelessWidget {
  const AgriDroneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgriTask Pro - Agri-Drone Management',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/role-selection': (context) => const RoleSelectionScreen(),
        '/pilot-dashboard': (context) => const PilotDashboardScreen(),
        '/owner-overview': (context) => const OwnerMonthlyOverviewScreen(),
        '/financial-report': (context) => const OwnerFinancialReportScreen(),
        '/task-assignment': (context) => const TaskAssignmentScreen(role: 'Field Officer'),
        '/settings': (context) => const ProfileSettingsScreen(),
      },
    );
  }
}
