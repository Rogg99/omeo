import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo_annot/app/router.dart';
import 'package:omeo_annot/features/session/session.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';

/// Onglets Aujourd'hui, Semaine, Arbitrage (validateurs seulement) et Moi,
/// et le bouton « Annoter », qui lance la file à tout moment.
class HomeShell extends ConsumerWidget {
  const HomeShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider).value;
    final validator = session is ReadyState && session.annotator.isValidator;
    final tabs = [
      (Paths.today, OmeoIcons.calendar, l10n.annotNavToday),
      (Paths.week, OmeoIcons.chart, l10n.annotNavWeek),
      if (validator)
        (Paths.arbitration, OmeoIcons.scale, l10n.annotNavArbitration),
      (Paths.me, OmeoIcons.user, l10n.annotNavMe),
    ];
    final index = tabs.indexWhere((tab) => location.startsWith(tab.$1));
    final current = index < 0 ? 0 : index;
    final annotating = {Paths.today, Paths.week}.contains(tabs[current].$1);
    return Scaffold(
      body: child,
      floatingActionButton: annotating
          ? FloatingActionButton.extended(
              onPressed: () => context.push(Paths.review),
              icon: const OmeoIcon(OmeoIcons.play),
              label: Text(l10n.annotDishesAnnotate),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: current,
        onDestinationSelected: (i) => context.go(tabs[i].$1),
        destinations: [
          for (final (_, icon, label) in tabs)
            NavigationDestination(icon: OmeoIcon(icon), label: label),
        ],
      ),
    );
  }
}
