import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/features/blog/application/blog_controller.dart';
import 'package:omeo/features/content/presentation/remote_image.dart';
import 'package:omeo_api/omeo_api.dart' as api show Image;
import 'package:omeo_api/omeo_api.dart' hide Image;
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/theme/tokens.g.dart';
import 'package:omeo_ui/widgets/widgets.dart';

/// Couleur d'une rubrique (`#RRGGBB` renvoyé par l'API), avec repli.
Color pillarColor(BuildContext context, String hex) {
  final value = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  return value == null || hex.length != 7
      ? context.omeo.primary
      : Color(0xFF000000 | value);
}

/// Pastille de rubrique.
class PillarTag extends StatelessWidget {
  const PillarTag(this.pillar, {super.key});

  final BlogPillarRef pillar;

  @override
  Widget build(BuildContext context) {
    final color = pillarColor(context, pillar.color);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(OmeoTokens.rPill),
      ),
      child: Text(
        pillar.name,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: context.omeo.text,
          fontWeight: OmeoTokens.weightSemibold,
        ),
      ),
    );
  }
}

/// Couverture d'un article : image de l'API, sinon aplat de la rubrique.
class BlogCoverImage extends StatelessWidget {
  const BlogCoverImage({
    required this.cover,
    required this.pillar,
    super.key,
    this.height,
  });

  final api.Image? cover;
  final BlogPillarRef pillar;
  final double? height;

  @override
  Widget build(BuildContext context) {
    if (cover != null) return RemoteImage(cover, height: height);
    final color = pillarColor(context, pillar.color);
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [color.withValues(alpha: 0.85), color.withValues(alpha: 0.5)],
        ),
      ),
      alignment: Alignment.center,
      child: const OmeoIcon(
        OmeoIcons.book,
        size: 32,
        color: OmeoTokens.cream50,
      ),
    );
  }
}

/// Carte d'un article : couverture, rubrique, titre, temps de lecture.
class BlogArticleCard extends StatelessWidget {
  const BlogArticleCard({
    required this.article,
    required this.onTap,
    super.key,
    this.compact = false,
  });

  final BlogArticleSummary article;
  final VoidCallback onTap;

  /// Carte étroite du carrousel (titre sur 3 lignes, sans extrait).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    return OmeoCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      semanticLabel:
          '${article.title}, ${l.appBlogReadingTime(article.readingMinutes)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(OmeoTokens.rLg),
            ),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: BlogCoverImage(
                cover: article.cover,
                pillar: article.pillar,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PillarTag(article.pillar),
                const SizedBox(height: 8),
                Text(
                  article.title,
                  maxLines: compact ? 3 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium?.copyWith(fontSize: 15, height: 1.3),
                ),
                if (!compact) ...[
                  const SizedBox(height: 6),
                  Text(
                    article.excerpt,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: t.text2),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  l.appBlogReadingTime(article.readingMinutes),
                  style: text.labelSmall?.copyWith(color: t.text3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Carrousel « À lire » en bas de l'accueil. Masqué s'il n'y a rien à
/// montrer ou si le blog ne répond pas : l'accueil ne dépend pas du blog.
class BlogCarousel extends ConsumerWidget {
  const BlogCarousel({
    required this.onArticle,
    required this.onSeeAll,
    super.key,
  });

  final ValueChanged<BlogArticleSummary> onArticle;
  final VoidCallback onSeeAll;

  static const _cardWidth = 248.0;
  static const _height = 268.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final articles = ref.watch(homeBlogProvider);
    final list = articles.value;
    if (articles.hasError || (list != null && list.isEmpty)) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        SectionTitle(
          l.appBlogSectionTitle,
          actionLabel: l.appBlogSeeAll,
          onAction: onSeeAll,
        ),
        if (list == null)
          SizedBox(
            height: _height,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: 2,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, _) => const SizedBox(
                width: _cardWidth,
                child: Skeleton(height: _height, radius: OmeoTokens.rLg),
              ),
            ),
          )
        else
          // Hauteur prise sur la carte la plus haute (titre sur 3 lignes,
          // texte agrandi) au lieu d'une hauteur fixe qui débordait. Peu
          // d'articles à l'accueil : une rangée suffit.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, article) in list.indexed) ...[
                    if (i > 0) const SizedBox(width: 12),
                    SizedBox(
                      width: _cardWidth,
                      child: BlogArticleCard(
                        article: article,
                        compact: true,
                        onTap: () => onArticle(article),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
