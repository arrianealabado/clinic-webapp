import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../providers/app_provider.dart';
import '../models/device_model.dart';
import '../widgets/top_bar.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFirmwareUpdateDialog(BuildContext context, DeviceModel device) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final theContext = context;
        // Simulate update
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            this.context.read<AppProvider>().updateFirmware(device.id);
            Navigator.pop(theContext); // close dialog
            ScaffoldMessenger.of(this.context).showSnackBar(
              SnackBar(content: Text('Firmware updated successfully for ${device.id}')),
            );
          }
        });

        return const AlertDialog(
          title: Text('Updating Firmware...'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(),
              SizedBox(height: 16),
              Text('Please do not power off the device.'),
            ],
          ),
        );
      },
    );
  }

  void _showUnpairDialog(BuildContext context, DeviceModel device) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unpair Device'),
        content: Text('Are you sure you want to unpair ${device.id}? This will disconnect the device from patient ${device.patientName}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              context.read<AppProvider>().unpairDevice(device.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Device unpaired successfully')),
              );
            },
            child: const Text('Unpair'),
          ),
        ],
      ),
    );
  }

  void _showDeviceLogs(BuildContext context, DeviceModel device) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logs Details - ${device.id}'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: ListView.builder(
            itemCount: device.logs.length,
            itemBuilder: (context, index) {
              return ListTile(
                leading: const Icon(Icons.history, color: AppColors.textSecondary),
                title: Text(device.logs[index]),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showDeviceDetails(BuildContext context, DeviceModel device) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Device Details: ${device.id}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                )
              ],
            ),
            const Divider(),
            _buildDeviceDetailRow(Icons.person, 'Assigned Patient', device.patientName),
            const SizedBox(height: 12),
            _buildDeviceDetailRow(Icons.sensors, 'Status', device.status),
            const SizedBox(height: 12),
            _buildDeviceDetailRow(Icons.battery_full, 'Battery Level', '${device.battery}%'),
            const SizedBox(height: 12),
            _buildDeviceDetailRow(Icons.update, 'Current Firmware', device.firmware),
            const SizedBox(height: 12),
            _buildDeviceDetailRow(Icons.sync, 'Last Sync Date', device.lastSync),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final devices = appProvider.devices;

    final totalCount = devices.length;
    final onlineCount = devices.where((d) => d.status == 'Online').length;
    final offlineCount = devices.where((d) => d.status == 'Offline').length;
    final lowBatteryCount = devices.where((d) => d.battery < 20).length;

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
                  const Text(
                    'Device Management',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      _buildDeviceStatCard('Total Devices', totalCount.toString(),
                          Icons.devices, AppColors.primary),
                      const SizedBox(width: 16),
                      _buildDeviceStatCard(
                          'Online', onlineCount.toString(), Icons.cloud_done, AppColors.accent),
                      const SizedBox(width: 16),
                      _buildDeviceStatCard(
                          'Offline', offlineCount.toString(), Icons.cloud_off, AppColors.warning),
                      const SizedBox(width: 16),
                      _buildDeviceStatCard('Low Battery', lowBatteryCount.toString(), Icons.battery_alert,
                          AppColors.danger),
                    ],
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search devices...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onChanged: (value) => setState(() {}),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    color: AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          headingTextStyle: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                          columns: const [
                            DataColumn(label: Text('Device ID')),
                            DataColumn(label: Text('Patient')),
                            DataColumn(label: Text('Status')),
                            DataColumn(label: Text('Battery')),
                            DataColumn(label: Text('Last Sync')),
                            DataColumn(label: Text('Firmware')),
                            DataColumn(label: Text('Actions')),
                          ],
                          rows: _buildDeviceRows(devices),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeviceStatCard(
    String title,
    String count,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.divider),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              count,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<DataRow> _buildDeviceRows(List<DeviceModel> devices) {
    return devices
        .where((d) =>
            _searchController.text.isEmpty ||
            d.id.toLowerCase().contains(_searchController.text.toLowerCase()) ||
            d.patientName.toLowerCase().contains(_searchController.text.toLowerCase()))
        .map((d) {
          final battery = d.battery;
          Color batteryColor = battery > 50
              ? AppColors.accent
              : battery > 20
                  ? AppColors.warning
                  : AppColors.danger;

          return DataRow(
            cells: [
              DataCell(Text(d.id)),
              DataCell(Text(d.patientName)),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: d.status == 'Online'
                        ? AppColors.accent.withValues(alpha: 0.1)
                        : AppColors.textSecondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    d.status,
                    style: TextStyle(
                      color: d.status == 'Online'
                          ? AppColors.accent
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              DataCell(
                Row(
                  children: [
                    Icon(
                      battery > 50
                          ? Icons.battery_full
                          : battery > 20
                              ? Icons.battery_5_bar
                              : Icons.battery_alert,
                      color: batteryColor,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$battery%',
                      style: TextStyle(
                        color: batteryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(Text(d.lastSync)),
              DataCell(Text(d.firmware)),
              DataCell(
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'details') {
                      _showDeviceDetails(context, d);
                    } else if (value == 'firmware') {
                      _showFirmwareUpdateDialog(context, d);
                    } else if (value == 'unpair') {
                      _showUnpairDialog(context, d);
                    } else if (value == 'logs') {
                      _showDeviceLogs(context, d);
                    }
                  },
                  itemBuilder: (BuildContext context) => [
                    const PopupMenuItem(
                      value: 'details',
                      child: Text('View Details'),
                    ),
                    const PopupMenuItem(
                      value: 'firmware',
                      child: Text('Update Firmware'),
                    ),
                    const PopupMenuItem(
                      value: 'unpair',
                      child: Text('Unpair'),
                    ),
                    const PopupMenuItem(
                      value: 'logs',
                      child: Text('View Logs'),
                    ),
                  ],
                  child: const Icon(Icons.more_vert),
                ),
              ),
            ],
          );
        })
        .toList();
  }
}
