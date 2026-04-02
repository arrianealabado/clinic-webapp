import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../widgets/top_bar.dart';
import '../widgets/patient_vitals_dialog.dart';
import '../models/patient.dart';
import '../models/alert_model.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  _buildHeader(context),
                  const SizedBox(height: 32),
                  _buildStatsRow(context),
                  const SizedBox(height: 32),
                  _buildSectionTitle('Smart Watch Users'),
                  const SizedBox(height: 16),
                  _buildSmartWatchUsersList(context),
                  const SizedBox(height: 32),
                  _buildSectionTitle('High-Risk Patients'),
                  const SizedBox(height: 16),
                  _buildHighRiskPatients(context),
                  const SizedBox(height: 32),
                  _buildSectionTitle('Real-Time Vitals Summary'),
                  const SizedBox(height: 16),
                  _buildVitalsGrid(context),
                  const SizedBox(height: 32),
                  _buildSectionTitle('Recent Alerts'),
                  const SizedBox(height: 16),
                  _buildRecentAlerts(context),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    final user = context.read<AuthProvider>().user;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome, ${user?.name.split(' ').first ?? 'User'}!',
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Dominican Smart Watch - Health Monitoring Dashboard',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildStatCard('Active Patients', appProvider.activePatients.toString(), AppColors.primary),
          const SizedBox(width: 16),
          _buildStatCard('Alerts Today', appProvider.alertsToday.toString(), AppColors.warning),
          const SizedBox(width: 16),
          _buildStatCard('Devices Online', appProvider.devicesOnline.toString(), AppColors.accent),
          const SizedBox(width: 16),
          _buildStatCard('Critical', appProvider.criticalPatients.toString(), AppColors.danger),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      constraints: const BoxConstraints(minWidth: 160),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: Text(
              value,
              key: ValueKey(value),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildHighRiskPatients(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final patients = appProvider.patients.where((p) => p.riskLevel == 'Critical' || p.riskLevel == 'High').take(5).toList();

    if (patients.isEmpty) {
      return const Text('No high-risk patients.', style: TextStyle(color: AppColors.textSecondary));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: patients
            .map((p) => Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: InkWell(
                    onTap: () {
                      // Navigate to patient using appProvider's search (mocking linking)
                      appProvider.setGlobalSearch(p.name);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 280,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: p.riskLevel == 'Critical'
                              ? AppColors.danger
                              : AppColors.warning,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                p.name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: p.riskLevel == 'Critical'
                                      ? AppColors.danger.withOpacity(0.1)
                                      : AppColors.warning.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  p.riskLevel,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: p.riskLevel == 'Critical'
                                        ? AppColors.danger
                                        : AppColors.warning,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            p.condition,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 400),
                                child: Text(
                                  '${p.heartRate} bpm',
                                  key: ValueKey('${p.id}-${p.heartRate}'),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                'Synced ${p.lastSync}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildVitalsGrid(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final isMobile = MediaQuery.of(context).size.width < 768;
    return GridView.count(
      crossAxisCount: isMobile ? 2 : 4,
      childAspectRatio: isMobile ? 1.5 : 2.0,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: [
        _buildVitalCard('Avg Heart Rate', '${appProvider.avgHeartRate.toStringAsFixed(0)} bpm', '60-100', AppColors.primary, Icons.favorite),
        _buildVitalCard('Avg SpO2', '${appProvider.avgSpo2.toStringAsFixed(1)}%', '95-100%', AppColors.accent, Icons.water_drop),
        _buildVitalCard('Avg Steps', '${appProvider.avgSteps} steps', '0-10000', AppColors.warning, Icons.directions_walk),
        _buildVitalCard('Temperature', '${appProvider.avgTemperature.toStringAsFixed(1)}°F', '97-99°F', AppColors.info, Icons.thermostat),
      ],
    );
  }

  Widget _buildVitalCard(
    String title,
    String value,
    String range,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Icon(icon, color: color, size: 16),
            ],
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              value,
              key: ValueKey(value),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          Text(
            'Range: $range',
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentAlerts(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final alerts = appProvider.alerts.toList();
    // sort alerts by simulating newer ones first (just reverse for mock purposes)
    final recentAlerts = alerts.reversed.take(3).toList();

    if (recentAlerts.isEmpty) {
      return const Text('No recent alerts.', style: TextStyle(color: AppColors.textSecondary));
    }

    return Column(
      children: recentAlerts
          .map((alert) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border(
                    left: BorderSide(
                      color: alert.severity == 'critical'
                          ? AppColors.danger
                          : AppColors.warning,
                      width: 4,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            alert.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${alert.patient} • ${alert.timestamp}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_forward_ios, size: 16),
                      color: AppColors.textSecondary,
                      onPressed: () {
                          // Normally navigate to alerts screen
                      },
                    ),
                  ],
                ),
              ))
          .toList(),
    );
  }

  Widget _buildSmartWatchUsersList(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final patients = appProvider.patients;

    if (patients.isEmpty) {
      return const Text('No patients.', style: TextStyle(color: AppColors.textSecondary));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: patients.map((p) => Padding(
          padding: const EdgeInsets.only(right: 16),
          child: InkWell(
            onTap: () => _showPatientVitalsSummary(context, p),
            borderRadius: BorderRadius.circular(12),
            child: Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      child: Text(
                        p.name.substring(0, 1),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: p.riskLevel == 'Critical' 
                              ? AppColors.danger 
                              : (p.riskLevel == 'High' 
                                  ? AppColors.warning 
                                  : AppColors.success),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.background, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  p.name.split(' ').first,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                ),
              ],
            ),
          ),
        )).toList(),
      ),
    );
  }

  void _showPatientVitalsSummary(BuildContext context, Patient patient) {
    showDialog(
      context: context,
      builder: (context) {
        return PatientVitalsDialog(patient: patient);
      },
    );
  }
}



