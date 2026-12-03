import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/gherza_widgets.dart';
import '../../data/sample_data.dart';
import '../../l10n.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets.dart' show PatternCard;
import '../auth/auth_service.dart';
import '../auth/login_page.dart';
import '../auth/signup_page.dart';
import 'settings_page.dart';

/// Replaces the "Coming Soon" placeholder on the Profile tab.
/// Counters come from your teammates' features: pass real numbers in.
class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    this.pinned = 0,
    this.projects = 0,
    this.completed = 0,
  });

  final int pinned;
  final int projects;
  final int completed;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Translation keys (l10n.dart).
  static const _tabs = ['my_pins', 'my_patterns', 'my_stitches'];
  static const _empty = [
    'empty_pins',
    'empty_my_patterns',
    'empty_my_stitches',
  ];
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    // Patterns pinned with the heart in Explore (shared AppState).
    final app = context.watch<AppState>();
    final pinned = samplePatterns.where((p) => app.isPinned(p.id)).toList();

    return Scaffold(
      backgroundColor: GherzaColors.cream,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: AuthService.instance,
          builder: (context, _) {
            final user = AuthService.instance.user; // null = guest
            final name = user?.name ?? context.tr('guest');
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(context.tr('profile'),
                          style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                              color: GherzaColors.ink)),
                    ),
                    IconButton(
                      tooltip: context.tr('settings'),
                      style: IconButton.styleFrom(
                          backgroundColor: GherzaColors.border,
                          minimumSize: const Size(44, 44)),
                      icon: const Icon(Icons.settings_outlined,
                          color: GherzaColors.ink),
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const SettingsPage())),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Center(
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: GherzaColors.blush,
                    child: user == null || name.isEmpty
                        ? const Icon(Icons.person_outline,
                            size: 44, color: GherzaColors.primary)
                        : Text(
                            name[0].toUpperCase(),
                            style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.w600,
                                color: GherzaColors.primary),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(name,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: GherzaColors.ink)),
                ),
                if (user != null)
                  Center(
                    child: Text(user.email,
                        style: const TextStyle(
                            fontSize: 14, color: GherzaColors.inkSoft)),
                  )
                else ...[
                  // Guest: offer to create an account or log in.
                  const SizedBox(height: 16),
                  GherzaButton(
                    label: context.tr('create_account'),
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const SignUpPage())),
                  ),
                  const SizedBox(height: 10),
                  GherzaButton(
                    label: context.tr('log_in'),
                    secondary: true,
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LoginPage())),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    _Stat(
                        value: widget.pinned, label: context.tr('pinned')),
                    const SizedBox(width: 10),
                    _Stat(
                        value: widget.projects,
                        label: context.tr('projects')),
                    const SizedBox(width: 10),
                    _Stat(
                        value: widget.completed,
                        label: context.tr('completed')),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    for (var i = 0; i < _tabs.length; i++)
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _tab = i),
                          child: Container(
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: i == _tab
                                      ? GherzaColors.primary
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                            ),
                            child: Text(context.tr(_tabs[i]),
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: i == _tab
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: i == _tab
                                        ? GherzaColors.primary
                                        : GherzaColors.inkSoft)),
                          ),
                        ),
                      ),
                  ],
                ),
                if (_tab == 0 && pinned.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  // Light theme so the cards stay readable on this light
                  // page when the app is in dark mode.
                  Theme(
                    data: buildTheme(Brightness.light),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 230,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.74,
                          ),
                      itemCount: pinned.length,
                      itemBuilder: (_, i) => PatternCard(pattern: pinned[i]),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 32),
                  Center(
                    child: Text(context.tr(_empty[_tab]),
                        style: const TextStyle(color: GherzaColors.inkSoft)),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GherzaCard(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text('$value',
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: GherzaColors.ink)),
            Text(label,
                style: const TextStyle(
                    fontSize: 12, color: GherzaColors.inkSoft)),
          ],
        ),
      ),
    );
  }
}
