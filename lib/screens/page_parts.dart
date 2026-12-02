import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

// Small pieces shared by the Home and Projects pages.

/// Fills the {a}, {b}... placeholders of a translated text.
String fillText(String text, Map<String, Object> values) => values.entries
    .fold(text, (t, e) => t.replaceAll('{${e.key}}', '${e.value}'));

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "May 5, 2025" (or 5/5/2025 in Arabic).
String fmtDate(BuildContext context, DateTime d) => context.isAr
    ? '${d.day}/${d.month}/${d.year}'
    : '${_months[d.month - 1]} ${d.day}, ${d.year}';

/// Moon (dark mode) and pencil (edit name) buttons at the top of a page.
class HeaderButtons extends StatelessWidget {
  const HeaderButtons({super.key});

  Future<void> _editName(BuildContext context) async {
    final s = context.read<AppState>();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(initial: s.userName),
    );
    if (name != null) s.setName(name);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleIconButton(
          icon: context.isDark ? Icons.light_mode : Icons.dark_mode_outlined,
          onTap: () => s.setDark(!s.isDark),
        ),
        const SizedBox(width: 8),
        CircleIconButton(
          icon: Icons.edit_outlined,
          onTap: () => _editName(context),
        ),
      ],
    );
  }
}

/// Thin rounded pink progress bar.
class ProgressBar extends StatelessWidget {
  final double value; // 0..1
  const ProgressBar({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(99);
    return Container(
      height: 6,
      decoration: BoxDecoration(color: context.soft, borderRadius: radius),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: value,
          child: Container(
            decoration: BoxDecoration(
              color: context.accent,
              borderRadius: radius,
            ),
          ),
        ),
      ),
    );
  }
}

/// Small dialog to change the name shown in the Home greeting.
class _NameDialog extends StatefulWidget {
  final String initial;
  const _NameDialog({required this.initial});

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _c = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(context, _c.text.trim());

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr('display_name')),
      content: TextField(
        controller: _c,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr('cancel')),
        ),
        TextButton(onPressed: _save, child: Text(context.tr('save'))),
      ],
    );
  }
}
