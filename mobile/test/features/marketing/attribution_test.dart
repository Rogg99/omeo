import 'package:flutter_test/flutter_test.dart';
import 'package:omeo/features/marketing/application/attribution_reporter.dart';

void main() {
  test('référent Play : source, campagne et lien court', () {
    final input = attributionFromReferrer(
      'utm_source=partner&utm_medium=qr&utm_campaign=ramadan&link=gym42',
    );
    expect(input?.utmSource, 'partner');
    expect(input?.utmMedium, 'qr');
    expect(input?.utmCampaign, 'ramadan');
    expect(input?.link, 'gym42');
    expect(input?.referrer, 'google_play');
  });

  test('référent vide ou sans source : rien à envoyer', () {
    expect(attributionFromReferrer(null), isNull);
    expect(attributionFromReferrer('  '), isNull);
    expect(attributionFromReferrer('foo=bar'), isNull);
  });

  test('valeurs trop longues tronquées', () {
    final input = attributionFromReferrer('utm_source=${'a' * 200}');
    expect(input?.utmSource?.length, 64);
  });
}
