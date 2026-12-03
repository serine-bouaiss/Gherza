import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/auth/login_page.dart';
import 'l10n.dart';
import 'models.dart';
import 'screens/pattern_detail_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

const levelKeys = ['beginner', 'intermediate', 'advanced'];
const categories = ['bags', 'toys', 'wearables', 'home'];

String hoursLabel(BuildContext c, CrochetPattern p) =>
    '${p.hoursMin}-${p.hoursMax}${c.isAr ? ' Ø³' : 'h'}';

String levelAndTime(BuildContext c, CrochetPattern p) =>
    '${c.tr(levelKeys[p.level])} Â· ${hoursLabel(c, p)}';

/// Rounded white/dark card with a soft border.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);
    return Material(
      color: context.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: context.border),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Rounded selectable chip (used for tabs and filters).
class PillChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const PillChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? context.accent : context.soft,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected ? context.onAccent : context.accent,
            ),
          ),
        ),
      ),
    );
  }
}

class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool light; // white circle (used on top of a picture)

  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.light = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: light ? Colors.white : context.soft,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            icon,
            size: 20,
            color: light ? AppColors.ink : context.ink,
          ),
        ),
      ),
    );
  }
}

/// The Gherza wordmark (or only the G) tinted with the brand pink.
class LogoMark extends StatelessWidget {
  final double height;
  final bool monogram;
  const LogoMark({super.key, this.height = 40, this.monogram = false});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      monogram ? 'assets/images/logo_g.png' : 'assets/images/logo.png',
      height: height,
      color: context.accent,
      colorBlendMode: BlendMode.srcIn,
      filterQuality: FilterQuality.high,
    );
  }
}

/// Big pink title (or the logo) at the top of each tab.
class PageHeader extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  final bool logo;

  const PageHeader({
    super.key,
    required this.title,
    this.actions = const [],
    this.logo = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: logo
                ? Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: LogoMark(height: 42),
                  )
                : Text(
                    title,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: context.accent,
                    ),
                  ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// The pattern photo (from assets/images). Falls back to a colored tile.
class PatternCover extends StatelessWidget {
  final CrochetPattern pattern;
  final double? size;
  final double radius;
  final double iconSize;
  final int index;

  const PatternCover({
    super.key,
    required this.pattern,
    this.size,
    this.radius = 18,
    this.iconSize = 48,
    this.index = 0,
  });

  Widget _fallback() => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [pattern.color, Color.lerp(pattern.color, Colors.white, 0.4)!],
      ),
    ),
    child: Center(
      child: Icon(pattern.icon, size: iconSize, color: Colors.white),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final n = pattern.images.length;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: n == 0
            ? _fallback()
            : Image.asset(
                pattern.images[index < n ? index : 0],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _fallback(),
              ),
      ),
    );
  }
}

class HeartButton extends StatelessWidget {
  final String patternId;
  const HeartButton({super.key, required this.patternId});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final pinned = s.isPinned(patternId);

    return GestureDetector(
      onTap: () {
        if (!s.isLoggedIn) {
          // If not logged in, open Hind's Log in page
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LoginPage()),
          ).then((_) {
            // If they successfully log in, pin it
            if (s.isLoggedIn) {
              s.togglePin(patternId);
            }
          });
        } else {
          // Already logged in, just pin it
          s.togglePin(patternId);
        }
      },
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(
          pinned ? Icons.favorite : Icons.favorite_border,
          size: 19,
          color: AppColors.dustyPink,
        ),
      ),
    );
  }
}

/// Square picture + name + level/time. Tap opens the pattern detail.
class PatternCard extends StatelessWidget {
  final CrochetPattern pattern;
  const PatternCard({super.key, required this.pattern});

  @override
  Widget build(BuildContext context) {
    final isAr = context.watch<AppState>().isArabic;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PatternDetailScreen(pattern: pattern),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              children: [
                Positioned.fill(child: PatternCover(pattern: pattern)),
                PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: HeartButton(patternId: pattern.id),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            pattern.name.get(isAr),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          Text(
            levelAndTime(context, pattern),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: context.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// Small dialog asking for one line of text. Returns null if cancelled.
Future<String?> askText(
  BuildContext context, {
  required String title,
  required String hint,
  String initial = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (_) =>
        _TextPromptDialog(title: title, hint: hint, initial: initial),
  );
}

class _TextPromptDialog extends StatefulWidget {
  final String title;
  final String hint;
  final String initial;
  const _TextPromptDialog({
    required this.title,
    required this.hint,
    required this.initial,
  });

  @override
  State<_TextPromptDialog> createState() => _TextPromptDialogState();
}

class _TextPromptDialogState extends State<_TextPromptDialog> {
  late final TextEditingController _c = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _c,
        autofocus: true,
        decoration: InputDecoration(hintText: widget.hint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr('cancel')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _c.text.trim()),
          child: Text(context.tr('add')),
        ),
      ],
    );
  }
}
