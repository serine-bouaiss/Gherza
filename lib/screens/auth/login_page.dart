import 'package:flutter/material.dart';

import '../../core/gherza_widgets.dart';
import 'auth_service.dart';
import 'reset_password_page.dart';
import 'signup_page.dart';

/// For actions that need an account (pin, start a project, add to stash):
/// returns true right away if signed in, otherwise opens Log in and
/// returns true only if the user signed in (or signed up) there.
Future<bool> ensureSignedIn(BuildContext context) async {
  if (AuthService.instance.isSignedIn) return true;
  final ok = await Navigator.of(context)
      .push<bool>(MaterialPageRoute(builder: (_) => const LoginPage()));
  return ok == true;
}

/// Log in. Closes itself with `true` when the user is signed in.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthService.instance
          .signIn(email: _email.text, password: _password.text);
      if (!mounted) return;
      // Back to the page that asked for an account (true = signed in).
      Navigator.of(context).pop(true);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// "Create an account" link: if the sign up works, close Log in too,
  /// so both go back to the page that asked for an account.
  Future<void> _openSignUp() async {
    final ok = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const SignUpPage()));
    if (ok == true && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GherzaColors.cream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      const GherzaBackButton(),
                      const SizedBox(height: 8),
                      const Text('Welcome back',
                          style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                              color: GherzaColors.ink)),
                      const SizedBox(height: 8),
                      const Text('Log in to sync your projects and stash.',
                          style: TextStyle(
                              fontSize: 16, color: GherzaColors.inkSoft)),
                      const SizedBox(height: 20),
                      GherzaField(
                        label: 'Email',
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        validator: (v) => isValidEmail(v ?? '')
                            ? null
                            : 'Enter a valid email',
                      ),
                      const SizedBox(height: 16),
                      GherzaField(
                        label: 'Password',
                        controller: _password,
                        obscure: _hide,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        autofillHints: const [AutofillHints.password],
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Enter your password'
                            : null,
                        suffix: IconButton(
                          tooltip: _hide ? 'Show password' : 'Hide password',
                          icon: Icon(
                              _hide
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: GherzaColors.inkSoft),
                          onPressed: () => setState(() => _hide = !_hide),
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!,
                            style: const TextStyle(
                                color: GherzaColors.danger, fontSize: 14)),
                      ],
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          style: TextButton.styleFrom(
                              foregroundColor: GherzaColors.primary,
                              minimumSize: const Size(44, 44)),
                          onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const ResetPasswordPage())),
                          child: const Text('Forgot password?'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              GherzaButton(
                  label: 'Log in', onPressed: _submit, loading: _loading),
              const SizedBox(height: 4),
              TextButton(
                style: TextButton.styleFrom(
                    foregroundColor: GherzaColors.primary,
                    minimumSize: const Size(44, 44)),
                onPressed: _openSignUp,
                child: const Text('New to Gherza? Create an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
