import 'package:flutter_riverpod/misc.dart';
import 'package:omeo/features/programs/data/programs_repository.dart';
import 'package:omeo/mock/mock_backend_provider.dart';
import 'package:omeo/mock/repositories/programs_mock_repository.dart';

/// Dépôts simulés du module programmes.
List<Override> programsMockOverrides() => [
  programsRepositoryProvider.overrideWith(
    (ref) => ProgramsMockRepository(ref.watch(mockBackendProvider)),
  ),
];
