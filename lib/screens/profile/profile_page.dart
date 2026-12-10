import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/gherza_widgets.dart';
import '../../data/sample_data.dart';
import '../../l10n.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets.dart' show PatternCard, PageHeader, CircleIconButton;
import '../auth/auth_service.dart';
import '../auth/login_page.dart';
import '../crochet_guide_screen.dart';
import 'settings_page.dart';

/// Profile tab. Header: Crochet Guide + Settings buttons (same size as the
/// icons on the other tabs). Counters come from the shared AppState.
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
  static const _levels = ['beginner', 'intermediate', 'advanced'];
  int _tab = 0;

  void _open(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final pinned = samplePatterns.where((p) => app.isPinned(p.id)).toList();
    final totalSeconds = app.projects.fold<int>(0, (a, p) => a + p.seconds);

    return Scaffold(
      backgroundColor: GherzaColors.cream,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: AuthService.instance,
          builder: (context, _) {
            final user = AuthService.instance.user; // null = guest
            final name = user?.name ?? context.tr('guest');
            return Column(
              children: [
                // Same header as the other tabs.
                PageHeader(
                  title: context.tr('profile'),
                  actions: [
                    CircleIconButton(
                      icon: Icons.menu_book_outlined, // Crochet Guide
                      onTap: () => _open(const CrochetGuideScreen()),
                    ),
                    const SizedBox(width: 8),
                    CircleIconButton(
                      icon: Icons.settings_outlined,
                      onTap: () => _open(const SettingsPage()),
                    ),
                  ],
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    children: [
                      const SizedBox(height: 20),
                      Center(
                        child: CircleAvatar(
                          radius: 48,
                          backgroundColor: GherzaColors.blush,
                          child: user == null
                              ? const Icon(Icons.person_outline,
                                  size: 44, color: GherzaColors.primary)
                              : Text(
                                  name.isEmpty ? '?' : name[0].toUpperCase(),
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
                      if (user != null) ...[
                        Center(
                          child: Text(user.email,
                              style: const TextStyle(
                                  fontSize: 14, color: GherzaColors.inkSoft)),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _Chip(
                                icon: Icons.emoji_events_outlined,
                                label: context
                                    .tr(_levels[app.userLevel.clamp(0, 2)])),
                            _Chip(
                                icon: Icons.calendar_today_outlined,
                                label: context.tr('member_since').replaceAll(
                                    '{d}',
                                    fmtMonthYear(context, user.createdAt))),
                          ],
                        ),
                      ],
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _Stat(
                              value: widget.pinned,
                              label: context.tr('pinned')),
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
                      if (user == null)
                        _guestCard(context)
                      else ...[
                        const SizedBox(height: 10),
                        GherzaCard(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          child: Row(
                            children: [
                              const Icon(Icons.timer_outlined,
                                  color: GherzaColors.primary),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(context.tr('time_crocheted'),
                                    style: const TextStyle(
                                        fontSize: 15,
                                        color: GherzaColors.ink)),
                              ),
                              Text(fmtDuration(context, totalSeconds),
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: GherzaColors.ink)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            for (var i = 0; i < _tabs.length; i++)
                              _Pill(
                                label: context.tr(_tabs[i]),
                                selected: i == _tab,
                                onTap: () => setState(() => _tab = i),
                              ),
                          ],
                        ),
                        if (_tab == 0 && pinned.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          // Light theme so the cards stay readable on this
                          // light page when the app is in dark mode.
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
                              itemBuilder: (_, i) =>
                                  PatternCard(pattern: pinned[i]),
                            ),
                          ),
                        ] else ...[
                          const SizedBox(height: 24),
                          Text(context.tr(_empty[_tab]),
                              style: const TextStyle(
                                  color: GherzaColors.inkSoft)),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Guest: one friendly card with a single Log in / Sign up button
  /// (the Log in page already links to Create account).
  Widget _guestCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
        decoration: BoxDecoration(
          color: GherzaColors.blush,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          children: [
            const Icon(Icons.auto_awesome,
                size: 32, color: GherzaColors.primary),
            const SizedBox(height: 10),
            Text(context.tr('guest_title'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: GherzaColors.ink)),
            const SizedBox(height: 8),
            Text(context.tr('guest_sub'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 14, color: GherzaColors.inkSoft)),
            const SizedBox(height: 20),
            GherzaButton(
              label: context.tr('login_signup'),
              onPressed: () => _open(const LoginPage()),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
          color: GherzaColors.blush, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: GherzaColors.primary),
          const SizedBox(width: 8),
          Text(label,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: GherzaColors.primary)),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? GherzaColors.primary : GherzaColors.blush,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Text(label,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : GherzaColors.primary)),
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