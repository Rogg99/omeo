import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo_annot/app/router.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';

/// Trois onglets (Aujourd'hui, Semaine, Moi) et le bouton « Annoter », qui
/// lance la file à tout moment.
class HomeShell extends StatelessWidget {
  const HomeShell({required this.location, required this.child, super.key});

  static const List<String> _tabs = [Paths.today, Paths.week, Paths.me];

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final index = _tabs.indexWhere(location.startsWith);
    return Scaffold(
      body: child,
      floatingActionButton: index == 2
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push(Paths.review),
              icon: const OmeoIcon(OmeoIcons.play),
              label: Text(l10n.annotDishesAnnotate),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index < 0 ? 0 : index,
        onDestinationSelected: (i) => context.go(_tabs[i]),
        destinations: [
          NavigationDestination(
            icon: const OmeoIcon(OmeoIcons.calendar),
            label: l10n.annotNavToday,
          ),
          NavigationDestination(
            icon: const OmeoIcon(OmeoIcons.chart),
            label: l10n.annotNavWeek,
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
