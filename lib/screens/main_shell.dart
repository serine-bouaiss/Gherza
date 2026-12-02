import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import 'coming_soon_screen.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'projects_screen.dart';

/// Holds the 5 tabs and the bottom navigation bar.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  // ONLY YOUR PAGES ARE ACTIVE.
  // Teammates will replace ComingSoonScreen with their real screens later.
  static const _pages = [
    HomeScreen(), // Serine's page
    ExploreScreen(),
    ProjectsScreen(), // Serine's page
    ComingSoonScreen(title: 'Stash'), // Teammate's page
    ComingSoonScreen(title: 'Profile'), // Teammate's page
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: s.tab, children: _pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: s.tab,
        onDestinationSelected: s.setTab,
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
