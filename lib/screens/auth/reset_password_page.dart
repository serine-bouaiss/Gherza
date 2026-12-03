import 'package:flutter/material.dart';

import '../../core/gherza_widgets.dart';
import 'auth_service.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    await AuthService.instance.sendPasswordReset(_email.text);
    if (mounted) {
      setState(() {
        _loading = false;
        _sent = true;
      });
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
                      const Text('Reset password',
                          style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                              color: GherzaColors.ink)),
                      const SizedBox(height: 8),
                      const Text(
                          'Enter your email and we will send you a link to choose a new password.',
                          style: TextStyle(
                              fontSize: 16, color: GherzaColors.inkSoft)),
                      const SizedBox(height: 20),
                      GherzaField(
                        label: 'Email',
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _send(),
                        validator: (v) => isValidEmail(v ?? '')
                            ? null
                            : 'Enter a valid email',
                      ),
                      if (_sent) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: GherzaColors.blush,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: GherzaColors.primary),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'If an account exists for this email, a reset link is on its way.',
                                  style: TextStyle(
                                      fontSize: 14, color: GherzaColors.ink),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              GherzaButton(
                label: _sent ? 'Back to log in' : 'Send reset link',
                loading: _loading,
                onPressed:
                    _sent ? () => Navigator.of(context).pop() : _send,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
