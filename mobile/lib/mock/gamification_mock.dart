import 'package:flutter_riverpod/misc.dart';
import 'package:omeo/features/gamification/data/gamification_repository.dart';
import 'package:omeo/mock/mock_backend_provider.dart';
import 'package:omeo/mock/repositories/gamification_mock_repository.dart';

/// Dépôts simulés des challenges et récompenses.
List<Override> gamificationMockOverrides() => [
  gamificationRepositoryProvider.overrideWith(
    (ref) => GamificationMockRepository(ref.watch(mockBackendProvider)),
  ),
];
