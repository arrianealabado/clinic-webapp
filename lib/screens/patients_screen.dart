import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../providers/app_provider.dart';
import '../models/patient.dart';
import '../widgets/top_bar.dart';
import '../widgets/patient_vitals_dialog.dart';

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  final _searchController = TextEditingController();
  String _filterValue = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final query = context.read<AppProvider>().globalSearch;
      if (query.isNotEmpty) {
        _searchController.text = query;
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddPatientDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final ageCtrl = TextEditingController();
    final conditionCtrl = TextEditingController();
    String riskLevel = 'Low';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateBuilder) => AlertDialog(
          title: const Text('Add Patient'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Age'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: conditionCtrl,
                  decoration: const InputDecoration(labelText: 'Condition'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: riskLevel,
                  decoration: const InputDecoration(labelText: 'Risk Level'),
                  items: ['Critical', 'High', 'Medium', 'Low']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setStateBuilder(() => riskLevel = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final appProvider = context.read<AppProvider>();
                final newPatient = appProvider.buildNewPatient(
                  name: nameCtrl.text.trim(),
                  age: int.tryParse(ageCtrl.text) ?? 0,
                  condition: conditionCtrl.text.trim(),
                  riskLevel: riskLevel,
                );
                appProvider.addPatient(newPatient);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Patient added successfully')),
                );
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditPatientDialog(BuildContext context, Patient patient) {
    final nameCtrl = TextEditingController(text: patient.name);
    final ageCtrl = TextEditingController(text: patient.age.toString());
    final conditionCtrl = TextEditingController(text: patient.condition);
    String riskLevel = patient.riskLevel;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateBuilder) => AlertDialog(
          title: const Text('Edit Patient'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Age'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: conditionCtrl,
                  decoration: const InputDecoration(labelText: 'Condition'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: riskLevel,
                  decoration: const InputDecoration(labelText: 'Risk Level'),
                  items: ['Critical', 'High', 'Medium', 'Low']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setStateBuilder(() => riskLevel = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final appProvider = context.read<AppProvider>();
                final updated = patient.copyWith(
                  name: nameCtrl.text.trim(),
                  age: int.tryParse(ageCtrl.text) ?? patient.age,
                  condition: conditionCtrl.text.trim(),
                  riskLevel: riskLevel,
                );
                appProvider.updatePatient(patient.id, updated);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Patient updated successfully')),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showRemovePatientDialog(BuildContext context, Patient patient) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Patient'),
        content: Text('Are you sure you want to remove ${patient.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              context.read<AppProvider>().removePatient(patient.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Patient removed')),
              );
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }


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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Patient Management',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('Add Patient'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                        onPressed: () => _showAddPatientDialog(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search patients...',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onChanged: (value) {
                            context.read<AppProvider>().setGlobalSearch(value);
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      PopupMenuButton<String>(
                        onSelected: (value) => setState(() => _filterValue = value),
                        itemBuilder: (BuildContext context) => [
                          const PopupMenuItem(
                            value: 'all',
                            child: Text('All Patients'),
                          ),
                          const PopupMenuItem(
                            value: 'high-risk',
                            child: Text('High-Risk'),
                          ),
                          const PopupMenuItem(
                            value: 'active',
                            child: Text('Active'),
                          ),
                          const PopupMenuItem(
                            value: 'inactive',
                            child: Text('Inactive'),
                          ),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.divider),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.filter_list),
                              const SizedBox(width: 8),
                              Text(_filterValue == 'high-risk' ? 'High-Risk' : _filterValue == 'active' ? 'Active' : _filterValue == 'inactive' ? 'Inactive' : 'All Patients'),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                    ],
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
                        child: Consumer<AppProvider>(
                          builder: (context, appProvider, child) {
                            return DataTable(
                              headingTextStyle: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                              columns: const [
                                DataColumn(label: Text('Name')),
                                DataColumn(label: Text('Age')),
                                DataColumn(label: Text('Condition')),
                                DataColumn(label: Text('Risk Level')),
                                DataColumn(label: Text('Device Status')),
                                DataColumn(label: Text('Last Sync')),
                                DataColumn(label: Text('Actions')),
                              ],
                              rows: _buildPatientRows(appProvider),
                            );
                          },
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

  List<DataRow> _buildPatientRows(AppProvider appProvider) {
    final query = appProvider.globalSearch.toLowerCase();
    var filteredPatients = appProvider.patients.where((p) {
      if (query.isNotEmpty && !p.name.toLowerCase().contains(query)) {
        return false;
      }
      if (_filterValue == 'high-risk' && p.riskLevel != 'Critical' && p.riskLevel != 'High') {
        return false;
      }
      if (_filterValue == 'active' && p.deviceStatus != 'Online') {
        return false;
      }
      if (_filterValue == 'inactive' && p.deviceStatus != 'Offline') {
        return false;
      }
      return true;
    }).toList();

    return filteredPatients.map((p) => DataRow(
          cells: [
            DataCell(Text(p.name)),
            DataCell(Text(p.age.toString())),
            DataCell(Text(p.condition)),
            DataCell(
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: p.riskLevel == 'Critical'
                      ? AppColors.danger.withOpacity(0.1)
                      : p.riskLevel == 'High'
                          ? AppColors.warning.withOpacity(0.1)
                          : AppColors.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  p.riskLevel,
                  style: TextStyle(
                    color: p.riskLevel == 'Critical'
                        ? AppColors.danger
                        : p.riskLevel == 'High'
                            ? AppColors.warning
                            : AppColors.accent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            DataCell(
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: p.deviceStatus == 'Online'
                      ? AppColors.accent.withOpacity(0.1)
                      : AppColors.textSecondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  p.deviceStatus,
                  style: TextStyle(
                    color: p.deviceStatus == 'Online'
                        ? AppColors.accent
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            DataCell(Text(p.lastSync)),
            DataCell(
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'view') {
                    showDialog(
                      context: context,
                      builder: (context) => PatientVitalsDialog(patient: p),
                    );
                  } else if (value == 'edit') {
                    _showEditPatientDialog(context, p);
                  } else if (value == 'remove') {
                    _showRemovePatientDialog(context, p);
                  }
                },
                itemBuilder: (BuildContext context) => [
                  const PopupMenuItem(
                    value: 'view',
                    child: Text('View Profile'),
                  ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit'),
                  ),
                  const PopupMenuItem(
                    value: 'message',
                    child: Text('Message'),
                  ),
                  const PopupMenuItem(
                    value: 'remove',
                    child: Text('Remove'),
                  ),
                ],
                child: const Icon(Icons.more_vert),
              ),
            ),
          ],
        ))
        .toList();
  }
}
