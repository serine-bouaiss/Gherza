import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/pins_cubit.dart';
import '../cubits/projects_cubit.dart';
import '../data/sample_data.dart';
import '../l10n.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth/login_page.dart';

class PatternDetailScreen extends StatelessWidget {
  final CrochetPattern pattern;
  const PatternDetailScreen({super.key, required this.pattern});

  /// Runs [action] if signed in; guests go through Log in first.
  Future<void> _handleAuthAction(
      BuildContext context, VoidCallback action) async {
    if (await ensureSignedIn(context) && context.mounted) action();
  }

  @override
  Widget build(BuildContext context) {
    final pinned =
        context.select((PinsCubit c) => c.state.contains(pattern.id));

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              // 1. THE SCROLLING IMAGE HEADER
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                stretch: true,
                backgroundColor: context.card,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleIconButton(
                    icon: Icons.arrow_back,
                    light: true, // White circle
                    onTap: () => Navigator.pop(context),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: HeartButton(patternId: pattern.id),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground],
                  background: Hero(
                    tag: 'pattern_image_${pattern.id}',
                    child: _Gallery(pattern: pattern),
                  ),
                ),
              ),

              // 2. THE TEXT & TABS
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pattern.name.get(false), // Force English
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        levelAndTime(context, pattern),
                        style: TextStyle(color: context.muted),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        pattern.description.get(false),
                        style: TextStyle(color: context.muted, height: 1.4),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // 3. PINNING THE TABS
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverAppBarDelegate(
                  TabBar(
                    isScrollable: true,
                    labelColor: context.accent,
                    unselectedLabelColor: context.muted,
                    indicatorColor: context.accent,
                    dividerColor: context.border,
                    tabs: [
                      Tab(text: context.tr('overview')),
                      Tab(text: context.tr('materials')),
                      Tab(text: context.tr('techniques')),
                      Tab(text: context.tr('instructions')),
                    ],
                  ),
                  context.card, // Background color for the pinned tab
                ),
              ),
            ];
          },
          body: TabBarView(
            children: [
              _overview(context),
              _materials(context, false),
              _techniques(context, false),
              _instructions(context, false),
            ],
          ),
        ),

        // 4. BOTTOM ACTION BAR
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: context.card,
            border: Border(top: BorderSide(color: context.border)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _handleAuthAction(context, () {
                        context.read<PinsCubit>().toggle(pattern.id);
                      }),
                      icon: Icon(
                        pinned ? Icons.favorite : Icons.favorite_border,
                      ),
                      label: Text(context.tr(pinned ? 'saved_btn' : 'save')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: () => _handleAuthAction(context, () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final navigator = Navigator.of(context);
                        final notStarted = context.tr('already_started');
                        final startedMsg = context.tr('project_started');
                        final started = await context
                            .read<ProjectsCubit>()
                            .start(pattern);
                        navigator.pop();
                        messenger.showSnackBar(SnackBar(
                          content: Text(started ? startedMsg : notStarted),
                        ));
                      }),
                      child: Text(context.tr('start_project')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- HELPER WIDGETS ---
  Widget _statBox(BuildContext context, String label, String value) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: context.muted, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _overview(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            _statBox(context, context.tr('rows'), '${pattern.rows}'),
            const SizedBox(width: 8),
            _statBox(context, context.tr('hook'), pattern.hook),
            const SizedBox(width: 8),
            _statBox(
              context,
              context.tr('yarn_weight'),
              context.tr('w${pattern.yarnWeight}'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _materials(BuildContext context, bool isAr) {
    final lines = [
      '${context.tr('yarn_label')}: ${context.tr('w${pattern.yarnWeight}')}',
      '${context.tr('colors_label')}: ${pattern.colors.get(isAr)}',
      '${context.tr('hook_label')}: ${pattern.hook}',
      '${context.tr('other_label')}: ${pattern.other.get(isAr)}',
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final l in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text('â€¢  $l', style: const TextStyle(fontSize: 16)),
          ),
      ],
    );
  }

  Widget _techniques(BuildContext context, bool isAr) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final abbr in pattern.techniques)
              Chip(
                backgroundColor: context.soft,
                side: BorderSide.none,
                label: Text(
                  '$abbr Â· ${stitchByAbbr(abbr)?.name.get(isAr) ?? ''}',
                  style: TextStyle(color: context.accent),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _instructions(BuildContext context, bool isAr) {
    final steps = stepsFor(pattern.category);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: context.accent,
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(color: context.onAccent, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    steps[i].get(isAr),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Helper class to pin the TabBar to the top of the screen when scrolling
class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar, this.backgroundColor);

  final TabBar _tabBar;
  final Color backgroundColor;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: backgroundColor, child: _tabBar);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}

/// Swipeable photos with dots
class _Gallery extends StatefulWidget {
  final CrochetPattern pattern;
  const _Gallery({required this.pattern});

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final n = widget.pattern.images.isEmpty ? 1 : widget.pattern.images.length;

    return Container(
      width: double.infinity,
      color: context.soft, // Background color for empty space
      child: Stack(
        children: [
          PageView.builder(
            itemCount: n,
            onPageChanged: (i) => setState(() => _i = i),
            itemBuilder: (_, i) {
              if (widget.pattern.images.isEmpty) {
                return PatternCover(
                  pattern: widget.pattern,
                  index: 0,
                  radius: 0,
                  iconSize: 96,
                );
              }
              return Image.asset(
                widget.pattern.images[i],
                // Using BoxFit.cover so the image touches the edges of the screen
                fit: BoxFit.cover,
                alignment: Alignment.center,
                errorBuilder: (context, error, stackTrace) => PatternCover(
                  pattern: widget.pattern,
                  index: i,
                  radius: 0,
                  iconSize: 96,
                ),
              );
            },
          ),
          if (n > 1)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < n; i++)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == _i ? Colors.white : Colors.white54,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
