import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  String? _token;
  String? _userEmail;
  bool _isLoading = false;
  bool _isAuthenticated = false;

  String? get token => _token;
  String? get userEmail => _userEmail;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;

  final AuthService _authService = AuthService();

  // Initialize authentication state on app start
  Future<void> initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');
      final email = prefs.getString('user_email');

      if (token != null && email != null) {
        _token = token;
        _userEmail = email;
        _isAuthenticated = true;
      }
    } catch (e) {
      print('Error initializing auth: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Login method
  Future<Map<String, dynamic>> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _authService.login(email, password);
      
      if (result['ok'] == true) {
        _token = result['token'];
        _userEmail = email;
        _isAuthenticated = true;

        // Save to persistent storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', _token!);
        await prefs.setString('user_email', _userEmail!);
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'ok': false, 'error': 'NETWORK_ERROR', 'message': 'Connection failed'};
    }
  }

  // Register method
  Future<Map<String, dynamic>> register(String email, String password, String name) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _authService.register(email, password, name);
      
      if (result['ok'] == true) {
        _token = result['token'];
        _userEmail = email;
        _isAuthenticated = true;

        // Save to persistent storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', _token!);
        await prefs.setString('user_email', _userEmail!);
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'ok': false, 'error': 'NETWORK_ERROR', 'message': 'Connection failed'};
    }
  }

  // Logout method
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Clear persistent storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('jwt_token');
      await prefs.remove('user_email');
    } catch (e) {
      print('Error clearing auth data: $e');
    }

    // Clear in-memory state
    _token = null;
    _userEmail = null;
    _isAuthenticated = false;
    _isLoading = false;
    notifyListeners();
  }

  // Clear loading state
  void clearLoading() {
    _isLoading = false;
    notifyListeners();
  }
}
