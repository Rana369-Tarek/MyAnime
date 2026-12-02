import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myanime_1/models/user_account.dart';

class AuthService extends ChangeNotifier {
  AuthService._();

  static final AuthService instance = AuthService._();

  static const String _accountsKey = 'user_accounts';
  static const String _currentUserKey = 'current_username';

  List<UserAccount> _accounts = [];
  String? _currentUsername;

  bool get isLoggedIn => _currentUsername != null;

  String? get currentUsername => _currentUsername;

  Future<void> initialize() async {
    final preferences = await SharedPreferences.getInstance();

    final storedAccounts = preferences.getString(_accountsKey);
    _currentUsername = preferences.getString(_currentUserKey);

    if (storedAccounts != null) {
      try {
        final decoded = jsonDecode(storedAccounts);

        if (decoded is List) {
          _accounts = decoded
              .whereType<Map>()
              .map(
                (account) => UserAccount.fromJson(
                  Map<String, dynamic>.from(account),
                ),
              )
              .toList();
        }
      } catch (_) {
        _accounts = [];
      }
    }

    if (_currentUsername != null &&
        !_accounts.any((account) => account.username == _currentUsername)) {
      _currentUsername = null;
      await preferences.remove(_currentUserKey);
    }
  }

  Future<String?> signUp({
    required String username,
    required String password,
  }) async {
    final normalizedUsername = username.trim();

    if (normalizedUsername.isEmpty) {
      return 'Username cannot be empty.';
    }

    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }

    final exists = _accounts.any(
      (account) =>
          account.username.toLowerCase() ==
          normalizedUsername.toLowerCase(),
    );

    if (exists) {
      return 'Username already exists.';
    }

    _accounts.add(
      UserAccount(
        username: normalizedUsername,
        password: password,
      ),
    );

    await _saveAccounts();

    return null;
  }

  Future<String?> login({
    required String username,
    required String password,
  }) async {
    final normalizedUsername = username.trim();

    if (normalizedUsername.isEmpty) {
      return 'Username cannot be empty.';
    }

    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }

    final account = _accounts.where(
      (account) =>
          account.username.toLowerCase() ==
              normalizedUsername.toLowerCase() &&
          account.password == password,
    );

    if (account.isEmpty) {
      return 'Wrong username or password.';
    }

    _currentUsername = account.first.username;

    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(
      _currentUserKey,
      _currentUsername!,
    );

    notifyListeners();

    return null;
  }

  Future<void> logout() async {
    _currentUsername = null;

    final preferences = await SharedPreferences.getInstance();

    await preferences.remove(_currentUserKey);

    notifyListeners();
  }

  Future<void> _saveAccounts() async {
    final preferences = await SharedPreferences.getInstance();

    final encoded = jsonEncode(
      _accounts.map((account) => account.toJson()).toList(),
    );

    await preferences.setString(_accountsKey, encoded);
  }
}