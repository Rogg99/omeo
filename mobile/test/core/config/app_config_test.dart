import 'package:flutter_test/flutter_test.dart';
import 'package:omeo/core/config/app_config.dart';

void main() {
  AppConfig config(Flavor flavor, String url) =>
      AppConfig(flavor: flavor, dataSource: DataSource.api, apiBaseUrl: url);

  test('mock et dev démarrent sans HTTPS ni épinglage', () {
    expect(
      () => const AppConfig(
        flavor: Flavor.mock,
        dataSource: DataSource.mock,
        apiBaseUrl: '',
      ).validate(),
      returnsNormally,
    );
    expect(
      () => config(Flavor.dev, 'http://10.0.2.2/api/v1').validate(),
      returnsNormally,
    );
    expect(config(Flavor.dev, 'x').pinTls, isFalse);
  });

  test('staging et prod exigent HTTPS et épinglent le TLS', () {
    const url = 'https://api.my-omeo.app/api/v1';
    expect(() => config(Flavor.prod, url).validate(), returnsNormally);
    expect(
      () => config(Flavor.staging, 'http://api.my-omeo.app').validate(),
      throwsStateError,
    );
    expect(config(Flavor.prod, url).pinTls, isTrue);
    expect(config(Flavor.staging, url).pinTls, isTrue);
  });

  test('dev sans URL refusé', () {
    expect(() => config(Flavor.dev, '').validate(), throwsStateError);
  });

  test('outils de développement en mock et dev seulement', () {
    expect(config(Flavor.dev, 'x').devToolsEnabled, isTrue);
    expect(config(Flavor.prod, 'x').devToolsEnabled, isFalse);
  });
}
