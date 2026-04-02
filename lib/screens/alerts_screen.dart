import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../providers/app_provider.dart';
import '../models/alert_model.dart';
import '../widgets/top_bar.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  String _filterStatus = 'all';

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final newAlerts = appProvider.alerts.where((a) => a.status == 'new').length;
    final inProgressAlerts = appProvider.alerts.where((a) => a.status == 'in-progress').length;
    final resolvedAlerts = appProvider.alerts.where((a) => a.status == 'resolved').length;

    return Column(
      children: [
        TopBar(
          onProfileTap: () {},
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Alerts & Notifications',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          setState(() => _filterStatus = value);
                        },
                        itemBuilder: (BuildContext context) => [
                          const PopupMenuItem(
                            value: 'all',
                            child: Text('All Alerts'),
                          ),
                          const PopupMenuItem(
                            value: 'new',
                            child: Text('New'),
                          ),
                          const PopupMenuItem(
                            value: 'in-progress',
                            child: Text('In Progress'),
                          ),
                          const PopupMenuItem(
                            value: 'resolved',
                            child: Text('Resolved'),
                          ),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.divider,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Text('Filter: ${_filterLabel()}'),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_drop_down, size: 20),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildAlertStatCard('New', newAlerts.toString(), AppColors.primary),
                        const SizedBox(width: 16),
                        _buildAlertStatCard('In Progress', inProgressAlerts.toString(), AppColors.warning),
                        const SizedBox(width: 16),
                        _buildAlertStatCard('Resolved', resolvedAlerts.toString(), AppColors.accent),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Recent Alerts',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ..._buildAlertsList(appProvider),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _filterLabel() {
    switch (_filterStatus) {
      case 'new':
        return 'New';
      case 'in-progress':
        return 'In Progress';
      case 'resolved':
        return 'Resolved';
      default:
        return 'All';
    }
  }

  Widget _buildAlertStatCard(String title, String count, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      constraints: const BoxConstraints(minWidth: 180),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            count,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildAlertsList(AppProvider appProvider) {
    final alerts = appProvider.alerts;

    return alerts
        .where((alert) => _filterStatus == 'all' || alert.status == _filterStatus)
        .map((alert) => _buildAlertCard(alert, appProvider))
        .toList();
  }

  Widget _buildAlertCard(AlertModel alert, AppProvider appProvider) {
    final isCritical = alert.severity == 'critical';
    final severityColor = isCritical ? AppColors.danger : AppColors.warning;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 100,
            decoration: BoxDecoration(
              color: severityColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              alert.id,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: severityColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                alert.severity.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: severityColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                             Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                alert.status.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          alert.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${alert.patient} • ${alert.value}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          alert.timestamp,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (alert.status == 'new' || alert.status == 'in-progress')
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (alert.status != 'in-progress')
                        ElevatedButton.icon(
                          icon: const Icon(Icons.check, size: 16),
                          label: const Text('Acknowledge'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onPressed: () {
                            appProvider.acknowledgeAlert(alert.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Alert ${alert.id} acknowledged'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                        if (alert.status != 'in-progress')
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.arrow_upward, size: 16),
                          label: const Text('Escalate'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onPressed: () {
                            appProvider.escalateAlert(alert.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Alert ${alert.id} escalated'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                        if (alert.status == 'in-progress')
                        ElevatedButton.icon(
                          icon: const Icon(Icons.done_all, size: 16),
                          label: const Text('Resolve'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onPressed: () {
                            appProvider.resolveAlert(alert.id);
                             ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Alert ${alert.id} resolved'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        )
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
