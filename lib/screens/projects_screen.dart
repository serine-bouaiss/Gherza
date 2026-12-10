import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/nav_cubit.dart';
import '../cubits/projects_cubit.dart';
import '../data/sample_data.dart';
import '../l10n.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'page_parts.dart';
import 'project_detail_screen.dart';

/// Projects tab: "In Progress" and "Completed" lists.
/// Tapping a project in progress opens its page (counter, timer, steps).
class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  bool _showCompleted = false;

  @override
  Widget build(BuildContext context) {
    final projects = context.watch<ProjectsCubit>().state;
    final list = (_showCompleted ? projects.done : projects.inProgress)
        .where((p) => patternById(p.patternId) != null)
        .toList();

    return Column(
      children: [
        PageHeader(
          title: context.tr('projects'),
          actions: const [HeaderButtons()],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: _SegmentedTabs(
            labels: [context.tr('in_progress'), context.tr('completed')],
            selected: _showCompleted ? 1 : 0,
            onChanged: (i) => setState(() => _showCompleted = i == 1),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? _EmptyState(
                  completed: _showCompleted,
                  onBrowse: () =>
                      context.read<NavCubit>().select(NavCubit.explore),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _ProjectCard(project: list[i]),
                ),
        ),
      ],
    );
  }
}

/// Two-option pill switch ("In Progress" / "Completed").
class _SegmentedTabs extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  const _SegmentedTabs({
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: context.soft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: i == selected ? context.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: i == selected ? context.onAccent : context.accent,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One project in the list: photo, name, start date
/// (+ row and time spent while in progress).
class _ProjectCard extends StatelessWidget {
  final Project project;
  const _ProjectCard({required this.project});

  @override
  Widget build(BuildContext context) {
    final pattern = patternById(project.patternId);
    if (pattern == null) return const SizedBox.shrink();
    final inProgress = !project.completed;

    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: inProgress
          ? () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    ProjectDetailScreen(project: project, pattern: pattern),
              ),
            )
          : null,
      child: Row(
        children: [
          PatternCover(pattern: pattern, size: 64, radius: 12, iconSize: 26),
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
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  fillText(context.tr('started_on'), {
                    'd': fmtDate(context, project.startedAt),
                  }),
                  style: TextStyle(color: context.muted, fontSize: 12),
                ),
                if (inProgress) ...[
                  const SizedBox(height: 6),
                  Text(
                    fillText(context.tr('row_of'), {
                      'a': project.currentRow,
                      'b': project.totalRows,
                    }),
                    style: const TextStyle(fontSize: 13),
                  ),
                  Text(
                    '${context.tr('time_spent')} '
                    '${fmtDuration(context, project.seconds)}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
          if (inProgress) Icon(Icons.chevron_right, color: context.muted),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool completed;
  final VoidCallback onBrowse;
  const _EmptyState({required this.completed, required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              completed ? Icons.emoji_events_outlined : Icons.add_box_outlined,
              size: 48,
              color: context.accent,
            ),
            const SizedBox(height: 12),
            Text(
              context.tr(completed ? 'no_completed' : 'no_in_progress'),
              textAlign: TextAlign.center,
              style: TextStyle(color: context.muted),
            ),
            if (!completed) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onBrowse,
                child: Text(context.tr('browse_patterns')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
