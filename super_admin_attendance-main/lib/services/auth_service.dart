import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/admin_model.dart';

class AuthService extends ChangeNotifier {
  AdminModel? currentUser;
  bool isLoading = true;
  String? errorMessage;

  Future<void> checkLoginStatus() async {
    isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    String? userStr = prefs.getString('currentUser');
    
    if (userStr != null) {
      currentUser = AdminModel.fromJson(json.decode(userStr));
    }
    
    isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      // Load Super Admin credentials from admin.json
      String superAdminStr = await rootBundle.loadString('assets/data/admin.json');
      List<dynamic> saList = json.decode(superAdminStr);
      
      // Load other admins from shared_prefs or assets/data/admins.json
      // Actually, we could just check if it's the super admin or a regular admin.
      AdminModel? matchedUser;
      
      for (var userJson in saList) {
        if (userJson['email'] == email && userJson['password'] == password) {
          matchedUser = AdminModel.fromJson(userJson);
          break;
        }
      }

      // If not super admin, check regular admins
      if (matchedUser == null) {
        final prefs = await SharedPreferences.getInstance();
        String? adminsStr = prefs.getString('admins');
        List<dynamic> adminList = [];
        if (adminsStr != null) {
          adminList = json.decode(adminsStr);
        } else {
          String jsonString = await rootBundle.loadString('assets/data/admins.json');
          adminList = json.decode(jsonString);
        }
        
        for (var userJson in adminList) {
          // Assume regular admins use email as password for dummy login (or add pass to dummy admin)
          // For now, let's just assume pass is 123456
          if (userJson['email'] == email && password == '123456' && userJson['status'] == 'active') {
            matchedUser = AdminModel.fromJson(userJson);
            break;
          }
        }
      }

      if (matchedUser != null) {
        if (matchedUser.status == 'blocked') {
          errorMessage = "Account is blocked.";
          isLoading = false;
          notifyListeners();
          return false;
        }
        currentUser = matchedUser;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('currentUser', json.encode(currentUser!.toJson()));
        isLoading = false;
        notifyListeners();
        return true;
      } else {
        errorMessage = "Invalid email or password";
      }
    } catch (e) {
      errorMessage = "Error logging in: $e";
    }

    isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('currentUser');
    currentUser = null;
    notifyListeners();
  }

  Future<void> updateProfilePhoto(String photoPath) async {
    if (currentUser != null) {
      currentUser = AdminModel(
        email: currentUser!.email,
        name: currentUser!.name,
        role: currentUser!.role,
        photo: photoPath,
        id: currentUser!.id,
        status: currentUser!.status,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('currentUser', json.encode(currentUser!.toJson()));
      notifyListeners();
    }
  }
}
