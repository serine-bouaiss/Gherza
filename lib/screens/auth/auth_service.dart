import 'package:flutter/foundation.dart';

class AuthUser {
  const AuthUser({required this.name, required this.email});
  final String name;
  final String email;
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

class _Account {
  _Account(this.name, this.password);
  final String name;
  final String password;
}

/// Mock auth so the whole flow runs today without a backend.
///
/// The UI only calls signUp / signIn / sendPasswordReset / signOut. Replace
/// the bodies with Firebase Auth or your own API and nothing else changes.
/// Demo login: malak@example.com / password123
class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();

  final Map<String, _Account> _accounts = {
    'malak@example.com': _Account('Malak', 'password123'),
  };
  AuthUser? _user;

  AuthUser? get user => _user;
  bool get isSignedIn => _user != null;

  Future<void> signUp(
      {required String name,
      required String email,
      required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const AuthException('An account with this email already exists.');
    }
    _accounts[key] = _Account(name.trim(), password);
    _user = AuthUser(name: name.trim(), email: key);
    notifyListeners();
  }

  Future<void> signIn(
      {required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final key = email.trim().toLowerCase();
    final acc = _accounts[key];
    if (acc == null || acc.password != password) {
      throw const AuthException('Email or password is incorrect.');
    }
    _user = AuthUser(name: acc.name, email: key);
    notifyListeners();
  }

  /// Always succeeds so we never reveal which emails have accounts.
  Future<void> sendPasswordReset(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  Future<void> signOut() async {
    _user = null;
    notifyListeners();
  }
}
