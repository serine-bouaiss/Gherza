import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/sample_data.dart';
import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

/// Offline guide: static data, no internet needed.
class CrochetGuideScreen extends StatelessWidget {
  const CrochetGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isAr = context.watch<AppState>().isArabic;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr('crochet_guide')),
          bottom: TabBar(
            isScrollable: true,
            labelColor: context.accent,
            unselectedLabelColor: context.muted,
            indicatorColor: context.accent,
            tabs: [
              Tab(text: context.tr('tutorials')),
              Tab(text: context.tr('stitches')),
              Tab(text: context.tr('yarn_weights')),
              Tab(text: context.tr('hook_sizes')),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _tutorials(context, isAr),
            _stitches(context, isAr),
            _yarnWeights(context, isAr),
            _hookSizes(context),
          ],
        ),
      ),
    );
  }

  Widget _tutorials(BuildContext context, bool isAr) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          context.tr('basic_tech'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        for (final t in tutorialTable)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      t.image,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.title.get(isAr),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          context.tr('coming_soon'),
                          style: TextStyle(color: context.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _stitches(BuildContext context, bool isAr) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final st in stitchTable)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              child: Row(
                children: [
                  Container(
                    width: 64,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: context.soft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      st.abbr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      st.name.get(isAr),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _yarnWeights(BuildContext context, bool isAr) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(context.tr('yarn_note'), style: TextStyle(color: context.muted)),
        const SizedBox(height: 12),
        for (final y in yarnWeightTable)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: context.accent,
                    child: Text(
                      '${y.weight}',
                      style: TextStyle(color: context.onAccent),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      y.name.get(isAr),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(y.hookRange, style: TextStyle(color: context.muted)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _hookSizes(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(context.tr('hook_note'), style: TextStyle(color: context.muted)),
        const SizedBox(height: 12),
        for (final h in hookSizeTable)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      h.mm,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text('US ${h.us}', style: TextStyle(color: context.muted)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
