import 'package:flutter/material.dart';
import 'package:omeo/core/l10n/formatters.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo_api/omeo_api.dart' show LevelInfo;

/// Niveau atteint (REW-03) : apparition courte (moins de 2 s, sans animation
/// si les mouvements sont réduits), puis nouveau nom de niveau.
class LevelUpScreen extends StatelessWidget {
  const LevelUpScreen({required this.level, required this.onDone, super.key});

  final LevelInfo level;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    const onBlack = OmeoTokens.cream50;
    return Scaffold(
      backgroundColor: OmeoTokens.ink950,
      body: SafeArea(
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: motionDuration(context, OmeoTokens.durationSlow),
            curve: OmeoTokens.ease,
            builder: (context, value, child) => Opacity(
              opacity: value,
              child: Transform.scale(scale: 0.9 + value * 0.1, child: child),
            ),
            child: Semantics(
              liveRegion: true,
              label: l.appRewardsLevelSemantics(level.rank, level.name),
              excludeSemantics: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Eyebrow(
                    l.appRewardsNewLevel,
                    color: OmeoTokens.orange500,
                  ),
                  const SizedBox(height: OmeoTokens.space3),
                  Text(
                    context.number(level.rank),
                    style: text.displayLarge?.copyWith(
                      fontSize: 140,
                      height: 1,
                      fontWeight: OmeoTokens.weightBold,
                      color: onBlack,
                    ),
                  ),
                  const SizedBox(height: OmeoTokens.space2),
                  Text(
                    level.name,
                    style: text.headlineLarge?.copyWith(color: onBlack),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: OmeoButton(
          label: l.appRewardsLevelUpCta,
          variant: OmeoButtonVariant.white,
          onPressed: onDone,
        ),
      ),
    );
  }
}
