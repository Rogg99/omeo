/// Chemins du module des contenus (liens profonds compris).
abstract final class ContentPaths {
  /// Recettes (REC-01) et fiche recette (REC-02).
  static const recipes = '/recipes';
  static const recipe = '/recipes/:id';

  /// Plantes et nutrition (PLT-01) et fiche plante (PLT-02).
  static const plants = '/plants';
  static const plant = '/plants/:id';

  /// Prévention personnalisée (PRV-01, PRV-02).
  static const prevention = '/prevention';

  static String recipeOf(String id) => '/recipes/$id';

  static String plantOf(String id) => '/plants/$id';
}
