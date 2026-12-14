import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_helper.dart';

class AuthProvider extends ChangeNotifier {
  static const Duration authTimeout = Duration(seconds: 60);

  String? _token;
  String? _userName;
  String? _userEmail;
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
  String? get userEmail => _userEmail;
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
    _userEmail = prefs.getString('userEmail');
    _userRole = prefs.getString('userRole');
    _workerProfileId = prefs.getString('workerProfileId');
    _userId = prefs.getString('userId');
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> updateUserName(String newName) async {
    _userName = newName;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', newName);
    notifyListeners();
  }

  /// Returns 'success', 'timeout', or an error message string.
  Future<String> login(String email, String password) async {
    _lastError = null;
    try {
      final res = await http
          .post(
            Uri.parse('$apiBaseUrl/api/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(authTimeout);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final user = data['user'] ?? {};
        _token = data['token']?.toString();
        _userName = user['name']?.toString();
        _userEmail = user['email']?.toString() ?? email;
        _userRole = user['role']?.toString();
        _workerProfileId = user['workerProfileId']?.toString();
        _userId = (user['id'] ?? user['_id'])?.toString();

        final prefs = await SharedPreferences.getInstance();
        if (_token != null) await prefs.setString('token', _token!);
        if (_userName != null) await prefs.setString('userName', _userName!);
        if (_userEmail != null) await prefs.setString('userEmail', _userEmail!);
        if (_userRole != null) await prefs.setString('userRole', _userRole!);
        if (_workerProfileId != null) {
          await prefs.setString('workerProfileId', _workerProfileId!);
        }
        if (_userId != null) await prefs.setString('userId', _userId!);

        notifyListeners();
        return 'success';
      } else {
        try {
          final body = jsonDecode(res.body);
          _lastError =
              body['error']?.toString() ?? 'Invalid email or password.';
        } catch (_) {
          _lastError = 'Invalid email or password.';
        }
        return _lastError!;
      }
    } on TimeoutException {
      _lastError = 'Server is waking up. Please wait 30 seconds and try again.';
      return 'timeout';
    } on SocketException {
      _lastError = 'Server is waking up. Please wait 30 seconds and try again.';
      return 'timeout';
    } on http.ClientException {
      _lastError = 'Server is waking up. Please wait 30 seconds and try again.';
      return 'timeout';
    } catch (e) {
      _lastError = friendlyApiError(e);
      return _lastError!;
    }
  }

  /// Returns 'success', 'timeout', or an error message string.
  Future<String> register(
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
          .timeout(authTimeout);

      if (res.statusCode == 201 || res.statusCode == 200) {
        return 'success';
      }
      try {
        final body = jsonDecode(res.body);
        _lastError = body['error']?.toString() ??
            'Registration failed. Email might be in use.';
      } catch (_) {
        _lastError = 'Registration failed. Email might be in use.';
      }
      return _lastError!;
    } on TimeoutException {
      _lastError = 'Server is waking up. Please wait 30 seconds and try again.';
      return 'timeout';
    } on SocketException {
      _lastError = 'Server is waking up. Please wait 30 seconds and try again.';
      return 'timeout';
    } on http.ClientException {
      _lastError = 'Server is waking up. Please wait 30 seconds and try again.';
      return 'timeout';
    } catch (e) {
      _lastError = friendlyApiError(e);
      return _lastError!;
    }
  }

  Future<void> loginWithGoogle() async {
    _token = "fake_google_token_123";
    _userName = "Google User";
    _userEmail = "google.user@skillsshare.app";
    _userRole = "client";
    _userId ??= "google_client_user";
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', _token!);
    await prefs.setString('userName', _userName!);
    await prefs.setString('userEmail', _userEmail!);
    await prefs.setString('userRole', _userRole!);
    await prefs.setString('userId', _userId!);
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    _userName = null;
    _userEmail = null;
    _userRole = null;
    _workerProfileId = null;
    _userId = null;
    _lastError = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}
