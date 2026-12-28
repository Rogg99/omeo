import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo_annot/app/router.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';

/// Deux onglets : Tâches et Moi.
class HomeShell extends StatelessWidget {
  const HomeShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final index = location.startsWith(Paths.me) ? 1 : 0;
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) =>
            context.go(i == 0 ? Paths.tasks : Paths.me),
        destinations: [
          NavigationDestination(
            icon: const OmeoIcon(OmeoIcons.checklist),
            label: l10n.annotNavTasks,
          ),
          NavigationDestination(
            icon: const OmeoIcon(OmeoIcons.user),
            label: l10n.annotNavMe,
          ),
        ],
      ),
    );
  }
}
