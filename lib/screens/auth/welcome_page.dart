import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubits/settings_cubit.dart';
import '../../l10n.dart';
import '../../theme.dart';
import '../../widgets.dart';
import 'login_page.dart';
import 'signup_page.dart';

/// First-launch page: choose language and skill level, then create an
/// account, log in, or skip and browse as a guest.
/// Shown only once (SettingsState.onboarded); see AppStart.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  /// Opens Sign up / Log in. If the user ends up signed in, the welcome
  /// is done and AppStart shows the app.
  Future<void> _openAuth(BuildContext context, Widget page) async {
    final settings = context.read<SettingsCubit>();
    final ok = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => page));
    if (ok == true) settings.finishOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.read<SettingsCubit>();
    final s = context.watch<SettingsCubit>().state;
    const titleStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          children: [
            const Center(child: LogoMark(height: 64)),
            const SizedBox(height: 8),
            Text(
              context.tr('tagline_short'),
              textAlign: TextAlign.center,
              style: TextStyle(color: context.muted, fontSize: 16),
            ),
            const SizedBox(height: 28),

            // Language
            Text(context.tr('choose_language'), style: titleStyle),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: PillChip(
                    label: 'العربية',
                    selected: s.isArabic,
                    onTap: () => settings.setLang('ar'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: PillChip(
                    label: 'English',
                    selected: !s.isArabic,
                    onTap: () => settings.setLang('en'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Skill level
            Text(context.tr('skill_level'), style: titleStyle),
            const SizedBox(height: 10),
            for (var i = 0; i < levelKeys.length; i++) ...[
              _LevelOption(
                title: context.tr(levelKeys[i]),
                subtitle: context.tr('lvl_${levelKeys[i]}_sub'),
                selected: s.level == i,
                onTap: () => settings.setLevel(i),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 14),

            // Account
            FilledButton(
              onPressed: () => _openAuth(context, const SignUpPage()),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(context.tr('create_account')),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => _openAuth(context, const LoginPage()),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(context.tr('log_in')),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: settings.finishOnboarding,
              style: TextButton.styleFrom(foregroundColor: context.ink),
              child: Text(context.tr('skip')),
            ),
            Text(
              context.tr('account_later'),
              textAlign: TextAlign.center,
              style: TextStyle(color: context.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

/// One skill level card with a round selector on the end.
class _LevelOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _LevelOption({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? context.soft : context.card,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? context.accent : context.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(color: context.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: context.accent, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: selected
                      ? Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: context.accent,
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
