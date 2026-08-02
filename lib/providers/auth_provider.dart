import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  static const String baseUrl = "https://rankgpt.axonhub.ir/api";

  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _errorMessage;
  String? _username;

  bool get isAuthenticated => _isAuthenticated;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  String? get username => _username;

  AuthProvider() {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    _username = prefs.getString('username');
    if (token != null) {
      _isAuthenticated = true;
      notifyListeners();
    }
  }

  String _parseApiError(http.Response response) {
    try {
      final errorData = jsonDecode(response.body);
      if (errorData.containsKey('detail')) {
        final detail = errorData['detail'];

        if (detail is String) {
          return detail;
        }

        if (detail is List && detail.isNotEmpty) {
          final firstError = detail.first;
          if (firstError is Map && firstError.containsKey('msg')) {
            final field = (firstError['loc'] as List).last;
            return "Field '$field': ${firstError['msg']}";
          }
        }
      }
    } catch (_) {}
    return "Server Error (${response.statusCode})";
  }

  Future<bool> register(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/register"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['access_token'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        await prefs.setString('username', username);

        _isAuthenticated = true;
        _username = username;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = _parseApiError(response);
      }
    } catch (e) {
      _errorMessage = "Network Error: Cannot connect to server.";
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/login"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['access_token'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        await prefs.setString('username', username);

        _isAuthenticated = true;
        _username = username;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = _parseApiError(response);
      }
    } catch (e) {
      _errorMessage = "Network Error: Cannot connect to server.";
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('username');
    _isAuthenticated = false;
    _username = null;
    notifyListeners();
  }
}
