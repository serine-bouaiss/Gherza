import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/settings_cubit.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'crochet_guide_screen.dart';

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

/// Moon (dark mode) and book (Crochet Guide) buttons at the top of a page,
/// same as on the Explore page.
class HeaderButtons extends StatelessWidget {
  const HeaderButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.read<SettingsCubit>();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleIconButton(
          icon: context.isDark ? Icons.light_mode : Icons.dark_mode_outlined,
          onTap: () => settings.setDark(!settings.state.isDark),
        ),
        const SizedBox(width: 8),
        CircleIconButton(
          icon: Icons.menu_book_outlined,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CrochetGuideScreen()),
          ),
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
