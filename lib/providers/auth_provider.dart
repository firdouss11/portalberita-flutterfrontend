import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;
  bool _isAuthenticated = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _isAuthenticated;

  AuthProvider() {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    _isAuthenticated = await ApiService.isAuthenticated();
    if (_isAuthenticated) {
      await getCurrentUser();
    }
    notifyListeners();
  }

  Future<bool> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result =
          await ApiService.register(
            name: name,
            username: username,
            email: email,
            password: password,
            passwordConfirmation: passwordConfirmation,
          ).timeout(
            const Duration(seconds: 30),
            onTimeout: () => <String, dynamic>{
              'success': false,
              'message': 'Connection timeout',
            },
          );

      if (result['success'] == true && result['user'] != null) {
        _user = result['user'];
        _isAuthenticated = true;
        _error = null;
      } else {
        _error = result['message'] ?? 'Registration failed';
        _isAuthenticated = false;
        _user = null;
      }

      _isLoading = false;
      notifyListeners();
      return result['success'] == true;
    } catch (e) {
      _error = 'Error: ${e.toString()}';
      _isLoading = false;
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await ApiService.login(email: email, password: password)
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () => <String, dynamic>{
              'success': false,
              'message': 'Connection timeout',
            },
          );

      if (result['success'] == true && result['user'] != null) {
        _user = result['user'];
        _isAuthenticated = true;
        _error = null;
      } else {
        _error = result['message'] ?? 'Login failed';
        _isAuthenticated = false;
        _user = null;
      }

      _isLoading = false;
      notifyListeners();
      return result['success'] == true;
    } catch (e) {
      _error = 'Error: ${e.toString()}';
      _isLoading = false;
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await ApiService.logout();
    _user = null;
    _isAuthenticated = false;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> getCurrentUser() async {
    final result = await ApiService.getCurrentUser();
    if (result['success']) {
      _user = result['user'];
    }
    notifyListeners();
  }
}
