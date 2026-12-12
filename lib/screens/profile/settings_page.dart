import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/gherza_widgets.dart';
import '../../cubits/auth_cubit.dart';
import '../../cubits/settings_cubit.dart';
import '../../l10n.dart';
import '../auth/auth_service.dart';
import '../auth/login_page.dart';
import '../../theme.dart';

/// Opened from the gear icon on Profile.
/// Guests see the minimal settings (Preferences, Notifications, Privacy).
/// Logged-in users also get the Account section and Log out.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static void _soon(BuildContext context, String key) => showGherzaSnack(
      context, context.tr('x_soon').replaceAll('{x}', context.tr(key)));

  /// Pick العربية or English (same setting as on the Welcome page).
  Future<void> _chooseLanguage(BuildContext context) async {
    final settings = context.read<SettingsCubit>();
    final current = settings.state.lang;
    final lang = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: context.bg,
        title: Text(ctx.tr('language'),
            style: TextStyle(color: context.ink)),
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
                        style: TextStyle(
                            fontSize: 16, color: context.ink)),
                  ),
                  if (current == code)
                    Icon(Icons.check, color: context.accent),
                ],
              ),
            ),
        ],
      ),
    );
    if (lang != null) settings.setLang(lang);
  }

  /// Terms of use + Privacy policy live under "Privacy & data".
  void _openPrivacy(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.bg,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final key in const ['terms', 'privacy'])
                _Tile(
                  icon: key == 'terms'
                      ? Icons.description_outlined
                      : Icons.shield_outlined,
                  title: ctx.tr(key),
                  trailing: Icon(Icons.chevron_right,
                      color: context.muted),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _soon(context, key);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLogOut(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.bg,
        // Text colors set so they stay readable in dark mode too.
        titleTextStyle: TextStyle(
            fontSize: 22, fontWeight: FontWeight.w600, color: context.ink),
        contentTextStyle:
            TextStyle(fontSize: 14, color: context.muted),
        title: Text(ctx.tr('logout_q')),
        content: Text(ctx.tr('logout_msg')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.tr('cancel'),
                style: TextStyle(color: context.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(ctx.tr('log_out'),
                style: TextStyle(color: context.accent)),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await context.read<AuthCubit>().signOut();
    if (!context.mounted) return;
    // Back to the app as a guest; clear Settings off the stack.
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.read<SettingsCubit>();
    final s = context.watch<SettingsCubit>().state; // rebuild on changes
    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, auth) {
            final user = auth.user; // null = guest
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                // Top bar: back arrow + centered title.
                Row(
                  children: [
                    IconButton(
                      tooltip: context.tr('back'),
                      icon: Icon(Icons.arrow_back,
                          color: context.ink),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: Text(context.tr('settings'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 20, color: context.ink)),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 12),
                _profileCard(context, user),
                const SizedBox(height: 24),

                // ---- Preferences ----
                _Section(
                    icon: Icons.tune, label: context.tr('preferences')),
                _Group(children: [
                  _Tile(
                    icon: s.isDark
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    title: context.tr('appearance'),
                    subtitle: context
                        .tr(s.isDark ? 'dark_mode' : 'light_mode'),
                    trailing: _Toggle(
                        value: s.isDark, onChanged: settings.setDark),
                  ),
                  _Tile(
                    icon: Icons.language,
                    title: context.tr('language'),
                    subtitle: context.tr('language_sub'),
                    trailing: _Value(
                        s.isArabic ? 'العربية' : 'English',
                        chevron: true),
                    onTap: () => _chooseLanguage(context),
                  ),
                  _Tile(
                    icon: Icons.scale_outlined,
                    title: context.tr('units'),
                    subtitle: context.tr('units_sub'),
                    trailing: _Value(context.tr('grams_full')),
                    onTap: () => _soon(context, 'units'),
                  ),
                ]),
                const SizedBox(height: 24),

                // ---- Notifications ----
                _Section(
                    icon: Icons.notifications_none,
                    label: context.tr('notifications')),
                _Group(children: [
                  _Tile(
                    icon: Icons.notifications_none,
                    title: context.tr('row_reminders'),
                    trailing: _Toggle(
                        value: s.rowReminders,
                        onChanged: settings.setRowReminders),
                  ),
                  _Tile(
                    icon: Icons.star_outline,
                    title: context.tr('new_patterns'),
                    trailing: _Toggle(
                        value: s.newPatterns,
                        onChanged: settings.setNewPatterns),
                  ),
                ]),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: Text(context.tr('notif_note'),
                      style: TextStyle(
                          fontSize: 13, color: context.muted)),
                ),
                const SizedBox(height: 24),

                // ---- Account (logged in) / Privacy only (guest) ----
                if (user != null) ...[
                  _Section(
                      icon: Icons.person_outline,
                      label: context.tr('account')),
                  _Group(children: [
                    _Tile(
                      icon: Icons.edit_outlined,
                      title: context.tr('edit_profile'),
                      trailing: const _Value('', chevron: true),
                      onTap: () => _soon(context, 'edit_profile'),
                    ),
                    _Tile(
                      icon: Icons.cloud_outlined,
                      title: context.tr('backup_sync'),
                      trailing: _Value(context.tr('device_only')),
                      onTap: () => _soon(context, 'backup_sync'),
                    ),
                    _Tile(
                      icon: Icons.shield_outlined,
                      title: context.tr('privacy_data'),
                      trailing: const _Value('', chevron: true),
                      onTap: () => _openPrivacy(context),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () => _confirmLogOut(context),
                    icon: const Icon(Icons.logout, size: 20),
                    label: Text(context.tr('log_out'),
                        style: const TextStyle(fontSize: 16)),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      foregroundColor: context.accent,
                      side: BorderSide(color: context.accent),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ] else
                  _Group(children: [
                    _Tile(
                      icon: Icons.shield_outlined,
                      title: context.tr('privacy_data'),
                      trailing: const _Value('', chevron: true),
                      onTap: () => _openPrivacy(context),
                    ),
                  ]),
                const SizedBox(height: 20),
                Center(
                  child: Column(
                    children: [
                      Text('Gherza',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: context.muted)),
                      Text(
                          context.tr(
                              user != null ? 'signed_in' : 'guest_mode'),
                          style: TextStyle(
                              fontSize: 12, color: context.muted)),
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

  /// Top card: the account (logged in) or an invitation to log in (guest).
  Widget _profileCard(BuildContext context, AuthUser? user) {
    return Material(
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: context.isDark
                ? const [AppColors.darkCard, AppColors.darkSoft]
                : const [Color(0xFFF7EAF0), Color(0xFFEBD6E1)],
          ),
        ),
        child: InkWell(
          onTap: user == null
              ? () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LoginPage()))
              : () => _soon(context, 'edit_profile'),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor:
                      user == null ? context.card : context.accent,
                  child: user == null
                      ? Icon(Icons.person_outline,
                          size: 36, color: context.accent)
                      : Text(
                          user.name.isEmpty
                              ? '?'
                              : user.name[0].toUpperCase(),
                          style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              color: context.onAccent)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? context.tr('guest'),
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: context.ink)),
                      const SizedBox(height: 2),
                      Text(user?.email ?? context.tr('login_signup'),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 14, color: context.muted)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: context.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small pink heading with a line after it ("Preferences ─────").
class _Section extends StatelessWidget {
  const _Section({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: context.accent),
          const SizedBox(width: 8),
          Text(label,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: context.accent)),
          const SizedBox(width: 12),
          Expanded(child: Divider(color: context.border)),
        ],
      ),
    );
  }
}

/// White rounded block holding several tiles separated by thin lines.
class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, color: context.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: context.soft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: context.accent, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: context.ink)),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: TextStyle(
                            fontSize: 13, color: context.muted)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

/// Grey value text on the right of a tile, with an optional arrow.
class _Value extends StatelessWidget {
  const _Value(this.text, {this.chevron = false});
  final String text;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (text.isNotEmpty)
          Text(text,
              style: TextStyle(
                  fontSize: 15, color: context.muted)),
        if (chevron) ...[
          const SizedBox(width: 4),
          Icon(Icons.chevron_right, color: context.muted),
        ],
      ],
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      onChanged: onChanged,
      activeThumbColor: Colors.white,
      activeTrackColor: context.accent,
    );
  }
}
