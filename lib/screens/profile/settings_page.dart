import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/gherza_widgets.dart';
import '../../l10n.dart';
import '../../state/app_state.dart';
import '../auth/auth_service.dart';

/// Opened from the gear icon on Profile. Language, account, Log out.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  /// Pick العربية or English (same setting as on the Welcome page).
  Future<void> _chooseLanguage(BuildContext context) async {
    final s = context.read<AppState>();
    final lang = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: GherzaColors.cream,
        title: Text(ctx.tr('language'),
            style: const TextStyle(color: GherzaColors.ink)),
        children: [
          for (final (code, name) in const [
            ('ar', 'العربية'),
            ('en', 'English'),
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(code),
              child: Row(
                children: [
                  Expanded(
                    child: Text(name,
                        style: const TextStyle(
                            fontSize: 16, color: GherzaColors.ink)),
                  ),
                  if (s.lang == code)
                    const Icon(Icons.check, color: GherzaColors.primary),
                ],
              ),
            ),
        ],
      ),
    );
    if (lang != null) s.setLang(lang);
  }

  Future<void> _confirmLogOut(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: GherzaColors.cream,
        // Text colors set so they stay readable in dark mode too.
        titleTextStyle: const TextStyle(
            fontSize: 22, fontWeight: FontWeight.w600, color: GherzaColors.ink),
        contentTextStyle:
            const TextStyle(fontSize: 14, color: GherzaColors.inkSoft),
        title: Text(ctx.tr('logout_q')),
        content: Text(ctx.tr('logout_msg')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.tr('cancel'),
                style: const TextStyle(color: GherzaColors.inkSoft)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(ctx.tr('log_out'),
                style: const TextStyle(color: GherzaColors.primary)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await AuthService.instance.signOut();
    if (!context.mounted) return;
    // Back to the app as a guest; clear Settings off the stack.
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>(); // rebuild when the language changes
    final user = AuthService.instance.user;
    void soon(String key) => showGherzaSnack(
        context, context.tr('x_soon').replaceAll('{x}', context.tr(key)));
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
                    const SizedBox(height: 8),
                    Text(context.tr('settings'),
                        style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                            color: GherzaColors.ink)),
                    const SizedBox(height: 16),
                    _Row(
                        label: context.tr('language'),
                        value: s.isArabic ? 'العربية' : 'English',
                        onTap: () => _chooseLanguage(context)),
                    _Row(
                        label: context.tr('account'),
                        value: user?.email ?? '',
                        onTap: () => soon('account')),
                    _Row(
                        label: context.tr('terms'),
                        onTap: () => soon('terms')),
                    _Row(
                        label: context.tr('privacy'),
                        onTap: () => soon('privacy')),
                  ],
                ),
              ),
              // Only when someone is logged in (guests have nothing to log out of).
              if (user != null)
                GherzaButton(
                  label: context.tr('log_out'),
                  secondary: true,
                  onPressed: () => _confirmLogOut(context),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, this.value, required this.onTap});
  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GherzaCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 16, color: GherzaColors.ink)),
            ),
            if (value != null && value!.isNotEmpty)
              Flexible(
                child: Text(value!,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14, color: GherzaColors.inkSoft)),
              ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, color: GherzaColors.inkSoft),
          ],
        ),
      ),
    );
  }
}
