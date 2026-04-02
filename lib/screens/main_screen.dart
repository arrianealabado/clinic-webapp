import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/sidebar.dart';
import 'dashboard_screen.dart';
import 'patients_screen.dart';
import 'alerts_screen.dart';
import 'reports_screen.dart';
import 'devices_screen.dart';
import 'settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  String _currentRoute = '/dashboard';

  void _navigateTo(String route) {
    setState(() => _currentRoute = route);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: context.read<AuthProvider>().isLoggedIn,
      child: Scaffold(
        body: _getScreenWithSidebar(),
      ),
    );
  }

  Widget _getScreenWithSidebar() {
    final isMobile = MediaQuery.of(context).size.width < 768;
    
    return Row(
      children: [
        if (!isMobile)
          Sidebar(
            onNavigate: _navigateTo,
          ),
        Expanded(
          child: _getCurrentScreen(),
        ),
      ],
    );
  }

  Widget _getCurrentScreen() {
    switch (_currentRoute) {
      case '/patients':
        return const PatientsScreen();
      case '/alerts':
        return const AlertsScreen();
      case '/reports':
        return const ReportsScreen();
      case '/devices':
        return const DevicesScreen();
      case '/settings':
        return const SettingsScreen();
      case '/dashboard':
      default:
        return const DashboardScreen();
    }
  }
}
