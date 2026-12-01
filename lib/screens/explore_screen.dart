import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/sample_data.dart';
import '../l10n.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'coming_soon_screen.dart';
import 'crochet_guide_screen.dart'; // Import for the ruler icon

class Filters {
  int? level;
  int? time;
  String? category;
  int? weight;
  bool stashOnly;

  Filters({
    this.level,
    this.time,
    this.category,
    this.weight,
    this.stashOnly = false,
  });

  Filters copy() => Filters(
    level: level,
    time: time,
    category: category,
    weight: weight,
    stashOnly: stashOnly,
  );

  bool get active =>
      level != null ||
      time != null ||
      category != null ||
      weight != null ||
      stashOnly;
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int _tab = 0; // 0 For you, 1 All patterns, 2 Saved
  int _navIndex = 1; // 1 = Explore (Current tab for bottom nav)
  String _query = '';
  Filters _filters = Filters();

  List<CrochetPattern> _filtered(AppState s, Filters f) {
    final List<CrochetPattern> base = _tab == 0
        ? s.forYou()
        : (_tab == 1
              ? [...samplePatterns]
              : samplePatterns.where((p) => s.isPinned(p.id)).toList());
    final q = _query.trim().toLowerCase();
    return base.where((p) {
      if (q.isNotEmpty &&
          !'${p.name.en} ${p.name.ar}'.toLowerCase().contains(q)) {
        return false;
      }
      if (f.level != null && p.level != f.level) return false;
      if (f.category != null && p.category != f.category) return false;
      if (f.weight != null && p.yarnWeight != f.weight) return false;
      if (f.time != null && p.timeBucket != f.time) return false;
      if (f.stashOnly && !s.stashWeights.contains(p.yarnWeight)) return false;
      return true;
    }).toList();
  }

  Future<void> _openFilters() async {
    final s = context.read<AppState>();
    final result = await showModalBottomSheet<Filters>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => FilterSheet(
        initial: _filters,
        countFor: (f) => _filtered(s, f).length,
      ),
    );
    if (!mounted) return;
    if (result != null) setState(() => _filters = result);
  }

  Widget _buildBody(AppState s) {
    final results = _filtered(s, _filters);
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: BorderSide(color: context.border),
    );

    return Column(
      children: [
        // Custom Header matching your screenshot
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('explore'),
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: context.accent,
                  ),
                ),
              ),
              CircleIconButton(
                icon: context.isDark
                    ? Icons.light_mode
                    : Icons.dark_mode_outlined,
                onTap: () => s.setDark(!s.isDark),
              ),
              const SizedBox(width: 8),
              CircleIconButton(
                icon: Icons.menu_book_outlined, // Crochet Guide icon
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CrochetGuideScreen()),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                PillChip(
                  label: context.tr('for_you'),
                  selected: _tab == 0,
                  onTap: () => setState(() => _tab = 0),
                ),
                PillChip(
                  label: context.tr('all_patterns'),
                  selected: _tab == 1,
                  onTap: () => setState(() => _tab = 1),
                ),
                PillChip(
                  label: context.tr('saved_tab'),
                  selected: _tab == 2,
                  onTap: () => setState(() => _tab = 2),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: context.tr('search_hint'),
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: context.card,
                    enabledBorder: outline,
                    focusedBorder: outline,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _openFilters,
                style: IconButton.styleFrom(minimumSize: const Size(52, 52)),
                icon: Icon(_filters.active ? Icons.filter_alt : Icons.tune),
              ),
            ],
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? Center(
                  child: Text(
                    context.tr('no_results'),
                    style: TextStyle(color: context.muted),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 230,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.74,
                  ),
                  itemCount: results.length,
                  itemBuilder: (_, i) => PatternCard(pattern: results[i]),
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();

    // Bottom navigation for teammates' pages
    final pages = [
      const ComingSoonScreen(title: 'Home'),
      _buildBody(s), // Your Explore Screen
      const ComingSoonScreen(title: 'Projects'),
      const ComingSoonScreen(title: 'Stash'),
      const ComingSoonScreen(title: 'Profile'),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _navIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: context.tr('home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.search),
            label: context.tr('explore'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.add_box_outlined),
            selectedIcon: const Icon(Icons.add_box),
            label: context.tr('projects'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.inventory_2_outlined),
            selectedIcon: const Icon(Icons.inventory_2),
            label: context.tr('stash'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: context.tr('profile'),
          ),
        ],
      ),
    );
  }
}

// --- KEEP YOUR EXISTING FilterSheet CODE BELOW ---
class FilterSheet extends StatefulWidget {
  final Filters initial;
  final int Function(Filters) countFor;

  const FilterSheet({super.key, required this.initial, required this.countFor});

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late Filters f = widget.initial.copy();

  Widget _section(String title, List<Widget> chips) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: chips),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr('filters'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => f = Filters()),
                  child: Text(context.tr('reset')),
                ),
              ],
            ),
            _section(context.tr('difficulty'), [
              for (var i = 0; i < 3; i++)
                PillChip(
                  label: context.tr(levelKeys[i]),
                  selected: f.level == i,
                  onTap: () =>
                      setState(() => f.level = f.level == i ? null : i),
                ),
            ]),
            _section(context.tr('time_needed'), [
              for (var i = 0; i < 4; i++)
                PillChip(
                  label: context.tr('t$i'),
                  selected: f.time == i,
                  onTap: () => setState(() => f.time = f.time == i ? null : i),
                ),
            ]),
            _section(context.tr('category'), [
              for (final c in categories)
                PillChip(
                  label: context.tr('cat_$c'),
                  selected: f.category == c,
                  onTap: () =>
                      setState(() => f.category = f.category == c ? null : c),
                ),
            ]),
            _section(context.tr('yarn_weight'), [
              for (final w in [3, 4, 5])
                PillChip(
                  label: context.tr('w$w'),
                  selected: f.weight == w,
                  onTap: () =>
                      setState(() => f.weight = f.weight == w ? null : w),
                ),
            ]),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('stash_only')),
              value: f.stashOnly,
              onChanged: (v) => setState(() => f.stashOnly = v),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, Filters()),
                    child: Text(context.tr('clear_all')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, f),
                    child: Text(
                      context
                          .tr('show_patterns')
                          .replaceAll('{n}', '${widget.countFor(f)}'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
