import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/patient.dart';
import '../models/alert_model.dart';
import '../models/device_model.dart';

class AppProvider extends ChangeNotifier {
  final _rand = Random();
  Timer? _vitalsTimer;

  // ─── Notification / Settings prefs ───────────────────────────────────────
  bool emailNotifications = true;
  bool smsNotifications = false;
  String alertThreshold = 'medium';

  // ─── Global search ────────────────────────────────────────────────────────
  String globalSearch = '';

  // ─── Patients ─────────────────────────────────────────────────────────────
  List<Patient> _patients = [
    Patient(
      id: 'P001',
      name: 'Maria Garcia',
      age: 68,
      condition: 'Hypertension',
      riskLevel: 'Critical',
      deviceStatus: 'Online',
      lastSync: '2 min ago',
      deviceId: 'DSW-001',
      heartRate: 128,
      spo2: 94,
      temperature: 98.8,
      steps: 1200,
    ),
    Patient(
      id: 'P002',
      name: 'John Smith',
      age: 72,
      condition: 'Diabetes',
      riskLevel: 'High',
      deviceStatus: 'Online',
      lastSync: '5 min ago',
      deviceId: 'DSW-002',
      heartRate: 92,
      spo2: 96,
      temperature: 98.4,
      steps: 3400,
    ),
    Patient(
      id: 'P003',
      name: 'Sarah Chen',
      age: 65,
      condition: 'Cardiovascular',
      riskLevel: 'High',
      deviceStatus: 'Online',
      lastSync: '1 min ago',
      deviceId: 'DSW-003',
      heartRate: 105,
      spo2: 95,
      temperature: 98.6,
      steps: 2800,
    ),
    Patient(
      id: 'P004',
      name: 'Robert Johnson',
      age: 75,
      condition: 'COPD',
      riskLevel: 'Medium',
      deviceStatus: 'Offline',
      lastSync: '2 hours ago',
      deviceId: 'DSW-004',
      heartRate: 78,
      spo2: 93,
      temperature: 99.1,
      steps: 500,
    ),
    Patient(
      id: 'P005',
      name: 'Emma Wilson',
      age: 70,
      condition: 'Heart Failure',
      riskLevel: 'Critical',
      deviceStatus: 'Online',
      lastSync: '10 min ago',
      deviceId: 'DSW-005',
      heartRate: 112,
      spo2: 92,
      temperature: 99.4,
      steps: 700,
    ),
  ];

  // ─── Alerts ───────────────────────────────────────────────────────────────
  List<AlertModel> _alerts = [
    AlertModel(
      id: 'ALR-001',
      title: 'High Heart Rate',
      patient: 'Maria Garcia',
      severity: 'critical',
      status: 'new',
      timestamp: '2 mins ago',
      value: '128 bpm',
    ),
    AlertModel(
      id: 'ALR-002',
      title: 'Low SpO2 Level',
      patient: 'Jane Doe',
      severity: 'warning',
      status: 'in-progress',
      timestamp: '15 mins ago',
      value: '92%',
    ),
    AlertModel(
      id: 'ALR-003',
      title: 'Irregular Heart Pattern',
      patient: 'Robert Johnson',
      severity: 'critical',
      status: 'new',
      timestamp: '45 mins ago',
      value: 'Arrhythmia detected',
    ),
    AlertModel(
      id: 'ALR-004',
      title: 'Low Battery Alert',
      patient: 'Emma Wilson',
      severity: 'warning',
      status: 'new',
      timestamp: '1 hr ago',
      value: '12%',
    ),
    AlertModel(
      id: 'ALR-005',
      title: 'High Temperature',
      patient: 'Sarah Chen',
      severity: 'warning',
      status: 'resolved',
      timestamp: '3 hrs ago',
      value: '99.4°F',
    ),
  ];

  // ─── Devices ──────────────────────────────────────────────────────────────
  List<DeviceModel> _devices = [
    DeviceModel(
      id: 'DSW-001',
      patientName: 'Maria Garcia',
      status: 'Online',
      battery: 85,
      lastSync: '2 min ago',
      firmware: 'v2.1.0',
    ),
    DeviceModel(
      id: 'DSW-002',
      patientName: 'John Smith',
      status: 'Online',
      battery: 60,
      lastSync: '5 min ago',
      firmware: 'v2.1.0',
    ),
    DeviceModel(
      id: 'DSW-003',
      patientName: 'Sarah Chen',
      status: 'Online',
      battery: 45,
      lastSync: '1 min ago',
      firmware: 'v2.0.5',
    ),
    DeviceModel(
      id: 'DSW-004',
      patientName: 'Robert Johnson',
      status: 'Offline',
      battery: 12,
      lastSync: '2 hours ago',
      firmware: 'v2.0.5',
    ),
    DeviceModel(
      id: 'DSW-005',
      patientName: 'Emma Wilson',
      status: 'Online',
      battery: 92,
      lastSync: '10 min ago',
      firmware: 'v2.1.0',
    ),
  ];

  AppProvider() {
    _startRealTimeUpdates();
  }

  // ─── Getters ──────────────────────────────────────────────────────────────
  List<Patient> get patients => List.unmodifiable(_patients);
  List<AlertModel> get alerts => List.unmodifiable(_alerts);
  List<DeviceModel> get devices => List.unmodifiable(_devices);

