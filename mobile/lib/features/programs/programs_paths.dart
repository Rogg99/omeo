/// Chemins du module des programmes (liens profonds compris).
abstract final class ProgramsPaths {
  /// Catalogue et programme en cours (PRG-01).
  static const catalog = '/programs';
  static const program = '/programs/:id';

  /// Ma journée (PRG-03) et la semaine (PRG-04) du programme en cours.
  static const day = '/program/day';
  static const week = '/program/week';

  static String programOf(String id) => '/programs/$id';

  static String dayOf(DateTime date) =>
      '$day?date=${date.toIso8601String().substring(0, 10)}';
}
