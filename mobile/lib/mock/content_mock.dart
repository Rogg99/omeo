import 'package:flutter_riverpod/misc.dart';
import 'package:omeo/features/content/data/content_repository.dart';
import 'package:omeo/mock/mock_backend_provider.dart';
import 'package:omeo/mock/repositories/content_mock_repository.dart';

/// Dépôts simulés du module contenus.
List<Override> contentMockOverrides() => [
  contentRepositoryProvider.overrideWith(
    (ref) => ContentMockRepository(ref.watch(mockBackendProvider)),
  ),
];