  int get activePatients => _patients.length;
  int get alertsToday => _alerts.where((a) => a.status != 'resolved').length;
  int get devicesOnline =>
      _devices.where((d) => d.status == 'Online').length;
  int get criticalPatients =>
      _patients.where((p) => p.riskLevel == 'Critical').length;
  int get unreadAlerts =>
      _alerts.where((a) => a.status == 'new').length;

  double get avgHeartRate {
    if (_patients.isEmpty) return 0;
    return _patients
            .where((p) => p.deviceStatus == 'Online')
            .fold(0, (s, p) => s + p.heartRate) /
        _patients.where((p) => p.deviceStatus == 'Online').length;
  }

  double get avgSpo2 {
    final online = _patients.where((p) => p.deviceStatus == 'Online').toList();
    if (online.isEmpty) return 0;
    return online.fold(0, (s, p) => s + p.spo2) / online.length;
  }

  double get avgTemperature {
    final online = _patients.where((p) => p.deviceStatus == 'Online').toList();
    if (online.isEmpty) return 0;
    return online.fold(0.0, (s, p) => s + p.temperature) / online.length;
  }

  int get avgSteps {
    final online = _patients.where((p) => p.deviceStatus == 'Online').toList();
    if (online.isEmpty) return 0;
    return (online.fold(0, (s, p) => s + p.steps) / online.length).round();
  }

  // ─── Real-time simulation ─────────────────────────────────────────────────
  void _startRealTimeUpdates() {
    _vitalsTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      for (final p in _patients) {
        if (p.deviceStatus == 'Offline') continue;
        // Small random drift in vitals
        p.heartRate = (p.heartRate + _rand.nextInt(5) - 2).clamp(50, 160);
        p.spo2 = (p.spo2 + _rand.nextInt(3) - 1).clamp(88, 100);
        p.temperature =
            double.parse((p.temperature + (_rand.nextDouble() * 0.2 - 0.1))
                .clamp(97.0, 102.0)
                .toStringAsFixed(1));
        p.steps += _rand.nextInt(10);
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _vitalsTimer?.cancel();
    super.dispose();
  }

  // ─── Patient CRUD ─────────────────────────────────────────────────────────
  void addPatient(Patient patient) {
    _patients.add(patient);
    notifyListeners();
  }

  void updatePatient(String id, Patient updated) {
    final idx = _patients.indexWhere((p) => p.id == id);
    if (idx != -1) {
      _patients[idx] = updated;
      notifyListeners();
    }
  }

  void removePatient(String id) {
    _patients.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  String _nextPatientId() {
    final nums = _patients
        .map((p) => int.tryParse(p.id.replaceAll('P', '')) ?? 0)
        .toList();
    final max = nums.isEmpty ? 0 : nums.reduce((a, b) => a > b ? a : b);
    return 'P${(max + 1).toString().padLeft(3, '0')}';
  }

  Patient buildNewPatient({
    required String name,
    required int age,
    required String condition,
    required String riskLevel,
  }) {
    return Patient(
      id: _nextPatientId(),
      name: name,
      age: age,
      condition: condition,
      riskLevel: riskLevel,
      deviceStatus: 'Online',
      lastSync: 'Just now',
      heartRate: 75 + _rand.nextInt(20),
      spo2: 95 + _rand.nextInt(5),
      temperature: 98.2,
      steps: 0,
    );
  }

  // ─── Alert actions ────────────────────────────────────────────────────────
  void acknowledgeAlert(String id) {
    final alert = _alerts.firstWhere((a) => a.id == id, orElse: () => throw StateError('Not found'));
    alert.status = 'in-progress';
    notifyListeners();
  }

  void escalateAlert(String id) {
    final alert = _alerts.firstWhere((a) => a.id == id, orElse: () => throw StateError('Not found'));
    alert.status = 'escalated';
    notifyListeners();
  }

  void resolveAlert(String id) {
    final alert = _alerts.firstWhere((a) => a.id == id, orElse: () => throw StateError('Not found'));
    alert.status = 'resolved';
    notifyListeners();
  }

  void markAllAlertsRead() {
    for (final a in _alerts) {
      if (a.status == 'new') a.status = 'in-progress';
    }
    notifyListeners();
  }

  // ─── Device actions ───────────────────────────────────────────────────────
  void updateFirmware(String deviceId) {
    final d = _devices.firstWhere((d) => d.id == deviceId, orElse: () => throw StateError('Not found'));
    d.firmware = 'v2.1.1';
    d.logs.insert(0, 'Firmware updated to v2.1.1 — Just now');
    notifyListeners();
  }

  void unpairDevice(String deviceId) {
    _devices.removeWhere((d) => d.id == deviceId);
    notifyListeners();
  }

  // ─── Settings actions ─────────────────────────────────────────────────────
  void setEmailNotifications(bool value) {
    emailNotifications = value;
    notifyListeners();
  }

  void setSmsNotifications(bool value) {
    smsNotifications = value;
    notifyListeners();
  }

  void setAlertThreshold(String value) {
    alertThreshold = value;
    notifyListeners();
  }

  void factoryReset() {
    emailNotifications = true;
    smsNotifications = false;
    alertThreshold = 'medium';
    notifyListeners();
  }

  // ─── Global search ────────────────────────────────────────────────────────
  void setGlobalSearch(String query) {
    globalSearch = query;
    notifyListeners();
  }
}
