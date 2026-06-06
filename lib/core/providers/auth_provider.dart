import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  List<UserModel> _registeredUsers = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isInitialized = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isInitialized => _isInitialized;

  AuthProvider() {
    _initDefaultUser();
  }

  Future<void> _initDefaultUser() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString('registeredUsers');

    if (usersJson == null) {
      // Create default admin user
      _registeredUsers = [
        UserModel(
          name: 'Dika Rachmawan',
          email: 'dika@email.com',
          password: '123456',
        ),
      ];
      await _saveUsers();
    } else {
      final List<dynamic> decoded = jsonDecode(usersJson);
      _registeredUsers = decoded.map((e) => UserModel.fromJson(e)).toList();
    }

    // Check for active session
    final sessionJson = prefs.getString('currentUser');
    if (sessionJson != null) {
      final sessionData = jsonDecode(sessionJson);
      _currentUser = _registeredUsers.firstWhere(
        (u) => u.email == sessionData['email'],
        orElse: () => UserModel(name: '', email: '', password: ''),
      );
      if (_currentUser!.name.isEmpty) _currentUser = null;
    }
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> _saveUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(_registeredUsers.map((u) => u.toJson()).toList());
    await prefs.setString('registeredUsers', json);
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800)); // Simulate network

    final user = _registeredUsers
        .where(
          (u) =>
              u.email.toLowerCase() == email.toLowerCase() &&
              u.password == password,
        )
        .firstOrNull;

    if (user != null) {
      _currentUser = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'currentUser',
        jsonEncode({'name': user.name, 'email': user.email}),
      );
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
      return true;
    } else {
      _isLoading = false;
      _errorMessage = 'Email atau password salah!';
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    final emailExists = _registeredUsers.any(
      (u) => u.email.toLowerCase() == email.toLowerCase(),
    );

    if (emailExists) {
      _isLoading = false;
      _errorMessage = 'Email ini sudah terdaftar! Gunakan email lain.';
      notifyListeners();
      return false;
    }

    _registeredUsers.add(
      UserModel(name: name, email: email, password: password),
    );
    await _saveUsers();

    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> updatePassword(String newPassword) async {
    if (_currentUser == null) return false;

    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final index = _registeredUsers.indexWhere(
      (u) => u.email == _currentUser!.email,
    );

    if (index != -1) {
      _registeredUsers[index] = _registeredUsers[index].copyWith(
        password: newPassword,
      );
      await _saveUsers();
      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    _currentUser = null;
    _errorMessage = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('currentUser');
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
