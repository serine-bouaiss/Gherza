import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/gherza_widgets.dart';
import '../../cubits/auth_cubit.dart';
import '../../l10n.dart';
import 'auth_service.dart';
import 'reset_password_page.dart';
import 'signup_page.dart';
import 'verify_email_page.dart';

/// For actions that need an account (pin, start a project, add to stash):
/// returns true right away if signed in, otherwise opens Log in and
/// returns true only if the user signed in (or signed up) there.
Future<bool> ensureSignedIn(BuildContext context) async {
  if (context.read<AuthCubit>().state.isSignedIn) return true;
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
    final auth = context.read<AuthCubit>();
    try {
      await auth.signIn(email: _email.text, password: _password.text);
      if (!mounted) return;
      // Email not verified yet: ask for it first.
      if (auth.state.pendingUser != null) {
        final ok = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const VerifyEmailPage()));
        if (ok != true || !mounted) return;
      }
      // Back to the page that asked for an account (true = signed in).
      Navigator.of(context).pop(true);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = context.tr(e.message));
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
                      Text(context.tr('welcome_back'),
                          style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                              color: GherzaColors.ink)),
                      const SizedBox(height: 8),
                      Text(context.tr('login_sub'),
                          style: TextStyle(
                              fontSize: 16, color: GherzaColors.inkSoft)),
                      const SizedBox(height: 20),
                      GherzaField(
                        label: context.tr('email'),
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        validator: (v) => isValidEmail(v ?? '')
                            ? null
                            : context.tr('enter_valid_email'),
                      ),
                      const SizedBox(height: 16),
                      GherzaField(
                        label: context.tr('password'),
                        controller: _password,
                        obscure: _hide,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        autofillHints: const [AutofillHints.password],
                        validator: (v) => (v == null || v.isEmpty)
                            ? context.tr('enter_password')
                            : null,
                        suffix: IconButton(
                          tooltip: context.tr(_hide ? 'show_password' : 'hide_password'),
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
                          child: Text(context.tr('forgot_password')),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              GherzaButton(
                  label: context.tr('log_in'),
                  onPressed: _submit,
                  loading: _loading),
              const SizedBox(height: 4),
              TextButton(
                style: TextButton.styleFrom(
                    foregroundColor: GherzaColors.primary,
                    minimumSize: const Size(44, 44)),
                onPressed: _openSignUp,
                child: Text(context.tr('new_to_gherza')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
