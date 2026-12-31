/// Promotion d'un temps fort en cours qui vise l'usager (GET /me/promo).
///
/// Lue sans le client généré (le contrat 1.18.0 n'y est pas encore) : champs
/// du schéma `CurrentPromo`.
final class CurrentPromo {
  const CurrentPromo({
    required this.code,
    required this.title,
    required this.message,
    required this.discountKind,
    required this.discountValue,
    required this.label,
    required this.planCodes,
    required this.endsOn,
    required this.deeplink,
    this.posterUrl,
  });

  factory CurrentPromo.fromJson(Map<String, dynamic> json) {
    final discount = json['discount'] as Map<String, dynamic>;
    return CurrentPromo(
      code: json['code'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      discountKind: discount['kind'] as String,
      discountValue: (discount['value'] as num).toInt(),
      label: discount['label'] as String,
      planCodes: [for (final c in json['plan_codes'] as List) c as String],
      endsOn: DateTime.parse(json['ends_on'] as String),
      deeplink: json['deeplink'] as String,
      posterUrl: json['poster_url'] as String?,
    );
  }

  final String code;
  final String title;
  final String message;

  /// `percent`, `amount` (cents) ou `free_days`.
  final String discountKind;
  final int discountValue;

  /// Remise lisible (« -20 % »), formatée par l'API.
  final String label;

  /// Forfaits concernés ; vide = tous.
  final List<String> planCodes;
  final DateTime endsOn;
  final String deeplink;
  final String? posterUrl;

  bool appliesTo(String planCode) =>
      planCodes.isEmpty || planCodes.contains(planCode);
}
