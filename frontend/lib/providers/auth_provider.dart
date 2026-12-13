import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_helper.dart';

class AuthProvider extends ChangeNotifier {
  String? _token;
  String? _userName;
  String? _userRole;
  String? _workerProfileId;
  String? _userId;
  String? _lastError;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _token != null;
  bool get isAdmin => isAuthenticated && _userRole == 'admin';
  String? get token => _token;
  String? get userName => _userName;
  String? get userRole => _userRole;
  String? get workerProfileId => _workerProfileId;
  String? get userId => _userId;
  String? get lastError => _lastError;

  AuthProvider() {
    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    _userName = prefs.getString('userName');
    _userRole = prefs.getString('userRole');
    _workerProfileId = prefs.getString('workerProfileId');
    _userId = prefs.getString('userId');
    _isInitialized = true;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _lastError = null;
    try {
      final res = await http
          .post(
            Uri.parse('$apiBaseUrl/api/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(apiTimeout);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final user = data['user'] ?? {};
        _token = data['token']?.toString();
        _userName = user['name']?.toString();
        _userRole = user['role']?.toString();
        _workerProfileId = user['workerProfileId']?.toString();
        _userId = (user['id'] ?? user['_id'])?.toString();

        final prefs = await SharedPreferences.getInstance();
        if (_token != null) await prefs.setString('token', _token!);
        if (_userName != null) await prefs.setString('userName', _userName!);
        if (_userRole != null) await prefs.setString('userRole', _userRole!);
        if (_workerProfileId != null) {
          await prefs.setString('workerProfileId', _workerProfileId!);
        }
        if (_userId != null) await prefs.setString('userId', _userId!);

        notifyListeners();
        return true;
      } else {
        try {
          final body = jsonDecode(res.body);
          _lastError = body['error']?.toString() ?? 'Invalid email or password.';
        } catch (_) {
          _lastError = 'Invalid email or password.';
        }
        return false;
      }
    } catch (e) {
      _lastError = friendlyApiError(e);
      return false;
    }
  }

  Future<bool> register(
    String name,
    String email,
    String password,
    String role,
  ) async {
    _lastError = null;
    try {
      final res = await http
          .post(
            Uri.parse('$apiBaseUrl/api/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name,
              'email': email,
              'password': password,
              'role': role,
            }),
          )
          .timeout(apiTimeout);

      if (res.statusCode == 201 || res.statusCode == 200) {
        return true;
      }
      try {
        final body = jsonDecode(res.body);
        _lastError =
            body['error']?.toString() ?? 'Registration failed. Email might be in use.';
      } catch (_) {
        _lastError = 'Registration failed. Email might be in use.';
      }
      return false;
    } catch (e) {
      _lastError = friendlyApiError(e);
      return false;
    }
  }

  Future<void> loginWithGoogle() async {
    _token = "fake_google_token_123";
    _userName = "Google User";
    _userRole = "client";
    _userId ??= "google_client_user";
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', _token!);
    await prefs.setString('userName', _userName!);
    await prefs.setString('userRole', _userRole!);
    await prefs.setString('userId', _userId!);
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    _userName = null;
    _userRole = null;
    _workerProfileId = null;
    _userId = null;
    _lastError = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}
