@Tags(['network'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:omeo/core/api/tls_roots.dart';

/// Vérifie contre les vrais serveurs que les racines épinglées suffisent.
void main() {
  for (final host in ['api.my-omeo.app', 'staging-api.my-omeo.app']) {
    test('$host est reconnu avec les seules racines épinglées', () async {
      final context = SecurityContext()
        ..setTrustedCertificatesBytes(utf8.encode(apiTrustedRootsPem));
      final socket = await SecureSocket.connect(host, 443, context: context);
      await socket.close();
    });
  }

  test('un hôte hors de ces autorités est refusé', () async {
    final context = SecurityContext()
      ..setTrustedCertificatesBytes(utf8.encode(apiTrustedRootsPem));
    await expectLater(
      SecureSocket.connect('www.microsoft.com', 443, context: context),
      throwsA(isA<HandshakeException>()),
    );
  });
}
