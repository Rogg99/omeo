/// Chemins du module support (liens profonds compris).
abstract final class SupportPaths {
  static const upgrade = '/upgrade';
  static const suspended = '/suspended';

  /// Aide et contact (SUP-01).
  static const help = '/help';

  /// Formulaire de contact (SUP-02) ; `?category=technical` présélectionne
  /// la catégorie.
  static const contact = '/help/contact';
  static const sent = '/help/sent';

  /// Fil d'une demande (SUP-04).
  static const ticket = '/help/tickets/:id';
  static String ticketOf(String id) => '/help/tickets/$id';
}
