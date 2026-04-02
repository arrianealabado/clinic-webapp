import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';

class Sidebar extends StatefulWidget {
  final Function(String route)? onNavigate;

  const Sidebar({
    super.key,
    this.onNavigate,
  });

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  bool _isCollapsed = false;
  String _currentRoute = '/dashboard';

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Container(
      width: _isCollapsed ? 80 : 260,
      color: AppColors.primary,
      child: Column(
        children: [
          // Header
          Padding(
            padding: EdgeInsets.all(_isCollapsed ? 8 : 16),
            child: Row(
              children: [
                if (!_isCollapsed)
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.health_and_safety,
                      color: AppColors.primary,
                      size: 24,
                    ),
                  ),
                if (!_isCollapsed) const SizedBox(width: 12),
                if (!_isCollapsed)
                  const Expanded(
                    child: Text(
                      'Dominican Smart Watch',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                IconButton(
                  icon: Icon(
                    _isCollapsed ? Icons.menu_open : Icons.menu,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    setState(() => _isCollapsed = !_isCollapsed);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Divider(
              color: Colors.white24,
              thickness: 1,
            ),
          ),
          const SizedBox(height: 8),

          // Navigation items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildNavItem(
                  icon: Icons.dashboard,
                  label: 'Dashboard',
                  route: '/dashboard',
                ),
                _buildNavItem(
                  icon: Icons.people,
                  label: 'Patients',
                  route: '/patients',
                ),
                _buildNavItem(
                  icon: Icons.notifications_active,
                  label: 'Alerts',
                  route: '/alerts',
                  badgeCount: context.watch<AppProvider>().unreadAlerts,
                ),
                _buildNavItem(
                  icon: Icons.assessment,
                  label: 'Reports',
                  route: '/reports',
                ),
                _buildNavItem(
                  icon: Icons.watch,
                  label: 'Devices',
                  route: '/devices',
                ),
                _buildNavItem(
                  icon: Icons.settings,
                  label: 'Settings',
                  route: '/settings',
                ),
              ],
            ),
          ),

          // Logout button
          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildLogoutButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required String route,
    int? badgeCount,
  }) {
    final isActive = _currentRoute == route;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() => _currentRoute = route);
          widget.onNavigate?.call(route);
        },
        hoverColor: Colors.white12,
        child: Container(
          margin: EdgeInsets.symmetric(
            horizontal: _isCollapsed ? 4 : 8,
            vertical: 4,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            gradient: isActive 
                ? LinearGradient(colors: [Colors.white.withOpacity(0.2), Colors.white.withOpacity(0.0)], begin: Alignment.centerLeft, end: Alignment.centerRight)
                : null,
            borderRadius: BorderRadius.circular(8),
            border: isActive ? const Border(left: BorderSide(color: Colors.white, width: 3)) : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: Colors.white,
                size: 20,
              ),
              if (!_isCollapsed) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (badgeCount != null && badgeCount > 0)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      badgeCount > 99 ? '99+' : badgeCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          context.read<AuthProvider>().logout();
          Navigator.of(context).pushReplacementNamed('/login');
        },
        hoverColor: Colors.white12,
        child: Container(
          margin: EdgeInsets.symmetric(
            horizontal: _isCollapsed ? 4 : 8,
            vertical: 4,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.logout,
                color: Colors.white,
                size: 20,
              ),
              if (!_isCollapsed) ...[
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Logout',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
