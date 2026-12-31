import 'package:flutter/material.dart';

class AuthUser {
  final String name;
  final String email;

  const AuthUser({
    required this.name,
    required this.email,
  });
}

/// Manages local email/password authentication for DinoDig.
/// Replace the in-memory store with Firebase Auth or a REST API
/// when connecting a live backend.
class AuthState extends ChangeNotifier {
  final Map<String, ({String name, String password})> _accounts = {};
  AuthUser? _currentUser;

  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  String? register({
    required String name,
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = name.trim();

    if (trimmedName.isEmpty) {
      return 'Please enter your explorer name.';
    }
    if (!_isValidEmail(normalizedEmail)) {
      return 'Please enter a valid email address.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters long.';
    }
    if (_accounts.containsKey(normalizedEmail)) {
      return 'An account with this email already exists.';
    }

    _accounts[normalizedEmail] = (name: trimmedName, password: password);
    _currentUser = AuthUser(name: trimmedName, email: normalizedEmail);
    notifyListeners();
    return null;
  }

  String? login({
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();

    if (!_isValidEmail(normalizedEmail)) {
      return 'Please enter a valid email address.';
    }
    if (password.isEmpty) {
      return 'Please enter your password.';
    }

    final account = _accounts[normalizedEmail];
    if (account == null || account.password != password) {
      return 'Incorrect email or password. Please try again.';
    }

    _currentUser = AuthUser(name: account.name, email: normalizedEmail);
    notifyListeners();
    return null;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  bool _isValidEmail(String email) {
    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return pattern.hasMatch(email);
  }
}
