import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/auth/application/session.dart';
import 'package:omeo/features/auth/presentation/entry_screens.dart';
import 'package:omeo/features/meals/application/quotas_controller.dart';
import 'package:omeo/features/profile/application/app_settings.dart';
import 'package:omeo/features/profile/presentation/profile_widgets.dart';
import 'package:omeo/features/tracking/application/home_controller.dart';
import 'package:omeo/mock/mock_backend.dart';
import 'package:omeo/mock/mock_backend_provider.dart';

/// Panneau de développement (5 appuis sur la version, PRF-06) : scénario,
/// latence, réseau, langue et remise à zéro. N'existe que dans le flavor
/// mock ; ses libellés techniques ne sont pas traduits.
class DevPanelScreen extends ConsumerStatefulWidget {
  const DevPanelScreen({super.key});

  @override
  ConsumerState<DevPanelScreen> createState() => _DevPanelScreenState();
}

class _DevPanelScreenState extends ConsumerState<DevPanelScreen> {
  static const _latencies = [0, 300, 1000, 3000];

  MockBackend get _backend => ref.read(mockBackendProvider);

  /// Relit les données principales après un changement du faux serveur.
  void _refresh() {
    ref
      ..invalidate(meProvider)
      ..invalidate(homeProvider)
      ..invalidate(quotasProvider);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final backend = _backend;
    final language =
        ref.watch(appSettingsProvider).languageCode ??
        Localizations.localeOf(context).languageCode;
    return SettingsPage(
      title: 'Développement',
      children: [
        const GroupLabel('Scénario', first: true),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in MockScenario.values)
              OmeoChip(
                label: s.name,
                selected: backend.scenario == s,
                onTap: () {
                  backend.setScenario(s);
                  _refresh();
                },
              ),
          ],
        ),
        const GroupLabel('Latence (ms)'),
        OmeoSegmented<int>(
          selected: backend.latency.inMilliseconds,
          onChanged: (ms) {
            backend.latency = Duration(milliseconds: ms);
            setState(() {});
          },
          segments: [
            for (final ms in _latencies) (value: ms, label: '$ms'),
          ],
        ),
        const GroupLabel('Réseau'),
        OmeoList(
          children: [
            OmeoListTile(
              icon: OmeoIcons.wifiOff,
              title: 'Réseau coupé',
              showChevron: false,
              trailing: OmeoSwitch(
                value: backend.networkDown,
                semanticLabel: 'Réseau coupé',
                onChanged: (down) {
                  backend.setNetworkDown(down: down);
                  setState(() {});
                },
              ),
            ),
          ],
        ),
        GroupLabel(AppLocalizations.of(context).appProfileLanguage),
        LanguageList(
          selected: language,
          onSelect: (code) => unawaited(
            ref.read(appSettingsProvider.notifier).setLanguage(code),
          ),
        ),
        const SizedBox(height: OmeoTokens.space5),
        OmeoButton(
          label: "Remettre l'état à zéro",
          icon: OmeoIcons.refresh,
          variant: OmeoButtonVariant.outline,
          onPressed: () {
            backend.reset();
            _refresh();
          },
        ),
      ],
    );
  }
}
