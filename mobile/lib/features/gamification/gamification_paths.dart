/// Chemins du module challenges et récompenses (liens profonds compris).
abstract final class GamificationPaths {
  /// Challenges actifs et à relever (CHA-01).
  static const challenges = '/challenges';
  static const challenge = '/challenges/:id';

  /// Un challenge suivi (CHA-02 à CHA-04).
  static const participation = '/participations/:id';

  /// Mes récompenses (REW-01), historique des points (REW-02) et niveau
  /// atteint (REW-03).
  static const rewards = '/rewards';
  static const history = '/rewards/history';
  static const levelUp = '/rewards/level-up';

  static String challengeOf(String id) => '/challenges/$id';

  static String participationOf(String id) => '/participations/$id';
}
