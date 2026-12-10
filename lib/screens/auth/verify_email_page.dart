import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/gherza_widgets.dart';
import '../../cubits/auth_cubit.dart';
import '../../l10n.dart';
import 'auth_service.dart';

/// Shown after sign up (and after log in with an unverified email).
/// Closes with `true` once the email is verified.
class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key});

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  bool _checking = false;
  bool _sending = false;

  Future<void> _check() async {
    setState(() => _checking = true);
    String message = 'verify_not_yet';
    bool ok = false;
    try {
      ok = await context.read<AuthCubit>().refreshVerification();
    } on AuthException catch (e) {
      message = e.message;
    }
    if (!mounted) return;
    setState(() => _checking = false);
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      showGherzaSnack(context, context.tr(message));
    }
  }

  Future<void> _resend() async {
    setState(() => _sending = true);
    String message = 'verify_sent';
    try {
      await context.read<AuthCubit>().sendVerificationEmail();
    } on AuthException catch (e) {
      message = e.message;
    }
    if (!mounted) return;
    setState(() => _sending = false);
    showGherzaSnack(context, context.tr(message));
  }

  Future<void> _useOther() async {
    await context.read<AuthCubit>().signOut();
    if (mounted) Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final email =
        context.select((AuthCubit c) => c.state.pendingUser?.email) ?? '';
    return Scaffold(
      backgroundColor: GherzaColors.cream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    const GherzaBackButton(),
                    const SizedBox(height: 24),
                    const Center(
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: GherzaColors.blush,
                        child: Icon(Icons.mark_email_unread_outlined,
                            size: 38, color: GherzaColors.primary),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(context.tr('verify_title'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                            color: GherzaColors.ink)),
                    const SizedBox(height: 8),
                    Text(
                        context
                            .tr('verify_sub')
                            .replaceAll('{x}', email),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 16, color: GherzaColors.inkSoft)),
                  ],
                ),
              ),
              GherzaButton(
                  label: context.tr('verify_done'),
                  onPressed: _check,
                  loading: _checking),
              const SizedBox(height: 10),
              GherzaButton(
                  label: context.tr('verify_resend'),
                  secondary: true,
                  onPressed: _resend,
                  loading: _sending),
              TextButton(
                style: TextButton.styleFrom(
                    foregroundColor: GherzaColors.primary,
                    minimumSize: const Size(44, 44)),
                onPressed: _useOther,
                child: Text(context.tr('verify_other')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
