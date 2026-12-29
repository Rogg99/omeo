import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omeo_annot/features/reliability/warning_banner.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_annot/features/session/session.dart';
import 'package:omeo_annot/features/session/suspended_screen.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' hide Image, Locale;
import 'package:omeo_ui/theme/omeo_theme.dart';

import 'helpers/fakes.dart';

AnnotatorWarning _warning(
  AnnotatorWarningKind kind,
  Map<String, Object> params,
) => AnnotatorWarning(
  id: 'w-${kind.name}',
  kind: kind,
  params: params,
  read: false,
  createdAt: DateTime.utc(2026, 12, 29),
);

void main() {
  late FakeAnnotRepository repo;

  setUp(() => repo = FakeAnnotRepository());

  Future<void> pump(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          annotRepositoryProvider.overrideWithValue(repo),
          sessionProvider.overrideWith(FakeSession.new),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          theme: OmeoTheme.light(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('avertissement expliqué, puis marqué lu', (tester) async {
    repo.warningsValue = [
      _warning(AnnotatorWarningKind.tooFast, {'count': 6}),
    ];
    await pump(tester, const WarningBanner());
    expect(find.textContaining('6 avis en moins de 2 secondes'), findsOne);
    await tester.tap(find.text('J’ai compris'));
    await tester.pumpAndSettle();
    expect(repo.warningsRead, 1);
    expect(find.textContaining('trop vite'), findsNothing);
  });

  testWidgets('la suspension n’a pas de bandeau', (tester) async {
    repo.warningsValue = [
      _warning(AnnotatorWarningKind.suspended, {'reason': 'anomaly'}),
    ];
    await pump(tester, const WarningBanner());
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('écran de suspension avec son motif', (tester) async {
    repo.profile = annotatorProfile(
      status: AnnotatorStatusEnum.suspended,
      tier: AnnotatorTier.suspended,
      suspendedReason: AnnotatorSuspendedReasonEnum.anomaly,
    );
    await pump(tester, const SuspendedScreen());
    expect(find.textContaining('très peu de temps'), findsOne);
    expect(find.textContaining('rubrique Aide'), findsOne);
  });

  testWidgets('courbe de fiabilité', (tester) async {
    await pump(
      tester,
      ReliabilityHistory(annotatorStats().reliabilityHistory),
    );
    expect(find.text('Fiabilité sur 4 semaines'), findsOne);
    expect(find.bySemanticsLabel(RegExp('91 %')), findsOne);
  });

  testWidgets('courbe vide avant la première nuit', (tester) async {
    await pump(tester, const ReliabilityHistory([]));
    expect(find.textContaining('première nuit'), findsOne);
  });
}
