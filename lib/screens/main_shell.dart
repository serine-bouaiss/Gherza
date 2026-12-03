import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'profile/profile_page.dart';
import 'projects_screen.dart';
import 'stash/stash_page.dart';

/// Holds the 5 tabs and the bottom navigation bar.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final pages = [
      const HomeScreen(), // Serine
      const ExploreScreen(), // Malak
      const ProjectsScreen(), // Serine
      // Hind. Own messenger so Stash's messages ("Yarn saved", Undo) show
      // above its + button instead of covering it.
      const ScaffoldMessenger(child: StashPage()),
      ProfilePage(
        // Hind
        pinned: s.pins.length,
        projects: s.projects.length,
        completed: s.done.length,
      ),
    ];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: s.tab, children: pages),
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
