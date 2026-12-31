import 'package:flutter_test/flutter_test.dart';
import 'package:omeo/features/marketing/domain/current_promo.dart';
import 'package:omeo/features/notifications/notifications_routes.dart';

void main() {
  group('notificationPath', () {
    test('liens actuels', () {
      expect(notificationPath('omeo://plus'), '/plus');
      expect(
        notificationPath('omeo://journal?date=2027-01-01'),
        '/journal?date=2027-01-01',
      );
    });

    test('anciens liens vers leur écran actuel', () {
      expect(notificationPath('omeo://home'), '/');
      expect(notificationPath('omeo://scan'), '/meals/camera');
      expect(notificationPath('omeo://weight'), '/progress/weight');
      expect(notificationPath('omeo://support/42'), '/help/tickets/42');
      expect(
        notificationPath('omeo://profile/data'),
        '/profile/settings/privacy',
      );
    });

    test('jamais de page externe', () {
      expect(notificationPath('https://example.com'), isNull);
      expect(notificationPath('//example.com'), isNull);
    });
  });

  test('une promotion sans forfait listé vaut pour tous', () {
    final promo = CurrentPromo.fromJson({
      'code': 'FETE20',
      'title': 'Fête',
      'message': 'Promo',
      'discount': {'kind': 'percent', 'value': 20, 'label': '-20 %'},
      'plan_codes': <String>[],
      'ends_on': '2027-01-03',
      'poster_url': null,
      'deeplink': 'omeo://plus',
    });
    expect(promo.appliesTo('plus_year'), isTrue);
    expect(promo.label, '-20 %');
  });
}
