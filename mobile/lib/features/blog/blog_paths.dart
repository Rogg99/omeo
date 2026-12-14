/// Chemins du blog (liens profonds compris).
abstract final class BlogPaths {
  /// Liste des articles, filtrable par rubrique.
  static const list = '/blog';

  /// Article (adresse dans l'une des langues rédigées). `?comment=<id>`
  /// ouvre directement les commentaires (notification de réponse).
  static const article = '/blog/:slug';

  /// Adresse d'un article sur le site (`my-omeo.app/fr/blog/sport/...`),
  /// reçue par les liens d'application : redirigée vers [article].
  static const webArticle = '/:locale/blog/:pillar/:slug';

  /// Blog et rubrique sur le site : redirigés vers [list].
  static const webList = '/:locale/blog';
  static const webPillar = '/:locale/blog/:pillar';

  static String articleOf(String slug, {String? comment}) =>
      comment == null ? '/blog/$slug' : '/blog/$slug?comment=$comment';
}
