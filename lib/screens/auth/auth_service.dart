import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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

/// Real accounts with Firebase Authentication (project gherza-615a7).
///
/// - Accounts: Firebase console > Authentication > Users.
/// - Profiles: Firebase console > Firestore > users > {user id}
///   (name, email, level, lang, createdAt, updatedAt).
/// - Firebase keeps the user logged in after the app is closed.
///
/// The UI only calls signUp / signIn / sendVerificationEmail /
/// refreshVerification / sendPasswordReset / signOut, through AuthCubit.
class AuthService extends ChangeNotifier {
  AuthService._() {
    _current = _toAuthUser(_auth.currentUser);
    // Fires on log in, log out, and profile changes (name, verified email).
    _auth.userChanges().listen((u) => _set(u));
  }
  static final AuthService instance = AuthService._();

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  AuthUser? _current; // signed in, but maybe not verified yet

  // Settings saved in the profile. Set by [useSettings].
  int _level = 0;
  String _lang = 'en';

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
    await _run(() async {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      final u = cred.user!;
      // The account exists now. If a step below fails, the sign up still
      // counts: the user can resend the email from the Verify page.
      try {
        await u.updateDisplayName(name.trim());
        await u.reload();
      } on FirebaseAuthException catch (e) {
        debugPrint('Name not saved: ${e.code}');
      }
      _set(_auth.currentUser);
      _saveProfile();
      try {
        await u.sendEmailVerification();
      } on FirebaseAuthException catch (e) {
        debugPrint('Verification email not sent: ${e.code}');
      }
    });
  }

  Future<void> signIn(
      {required String email, required String password}) async {
    await _run(() async {
      await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
      _set(_auth.currentUser);
      if (isSignedIn) _saveProfile();
    });
  }

  /// Sends (or re-sends) the verification link.
  Future<void> sendVerificationEmail() async {
    await _run(() async {
      await _auth.currentUser?.sendEmailVerification();
    });
  }

  /// Asks Firebase "has the user opened the link yet?" and returns the answer.
  Future<bool> refreshVerification() async {
    return _run(() async {
      final u = _auth.currentUser;
      if (u == null) return false;
      await u.reload();
      _set(_auth.currentUser);
      if (isSignedIn) _saveProfile();
      return isSignedIn;
    });
  }

  /// Firebase does not say whether the email has an account,
  /// so we never reveal which emails are registered.
  Future<void> sendPasswordReset(String email) async {
    await _run(() => _auth.sendPasswordResetEmail(email: email.trim()));
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _set(null);
  }

  /// The app's level and language. They are saved in the profile, and the
  /// emails from Firebase (verification, reset) use the same language.
  void useSettings({required int level, required String lang}) {
    _level = level;
    _lang = lang;
    _auth.setLanguageCode(lang).catchError((Object e) {
      debugPrint('Firebase language not set: $e');
    });
    if (isSignedIn) _saveProfile();
  }

  // ---------------------------------------------------------------------------

  void _set(User? u) {
    _current = _toAuthUser(u);
    notifyListeners();
  }

  static AuthUser? _toAuthUser(User? u) {
    if (u == null) return null;
    final email = u.email ?? '';
    final name = u.displayName?.trim() ?? '';
    return AuthUser(
      name: name.isNotEmpty ? name : email.split('@').first,
      email: email,
      createdAt: u.metadata.creationTime ?? DateTime.now(),
      emailVerified: u.emailVerified,
    );
  }

  /// Writes users/{uid} in Firestore (only the owner can read or write it,
  /// see firestore.rules). Not awaited: without internet Firestore keeps the
  /// change and sends it later, and the app should not wait for that.
  void _saveProfile() {
    final u = _auth.currentUser;
    final me = _current;
    if (u == null || me == null) return;
    const levels = ['beginner', 'intermediate', 'advanced'];
    _db.collection('users').doc(u.uid).set({
      'name': me.name,
      'email': me.email,
      'emailVerified': me.emailVerified,
      'level': levels[_level.clamp(0, levels.length - 1)],
      'lang': _lang,
      'createdAt': Timestamp.fromDate(me.createdAt),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)).catchError((Object e) {
      debugPrint('Profile not saved: $e');
    });
  }

  /// Runs a Firebase call and turns its errors into [AuthException]s.
  Future<T> _run<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase auth error: ${e.code}');
      throw AuthException(_errorKey(e.code));
    }
  }

  static String _errorKey(String code) => switch (code) {
        'email-already-in-use' => 'err_exists',
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' ||
        'user-disabled' ||
        'INVALID_LOGIN_CREDENTIALS' =>
          'err_wrong',
        'invalid-email' => 'enter_valid_email',
        'weak-password' => 'pass_short',
        'network-request-failed' => 'err_network',
        'too-many-requests' => 'err_too_many',
        _ => 'err_generic',
      };
}
