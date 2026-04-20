import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  bool _initialized = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  bool get initialized => _initialized;

  AuthService() {
    _loadSession();
  }

  Future<void> _loadSession() async {
    _setLoading(true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJsonString = prefs.getString('current_user');
      if (userJsonString != null) {
        _currentUser = UserModel.fromJson(json.decode(userJsonString));
      }
    } catch (e) {
      debugPrint('Error loading session: $e');
    }
    _initialized = true;
    _setLoading(false);
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      final String response = await rootBundle.loadString('assets/users.json');
      final List<dynamic> usersData = json.decode(response);

      for (var userData in usersData) {
        if (userData['email'] == email && userData['password'] == password) {
          _currentUser = UserModel.fromJson(userData);
          await _saveSession(_currentUser!);
          _setLoading(false);
          return true;
        }
      }
    } catch (e) {
      debugPrint('Login error: $e');
    }
    _setLoading(false);
    return false;
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user');
    notifyListeners();
  }

  Future<void> updateUser(UserModel updatedUser) async {
    _currentUser = updatedUser;
    await _saveSession(updatedUser);
    notifyListeners();
  }

  Future<void> _saveSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user', json.encode(user.toJson()));
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
