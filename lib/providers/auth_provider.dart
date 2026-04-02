import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/shift.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _errorMessage;
  
  // Mock database of registered users
  final Map<String, Map<String, dynamic>> _userDatabase = {
    'doctor.smith@stdominic.com': {
      'password': 'doctor123',
      'name': 'Dr. Smith Johnson',
      'role': 'doctor',
      'department': 'Cardiology',
      'specialization': 'Interventional Cardiology',
      'employeeId': 'DOC001',
      'shift': ShiftSchedule.stDominicShifts[0],
    },
    'nurse.maria@stdominic.com': {
      'password': 'nurse123',
      'name': 'Maria Santos',
      'role': 'nurse',
      'department': 'General Ward',
      'specialization': 'Registered Nurse',
      'employeeId': 'NUR001',
      'shift': ShiftSchedule.stDominicShifts[1],
    },
  };

  // Getters
  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get errorMessage => _errorMessage;

  // Validate email format
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    return emailRegex.hasMatch(email);
  }

  // Validate password strength
  bool _isValidPassword(String password) {
    // At least 8 characters
    return password.length >= 8;
  }

  // Login method
  Future<bool> login(String email, String password) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));

      // Validation
      if (email.trim().isEmpty || password.isEmpty) {
        _errorMessage = 'Email and password are required';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (!_isValidEmail(email)) {
        _errorMessage = 'Invalid email format';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Check credentials against mock database
      final userEmail = email.trim().toLowerCase();
      if (_userDatabase.containsKey(userEmail)) {
        final userData = _userDatabase[userEmail]!;
        if (userData['password'] == password) {
          _user = User(
            id: 'user_${DateTime.now().millisecondsSinceEpoch}',
            email: userEmail,
            name: userData['name'],
            role: userData['role'],
            department: userData['department'],
            specialization: userData['specialization'],
            employeeId: userData['employeeId'],
            shift: userData['shift'],
            photoUrl: null,
            loginTime: DateTime.now(),
            createdAt: DateTime.now(),
          );

          _isLoggedIn = true;
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _errorMessage = 'Invalid password';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      } else {
        _errorMessage = 'User not found. Please sign up first.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Login failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Signup method
  Future<bool> signup({
    required String email,
    required String password,
    required String confirmPassword,
    required String fullName,
    required String role,
    required String department,
    required String specialization,
    required String employeeId,
    required String shiftId,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));

      // Validation
      if (email.trim().isEmpty ||
          password.isEmpty ||
          fullName.isEmpty ||
          role.isEmpty ||
          department.isEmpty ||
          employeeId.isEmpty ||
          shiftId.isEmpty) {
        _errorMessage = 'All fields are required';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (!_isValidEmail(email)) {
        _errorMessage = 'Invalid email format';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (!_isValidPassword(password)) {
        _errorMessage = 'Password must be at least 8 characters';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (password != confirmPassword) {
        _errorMessage = 'Passwords do not match';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final userEmail = email.trim().toLowerCase();
      
      // Check if user already exists
      if (_userDatabase.containsKey(userEmail)) {
        _errorMessage = 'This email is already registered';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Get shift object
      final shift = ShiftSchedule.getShiftById(shiftId);
      if (shift == null) {
        _errorMessage = 'Invalid shift selected';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Validate role
      if (role != 'doctor' && role != 'nurse') {
        _errorMessage = 'Invalid role selected';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Create new user in mock database
      _userDatabase[userEmail] = {
        'password': password,
        'name': fullName,
        'role': role,
        'department': department,
        'specialization': specialization,
        'employeeId': employeeId,
        'shift': shift,
      };

      // Auto-login after signup
      _user = User(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        email: userEmail,
        name: fullName,
        role: role,
        department: department,
        specialization: specialization,
        employeeId: employeeId,
        shift: shift,
        photoUrl: null,
        loginTime: DateTime.now(),
        createdAt: DateTime.now(),
      );

      _isLoggedIn = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Signup failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Logout method
  void logout() {
    _user = null;
    _isLoggedIn = false;
    _errorMessage = null;
    notifyListeners();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
