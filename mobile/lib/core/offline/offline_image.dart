import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Images gardées sur le disque pour la lecture hors ligne : 30 jours, 400
/// fichiers au plus.
final offlineImageCache = CacheManager(
  Config(
    'omeo_images',
    stalePeriod: const Duration(days: 30),
    maxNrOfCacheObjects: 400,
  ),
);

/// Paramètres de signature d'une URL temporaire (S3/MinIO, CDN).
bool _isSignature(String name) {
  final n = name.toLowerCase();
  return n.startsWith('x-amz-') ||
      const {
        'expires',
        'signature',
        'sig',
        'exp',
        'token',
        'policy',
      }.contains(n);
}

/// Clé d'une image : son adresse sans les paramètres de signature. Les
/// médias de l'API sont servis par URL signée et temporaire (la signature
/// change à chaque réponse) : la même photo garde ainsi la même clé, alors
/// que deux tailles d'une image (`?w=400`, `?w=1200`) restent distinctes.
String offlineImageKey(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.hasQuery) return url;
  final kept = {
    for (final e in uri.queryParametersAll.entries)
      if (!_isSignature(e.key)) e.key: e.value,
  };
  final base = '${uri.scheme}://${uri.authority}${uri.path}';
  if (kept.isEmpty) return base;
  return Uri.parse(base).replace(queryParameters: kept).toString();
}

/// Efface les images gardées (changement de compte : photos de repas
/// personnelles).
Future<void> clearOfflineImages() => offlineImageCache.emptyCache();

/// Image distante gardée sur l'appareil : affichée hors ligne si elle a déjà
/// été vue, sinon [placeholder].
class OfflineImage extends StatelessWidget {
  const OfflineImage(
    this.url, {
    required this.placeholder,
    super.key,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.excludeFromSemantics = true,
    this.semanticLabel,
    this.memCacheWidth,
  });

  final String url;
  final Widget placeholder;
  final BoxFit fit;
  final double? width;
  final double? height;
  final bool excludeFromSemantics;
  final String? semanticLabel;

  /// Largeur de décodage en pixels (vignettes : moins de mémoire).
  final int? memCacheWidth;

  @override
  Widget build(BuildContext context) {
    final image = CachedNetworkImage(
      imageUrl: url,
      cacheKey: offlineImageKey(url),
      cacheManager: offlineImageCache,
      fit: fit,
      width: width,
      height: height,
      memCacheWidth: memCacheWidth,
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (_, _) => placeholder,
      errorWidget: (_, _, _) => placeholder,
    );
    if (excludeFromSemantics) return ExcludeSemantics(child: image);
    return Semantics(image: true, label: semanticLabel, child: image);
  }
}
