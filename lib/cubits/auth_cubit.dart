import 'package:flutter_bloc/flutter_bloc.dart';

import '../screens/auth/auth_service.dart';

/// Who is signed in.
class AuthState {
  const AuthState({this.user, this.pendingUser});

  /// Signed in with a verified email. null = guest.
  final AuthUser? user;

  /// Signed in, but the email is not verified yet.
  final AuthUser? pendingUser;

  bool get isSignedIn => user != null;
}

/// Sign up, log in, email verification, password reset, log out.
///
/// The work is done by [AuthService] (screens/auth/auth_service.dart, with
/// Firebase Authentication); this Cubit gives the screens its current state.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._auth) : super(_read(_auth)) {
    _auth.addListener(_sync);
  }

  final AuthService _auth;

  static AuthState _read(AuthService a) =>
      AuthState(user: a.user, pendingUser: a.pendingUser);

  void _sync() {
    if (!isClosed) emit(_read(_auth));
  }

  /// Throws [AuthException] (message = translation key) if it fails.
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) => _auth.signUp(name: name, email: email, password: password);

  /// Throws [AuthException] (message = translation key) if it fails.
  Future<void> signIn({required String email, required String password}) =>
      _auth.signIn(email: email, password: password);

  Future<void> sendVerificationEmail() => _auth.sendVerificationEmail();

  /// True once the email is verified.
  Future<bool> refreshVerification() => _auth.refreshVerification();

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordReset(email);

  Future<void> signOut() => _auth.signOut();

  /// Saves the level and language in the user's profile (Firestore), and
  /// sends Firebase emails in that language.
  void useSettings({required int level, required String lang}) =>
      _auth.useSettings(level: level, lang: lang);

  @override
  Future<void> close() {
    _auth.removeListener(_sync);
    return super.close();
  }
}
