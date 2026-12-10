import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/gherza_widgets.dart';
import '../../cubits/auth_cubit.dart';
import '../../l10n.dart';
import 'auth_service.dart';
import 'verify_email_page.dart';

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
      await context.read<AuthCubit>().signUp(
          name: _name.text, email: _email.text, password: _password.text);
      if (!mounted) return;
      // New accounts must verify their email before they count as signed in.
      final ok = await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (_) => const VerifyEmailPage()));
      if (ok != true || !mounted) return;
      // Back to the page that asked for an account (true = signed in).
      Navigator.of(context).pop(true);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = context.tr(e.message));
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
                      Text(context.tr('signup_title'),
                          style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                              color: GherzaColors.ink)),
                      const SizedBox(height: 8),
                      Text(context.tr('signup_sub'),
                          style: TextStyle(
                              fontSize: 16, color: GherzaColors.inkSoft)),
                      const SizedBox(height: 20),
                      GherzaField(
                        label: context.tr('name'),
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? context.tr('enter_your_name')
                            : null,
                      ),
                      const SizedBox(height: 16),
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
                        hint: context.tr('pass_hint'),
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        autofillHints: const [AutofillHints.newPassword],
                        validator: (v) => (v == null || v.length < 8)
                            ? context.tr('pass_short')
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
                    ],
                  ),
                ),
              ),
              GherzaButton(
                  label: context.tr('create_account'),
                  onPressed: _submit,
                  loading: _loading),
              const SizedBox(height: 10),
              Text(
                context.tr('accept_terms'),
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
