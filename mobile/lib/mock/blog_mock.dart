import 'package:flutter_riverpod/misc.dart';
import 'package:omeo/features/blog/data/blog_repository.dart';
import 'package:omeo/mock/mock_backend_provider.dart';
import 'package:omeo/mock/repositories/blog_mock_repository.dart';

/// Dépôt simulé du blog.
List<Override> blogMockOverrides() => [
  blogRepositoryProvider.overrideWith(
    (ref) => BlogMockRepository(ref.watch(mockBackendProvider)),
  ),
];
