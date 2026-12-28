import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/features/meals/presentation/meal_detail_screen.dart';
import 'package:omeo_api/omeo_api.dart' hide Image, Locale;
import 'package:omeo_ui/theme/omeo_theme.dart';

Widget _app(MealVerification verification, List<String> taps) => MaterialApp(
  locale: const Locale('fr'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  theme: OmeoTheme.light(),
  home: Scaffold(
    body: VerificationPanel(
      verification: verification,
      onApply: () => taps.add('apply'),
      onKeep: () => taps.add('keep'),
    ),
  ),
);

void main() {
  testWidgets('en attente : badge seul', (tester) async {
    await tester.pumpWidget(
      _app(
        MealVerification(
          status: AnalysisReviewStatus.pending,
          dish: null,
          applyAvailable: false,
        ),
        [],
      ),
    );
    expect(find.text('En cours de vérification'), findsOneWidget);
    expect(find.text('Appliquer'), findsNothing);
  });

  testWidgets('autre plat : Appliquer ou Garder ma version', (tester) async {
    final taps = <String>[];
    await tester.pumpWidget(
      _app(
        MealVerification(
          status: AnalysisReviewStatus.verified,
          dish: VerifiedDish(key: 'eru', label: 'Eru'),
          applyAvailable: true,
        ),
        taps,
      ),
    );
    expect(find.textContaining('plutôt Eru'), findsOneWidget);
    await tester.tap(find.text('Garder ma version'));
    await tester.tap(find.text('Appliquer'));
    expect(taps, ['keep', 'apply']);
  });

  testWidgets('photo inexploitable : rien ne s’affiche', (tester) async {
    await tester.pumpWidget(
      _app(
        MealVerification(
          status: AnalysisReviewStatus.unusable,
          dish: null,
          applyAvailable: false,
        ),
        [],
      ),
    );
    expect(find.byType(Text), findsNothing);
  });
}
