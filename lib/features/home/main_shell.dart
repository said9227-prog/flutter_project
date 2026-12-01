import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../localization/app_strings.dart';

/// Bottom navigation shell: Home, Tests, Tubes, Tools, Settings.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        key: const Key('mainNavigationBar'),
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (i) => navigationShell.goBranch(
          i,
          initialLocation: i == navigationShell.currentIndex,
        ),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: context.tr('nav_home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.biotech_outlined),
            selectedIcon: const Icon(Icons.biotech),
            label: context.tr('nav_tests'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.bloodtype_outlined),
            selectedIcon: const Icon(Icons.bloodtype),
            label: context.tr('nav_tubes'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.handyman_outlined),
            selectedIcon: const Icon(Icons.handyman),
            label: context.tr('nav_tools'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: context.tr('nav_settings'),
          ),
        ],
      ),
    );
  }
}
