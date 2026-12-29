/// Chemins du module abonnement et parrainage (liens profonds compris).
abstract final class SubscriptionPaths {
  /// Présentation d'Omeo Plus.
  static const plus = '/plus';

  /// « Mon abonnement », ouvert depuis le profil.
  static const subscription = '/subscription';
  static const payments = '/subscription/payments';

  /// « Avant de partir », avant la résiliation.
  static const leave = '/subscription/leave';
  static const referral = '/referral';
}
