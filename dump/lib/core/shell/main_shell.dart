import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  static const _tabs = [
    (icon: Icons.inbox_rounded, label: 'Intake', path: '/intake'),
    (icon: Icons.grid_view_rounded, label: 'Vault', path: '/vault'),
    (icon: Icons.sync_rounded, label: 'Nexus', path: '/nexus'),
    (icon: Icons.science_rounded, label: 'Lab', path: '/lab'),
    (icon: Icons.person_rounded, label: 'Identity', path: '/identity'),
  ];

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final idx = _tabs.indexWhere((t) => t.path == location);
    return idx < 0 ? 1 : idx;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex(context),
        onDestinationSelected: (i) => context.go(_tabs[i].path),
        destinations: _tabs
            .map((t) => NavigationDestination(
                  icon: Icon(t.icon),
                  label: t.label,
                ))
            .toList(),
      ),
    );
  }
}
