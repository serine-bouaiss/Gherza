import 'package:flutter/foundation.dart';

class AuthUser {
  const AuthUser({
    required this.name,
    required this.email,
    required this.createdAt,
    this.emailVerified = false,
  });
  final String name;
  final String email;
  final DateTime createdAt; // shown as "Member since" on Profile
  final bool emailVerified;

  AuthUser copyWith({bool? emailVerified}) => AuthUser(
        name: name,
        email: email,
        createdAt: createdAt,
        emailVerified: emailVerified ?? this.emailVerified,
      );
}

/// [message] is a translation key from l10n.dart (for example 'err_wrong'),
/// so the pages can show the error in English or Arabic: context.tr(e.message).
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

class _Account {
  _Account(this.name, this.password, this.createdAt, {this.verified = false});
  final String name;
  final String password;
  final DateTime createdAt;
  bool verified;
}

/// Mock auth so the whole flow runs today without a backend.
///
/// The UI only calls signUp / signIn / sendVerificationEmail /
/// refreshVerification / sendPasswordReset / signOut. In the Firebase step
/// only the bodies below change, the pages stay the same.
/// Demo login: malak@example.com / password123 (already verified)
class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();

  final Map<String, _Account> _accounts = {
    'malak@example.com': _Account(
        'Malak', 'password123', DateTime(2026, 12, 1),
        verified: true),
  };
  AuthUser? _current; // signed in, but maybe not verified yet

  /// The signed-in user with a verified email. null = guest.
  /// Everything in the app (Profile, Settings, ensureSignedIn) uses this,
  /// so an unverified account behaves like a guest until it is verified.
  AuthUser? get user =>
      (_current != null && _current!.emailVerified) ? _current : null;

  /// Signed in but still waiting for email verification.
  AuthUser? get pendingUser =>
      (_current != null && !_current!.emailVerified) ? _current : null;

  bool get isSignedIn => user != null;

  Future<void> signUp(
      {required String name,
      required String email,
      required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const AuthException('err_exists');
    }
    final now = DateTime.now();
    _accounts[key] = _Account(name.trim(), password, now);
    _current = AuthUser(name: name.trim(), email: key, createdAt: now);
    notifyListeners();
  }

  Future<void> signIn(
      {required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final key = email.trim().toLowerCase();
    final acc = _accounts[key];
    if (acc == null || acc.password != password) {
      throw const AuthException('err_wrong');
    }
    _current = AuthUser(
        name: acc.name,
        email: key,
        createdAt: acc.createdAt,
        emailVerified: acc.verified);
    notifyListeners();
  }

  /// Sends (or re-sends) the verification link.
  /// Firebase: FirebaseAuth.instance.currentUser!.sendEmailVerification()
  Future<void> sendVerificationEmail() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  /// Asks "has the user opened the link yet?" and returns the answer.
  /// MOCK: always says yes, so the flow can be tried without email.
  /// Firebase: await currentUser.reload(); return currentUser.emailVerified
  Future<bool> refreshVerification() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final u = _current;
    if (u == null) return false;
    _accounts[u.email]?.verified = true;
    _current = u.copyWith(emailVerified: true);
    notifyListeners();
    return true;
  }

  /// Always succeeds so we never reveal which emails have accounts.
  Future<void> sendPasswordReset(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  Future<void> signOut() async {
    _current = null;
    notifyListeners();
  }
}
