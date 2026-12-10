import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/auth_cubit.dart';
import '../cubits/nav_cubit.dart';
import '../cubits/pins_cubit.dart';
import '../cubits/projects_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../data/for_you.dart';
import '../data/sample_data.dart';
import '../l10n.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'page_parts.dart';
import 'pattern_detail_screen.dart';
import 'project_detail_screen.dart';

/// Home tab: greeting, the project in progress and a few "For you" patterns.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greetingKey() {
    final h = DateTime.now().hour;
    if (h < 12) return 'greet_morning';
    if (h < 18) return 'greet_afternoon';
    return 'greet_evening';
  }

  @override
  Widget build(BuildContext context) {
    // Name of the signed-in account (empty for guests).
    final name =
        (context.select((AuthCubit c) => c.state.user?.name) ?? '').trim();
    final project = context.select((ProjectsCubit c) => c.state.current);
    final pins = context.watch<PinsCubit>().state;
    final level = context.select((SettingsCubit c) => c.state.level);
    void openExplore() => context.read<NavCubit>().select(NavCubit.explore);

    final greeting = context.tr(_greetingKey());
    final pattern = project == null ? null : patternById(project.patternId);
    final forYou = forYouPatterns(pins: pins, level: level).take(3).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const PageHeader(
          title: 'Gherza',
          logo: true,
          actions: [HeaderButtons()],
        ),

        // Greeting
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isEmpty ? greeting : '$greeting, $name',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                context.tr('tagline'),
                style: TextStyle(color: context.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Current project
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: project == null || pattern == null
              ? _NoProjectCard(onBrowse: openExplore)
              : _CurrentProjectCard(
                  project: project,
                  pattern: pattern,
                  onContinue: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProjectDetailScreen(
                        project: project,
                        pattern: pattern,
                      ),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 20),

        // For you
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('for_you'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: openExplore,
                child: Text(context.tr('see_all')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: i < forYou.length
                      ? _MiniPatternCard(pattern: forYou[i])
                      : const SizedBox(),
                ),
              ],
            ],
          ),
        ),

        // Hint shown until the user has pinned a few patterns
        if (pins.length < 3) ...[
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.soft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                context.tr('pin_hint'),
                style: TextStyle(color: context.accent, height: 1.4),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CurrentProjectCard extends StatelessWidget {
  final Project project;
  final CrochetPattern pattern;
  final VoidCallback onContinue;

  const _CurrentProjectCard({
    required this.project,
    required this.pattern,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final small = TextStyle(color: context.muted, fontSize: 13);

    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onContinue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('current_project'),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              PatternCover(pattern: pattern, size: 72, radius: 12, iconSize: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pattern.name.get(context.isAr),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fillText(context.tr('row_of'), {
                        'a': project.currentRow,
                        'b': project.totalRows,
                      }),
                      style: small,
                    ),
                    const SizedBox(height: 8),
                    ProgressBar(value: project.progress),
                    const SizedBox(height: 8),
                    Text(
                      fillText(context.tr('spent'), {
                        't': fmtDuration(context, project.seconds),
                      }),
                      style: small,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: onContinue,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.tr('continue_project')),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown instead of the current project card when nothing is in progress.
class _NoProjectCard extends StatelessWidget {
  final VoidCallback onBrowse;
  const _NoProjectCard({required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('current_project'),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 10),
          Text(context.tr('no_project'), style: TextStyle(color: context.muted)),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: onBrowse,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
            ),
            child: Text(context.tr('browse_patterns')),
          ),
        ],
      ),
    );
  }
}

/// Smaller pattern card so three fit side by side on Home.
class _MiniPatternCard extends StatelessWidget {
  final CrochetPattern pattern;
  const _MiniPatternCard({required this.pattern});

  @override
  Widget build(BuildContext context) {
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
                Positioned.fill(
                  child: PatternCover(
                    pattern: pattern,
                    radius: 14,
                    iconSize: 32,
                  ),
                ),
                PositionedDirectional(
                  top: 6,
                  end: 6,
                  child: HeartButton(patternId: pattern.id),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            pattern.name.get(context.isAr),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          Text(
            '${context.tr(levelKeys[pattern.level])} · '
            '${hoursLabel(context, pattern)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: context.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
