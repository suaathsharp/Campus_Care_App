import 'package:flutter/material.dart';
import '../../../models/user_model.dart';

// Mock credentials — replace with Firebase Auth
const _mockCredentials = {
  'student@university.edu': {'password': 'student123', 'role': 'student'},
  'admin@university.edu':   {'password': 'admin123',   'role': 'admin'},
};

class AuthProvider extends ChangeNotifier {
  UserRole _selectedRole = UserRole.student;
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  String? _errorMessage;

  UserRole get selectedRole => _selectedRole;
  bool get isLoading => _isLoading;
  bool get isPasswordVisible => _isPasswordVisible;
  bool get isStudent => _selectedRole == UserRole.student;
  String? get errorMessage => _errorMessage;

  void setRole(UserRole role) {
    _selectedRole = role;
    _errorMessage = null;
    notifyListeners();
  }

  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Returns UserModel on success, null on failure
  Future<UserModel?> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 1200));

    _isLoading = false;

    final creds = _mockCredentials[email.trim().toLowerCase()];
    if (creds == null || creds['password'] != password) {
      _errorMessage = 'Invalid email or password. Please try again.';
      notifyListeners();
      return null;
    }

    // Role mismatch check
    final credRole = creds['role'];
    if (credRole == 'student' && _selectedRole == UserRole.admin) {
      _errorMessage = 'This account is not an admin account.';
      notifyListeners();
      return null;
    }
    if (credRole == 'admin' && _selectedRole == UserRole.student) {
      _errorMessage = 'This account is not a student account.';
      notifyListeners();
      return null;
    }

    notifyListeners();

    // Return appropriate user
    if (credRole == 'admin') {
      return UserModel(
        id: 'admin-001',
        firstName: 'Admin',
        lastName: 'User',
        email: email,
        phone: '+1 000 000 0000',
        studentId: 'ADMIN-001',
        department: 'University Administration',
        role: UserRole.admin,
        hostelRoom: 'Admin Block',
      );
    }

    return UserModel(
      id: 'u-001',
      firstName: 'Suaath',
      lastName: 'Kumar',
      email: email,
      phone: '+1 234 567 890',
      studentId: 'U-2023-8842',
      department: 'Computer Science & Engineering',
      role: UserRole.student,
      hostelRoom: 'Wing B, Room 402',
    );
  }
}