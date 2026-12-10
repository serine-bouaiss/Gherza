import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/projects_cubit.dart';
import '../data/sample_data.dart';
import '../l10n.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'page_parts.dart';

/// The page of one project in progress: progress, current step,
/// row counter, timer and notes.
///
/// The row count, timer and step are kept by the ProjectsCubit and saved in
/// the database, so leaving the page and coming back (or pausing and
/// resuming) carries on where it stopped.
/// The timer keeps running if you leave this page without pausing.
class ProjectDetailScreen extends StatefulWidget {
  final Project project;
  final CrochetPattern pattern;

  const ProjectDetailScreen({
    super.key,
    required this.project,
    required this.pattern,
  });

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  late final TextEditingController _note = TextEditingController(
    text: widget.project.note,
  );

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _confirmReset(ProjectsCubit projects, Project p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${ctx.tr('reset')} ${ctx.tr('row_counter')}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.tr('reset')),
          ),
        ],
      ),
    );
    if (ok == true) projects.resetRow(p.id);
  }

  void _complete(ProjectsCubit projects, Project p) {
    projects.complete(p.id); // also stops its timer
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final projects = context.read<ProjectsCubit>();
    // The latest version of this project (it changes with every row/second).
    final id = widget.project.id;
    final (p, running) = context.select(
      (ProjectsCubit c) => (c.state.byId(id), c.state.runningId == id),
    );
    if (p == null) return const Scaffold(); // deleted
    final pattern = widget.pattern;
    final steps = stepsFor(pattern.category);
    final step = p.stepIndex.clamp(0, steps.length - 1);
    final isLastStep = step == steps.length - 1;
    final label = TextStyle(color: context.muted, fontSize: 13);

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: CircleIconButton(
            icon: Icons.chevron_left,
            onTap: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          pattern.name.get(context.isAr),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          // Progress
          AppCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                PatternCover(
                  pattern: pattern,
                  size: 60,
                  radius: 12,
                  iconSize: 24,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fillText(context.tr('row_of'), {
                          'a': p.currentRow,
                          'b': p.totalRows,
                        }),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ProgressBar(value: p.progress),
                      const SizedBox(height: 8),
                      Text(
                        '${fillText(context.tr('percent_done'), {'p': (p.progress * 100).round()})}'
                        ' · ${fmtDuration(context, p.seconds)}',
                        style: TextStyle(color: context.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Current step
          Text(context.tr('current_step'), style: label),
          const SizedBox(height: 6),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fillText(context.tr('step_of'), {
                    'a': step + 1,
                    'b': steps.length,
                  }),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  steps[step].get(context.isAr),
                  style: TextStyle(color: context.muted, height: 1.4),
                ),
                if (pattern.techniques.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final t in pattern.techniques) _Pill(text: t),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Row counter
          Text(context.tr('row_counter'), style: label),
          const SizedBox(height: 6),
          AppCard(
            child: Row(
              children: [
                _CounterButton(
                  icon: Icons.remove,
                  filled: false,
                  onTap: p.currentRow > 0 ? () => projects.decRow(id) : null,
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 72),
                  child: Text(
                    '${p.currentRow}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _CounterButton(
                  icon: Icons.add,
                  filled: true,
                  onTap: p.currentRow < p.totalRows
                      ? () => projects.incRow(id)
                      : null,
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: p.currentRow > 0
                      ? () => _confirmReset(projects, p)
                      : null,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: Text(context.tr('reset')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Timer
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('timer'), style: label),
                      const SizedBox(height: 2),
                      Text(
                        fmtClock(p.seconds),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                if (running)
                  OutlinedButton(
                    onPressed: () => projects.toggleTimer(id),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(110, 44),
                    ),
                    child: Text(context.tr('pause')),
                  )
                else
                  FilledButton(
                    onPressed: () => projects.toggleTimer(id),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(110, 44),
                    ),
                    child: Text(
                      context.tr(p.seconds > 0 ? 'resume' : 'start_timer'),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Notes
          Text(context.tr('notes'), style: label),
          const SizedBox(height: 6),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: TextField(
              controller: _note,
              minLines: 2,
              maxLines: 5,
              onChanged: (v) => projects.setNote(id, v),
              decoration: InputDecoration(
                hintText: context.tr('note_hint'),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),

      // Previous / Next step (the last step finishes the project)
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  onPressed: step > 0
                      ? () => projects.setStep(id, step - 1, steps.length)
                      : null,
                  child: Text(context.tr('previous')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: isLastStep ? 3 : 2,
                child: FilledButton(
                  onPressed: isLastStep
                      ? () => _complete(projects, p)
                      : () => projects.setStep(id, step + 1, steps.length),
                  child: Text(
                    context.tr(isLastStep ? 'mark_done' : 'next_step'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round − / + button of the row counter.
class _CounterButton extends StatelessWidget {
  final IconData icon;
  final bool filled;
  final VoidCallback? onTap;

  const _CounterButton({
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = context.accent.withValues(alpha: onTap == null ? 0.35 : 1);
    return Material(
      color: filled ? color : Colors.transparent,
      shape: CircleBorder(
        side: filled ? BorderSide.none : BorderSide(color: color, width: 1.5),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(icon, color: filled ? context.onAccent : color),
        ),
      ),
    );
  }
}

/// Small pink tag for a stitch abbreviation (dc, sl st, ch...).
class _Pill extends StatelessWidget {
  final String text;
  const _Pill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: context.soft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(text, style: TextStyle(color: context.accent, fontSize: 12)),
    );
  }
}
