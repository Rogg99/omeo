import 'package:flutter_riverpod/misc.dart';
import 'package:omeo/features/marketing/data/marketing_repository.dart';
import 'package:omeo/mock/mock_backend_provider.dart';
import 'package:omeo/mock/repositories/marketing_mock_repository.dart';

/// Dépôt simulé du rapprochement client.
List<Override> marketingMockOverrides() => [
  marketingRepositoryProvider.overrideWith(
    (ref) => MarketingMockRepository(ref.watch(mockBackendProvider)),
  ),
];
