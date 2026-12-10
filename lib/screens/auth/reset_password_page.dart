import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/gherza_widgets.dart';
import '../../cubits/auth_cubit.dart';
import '../../l10n.dart';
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
    String? error;
    try {
      await context.read<AuthCubit>().sendPasswordReset(_email.text);
    } on AuthException catch (e) {
      error = e.message;
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _sent = error == null;
    });
    if (error != null) showGherzaSnack(context, context.tr(error));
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
                      Text(context.tr('reset_title'),
                          style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                              color: GherzaColors.ink)),
                      const SizedBox(height: 8),
                      Text(context.tr('reset_sub'),
                          style: TextStyle(
                              fontSize: 16, color: GherzaColors.inkSoft)),
                      const SizedBox(height: 20),
                      GherzaField(
                        label: context.tr('email'),
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _send(),
                        validator: (v) => isValidEmail(v ?? '')
                            ? null
                            : context.tr('enter_valid_email'),
                      ),
                      if (_sent) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: GherzaColors.blush,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle,
                                  color: GherzaColors.primary),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  context.tr('reset_sent'),
                                  style: const TextStyle(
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
                label: context.tr(_sent ? 'back_to_login' : 'send_reset'),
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
