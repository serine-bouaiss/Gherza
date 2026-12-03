import 'package:flutter/material.dart';

import '../../core/gherza_widgets.dart';
import 'auth_service.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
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
      await AuthService.instance.signUp(
          name: _name.text, email: _email.text, password: _password.text);
      if (!mounted) return;
      // Back to the page that asked for an account (true = signed in).
      Navigator.of(context).pop(true);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
                      const Text('Create your account',
                          style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                              color: GherzaColors.ink)),
                      const SizedBox(height: 8),
                      const Text(
                          'Save your projects and restore them on any phone.',
                          style: TextStyle(
                              fontSize: 16, color: GherzaColors.inkSoft)),
                      const SizedBox(height: 20),
                      GherzaField(
                        label: 'Name',
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter your name'
                            : null,
                      ),
                      const SizedBox(height: 16),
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
                        hint: 'At least 8 characters',
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        autofillHints: const [AutofillHints.newPassword],
                        validator: (v) => (v == null || v.length < 8)
                            ? 'Use at least 8 characters'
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
                    ],
                  ),
                ),
              ),
              GherzaButton(
                  label: 'Create account',
                  onPressed: _submit,
                  loading: _loading),
              const SizedBox(height: 10),
              const Text(
                'By continuing you accept the Terms and the Privacy Policy.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: GherzaColors.inkSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
