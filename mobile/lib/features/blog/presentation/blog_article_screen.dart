import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/core/config/app_config.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/formatters.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/platform/external_links.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/blog/application/blog_controller.dart';
import 'package:omeo/features/blog/data/blog_repository.dart';
import 'package:omeo/features/blog/presentation/blog_comments.dart';
import 'package:omeo/features/blog/presentation/blog_markdown.dart';
import 'package:omeo/features/blog/presentation/blog_widgets.dart';
import 'package:omeo_api/omeo_api.dart' hide AppConfig, Locale;
import 'package:share_plus/share_plus.dart';

/// Adresse publique d'un article sur le site (partage).
Uri articleWebUri(BlogArticle a, String locale) => Uri.parse(
  '${AppConfig.websiteUrl}/$locale/blog/${a.pillar.slug}/${a.slug}',
);

/// Article : en-tête, points clés, citations, corps, FAQ, sources, like,
/// commentaires et articles liés. `focusComments` fait défiler jusqu'aux
/// commentaires (ouverture depuis une notification de réponse).
class BlogArticleScreen extends ConsumerStatefulWidget {
  const BlogArticleScreen({
    required this.slug,
    required this.onBack,
    required this.onArticle,
    super.key,
    this.focusComments = false,
  });

  final String slug;
  final VoidCallback onBack;
  final ValueChanged<BlogArticleSummary> onArticle;
  final bool focusComments;

  @override
  ConsumerState<BlogArticleScreen> createState() => _BlogArticleScreenState();
}

class _BlogArticleScreenState extends ConsumerState<BlogArticleScreen> {
  final GlobalKey _commentsKey = GlobalKey();
  bool _scrolled = false;

  /// Like de l'article, posé localement (optimiste) au-dessus de l'API.
  BlogLikeState? _like;

  void _scrollToComments() {
    if (_scrolled || !widget.focusComments) return;
    _scrolled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _commentsKey.currentContext;
      if (target != null && target.mounted) {
        unawaited(
          Scrollable.ensureVisible(
            target,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
          ),
        );
      }
    });
  }

  Future<void> _toggleLike(BlogArticle article) async {
    final current =
        _like ??
        BlogLikeState(
          liked: article.liked,
          likesCount: article.likesCount,
        );
    final liked = !current.liked;
    setState(
      () => _like = BlogLikeState(
        liked: liked,
        likesCount: (current.likesCount + (liked ? 1 : -1)).clamp(0, 1 << 31),
      ),
    );
    unawaited(HapticFeedback.selectionClick());
    try {
      final result = await ref
          .read(blogRepositoryProvider)
          .likeArticle(article.slug, liked: liked);
      if (mounted) setState(() => _like = result);
    } on ApiFailure catch (e) {
      if (!mounted) return;
      setState(() => _like = current);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(commentErrorMessage(AppLocalizations.of(context), e)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final article = ref.watch(blogArticleProvider(widget.slug));
    final locale = Localizations.localeOf(context).languageCode;
    final loaded = article.value;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: l.appBlogTitle,
              backLabel: l.commonActionBack,
              onBack: widget.onBack,
              trailing: loaded == null
                  ? null
                  : OmeoIconButton(
                      icon: OmeoIcons.share,
                      semanticLabel: l.appBlogShare,
                      onPressed: () => unawaited(
                        SharePlus.instance.share(
                          ShareParams(
                            text:
                                '${loaded.title}\n'
                                '${articleWebUri(loaded, locale)}',
                          ),
                        ),
                      ),
                    ),
            ),
            Expanded(
              child: switch (article) {
                AsyncValue(value: final a?) => _content(context, a, locale),
                AsyncValue(:final error?) => EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appBlogArticleError,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () =>
                      ref.invalidate(blogArticleProvider(widget.slug)),
                ),
                _ => ListView(
                  padding: const EdgeInsets.all(20),
                  children: const [
                    Skeleton(height: 200, radius: OmeoTokens.rLg),
                    SizedBox(height: 20),
                    Skeleton(height: 28),
                    SizedBox(height: 12),
                    Skeleton(height: 120),
                  ],
                ),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, BlogArticle a, String locale) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final like =
        _like ?? BlogLikeState(liked: a.liked, likesCount: a.likesCount);
    _scrollToComments();

    // Le texte d'un article non traduit garde sa langue (lecteurs d'écran).
    Widget inArticleLanguage(Widget child) => a.locale == locale
        ? child
        : Localizations.override(
            context: context,
            locale: Locale(a.locale),
            child: child,
          );

    return ListView(
      padding: const EdgeInsets.only(bottom: 48),
      children: [
        BlogCoverImage(cover: a.cover, pillar: a.pillar, height: 220),
        if (a.coverCredit case final credit?) _PhotoCredit(credit: credit),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: PillarTag(a.pillar),
              ),
              const SizedBox(height: 12),
              inArticleLanguage(
                Semantics(
                  header: true,
                  child: Text(
                    a.title,
                    style: text.headlineMedium?.copyWith(fontSize: 26),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              inArticleLanguage(
                Text(
                  a.excerpt,
                  style: text.bodyLarge?.copyWith(color: t.text2),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                [
                  l.appBlogBy(a.authorName),
                  context.longDate(a.publishedAt.toLocal()),
                  l.appBlogReadingTime(a.readingMinutes),
                ].join(' · '),
                style: text.bodySmall?.copyWith(color: t.text3),
              ),
              if (a.reviewedByName case final reviewer?)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    l.appBlogReviewedBy(reviewer),
                    style: text.bodySmall?.copyWith(color: t.text3),
                  ),
                ),
              if (a.locale != locale)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: OmeoBanner(
                    icon: OmeoIcons.languages,
                    tone: OmeoTone.info,
                    child: Text(l.appBlogFallbackLanguage),
                  ),
                ),
              if (a.keyPoints.isNotEmpty) ...[
                const SizedBox(height: 20),
                OmeoCard(
                  variant: OmeoCardVariant.soft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.appBlogKeyPoints, style: text.titleMedium),
                      const SizedBox(height: 10),
                      for (final point in a.keyPoints)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              OmeoIcon(
                                OmeoIcons.check,
                                size: 18,
                                color: t.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: inArticleLanguage(
                                  Text(point, style: text.bodyMedium),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              for (final q in a.quotes) ...[
                const SizedBox(height: 20),
                _QuoteBlock(quote: q),
              ],
              const SizedBox(height: 20),
              inArticleLanguage(BlogMarkdown(a.body)),
              if (a.faq.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  l.appBlogFaq,
                  style: text.titleLarge?.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 8),
                for (final item in a.faq)
                  Theme(
                    data: Theme.of(
                      context,
                    ).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      childrenPadding: const EdgeInsets.only(bottom: 12),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      title: Text(item.question, style: text.titleSmall),
                      children: [
                        Text(
                          item.answer,
                          style: text.bodyMedium?.copyWith(color: t.text2),
                        ),
                      ],
                    ),
                  ),
              ],
              if (a.sources.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(l.appBlogSources, style: text.titleMedium),
                const SizedBox(height: 8),
                for (final (i, s) in a.sources.indexed)
                  _SourceLink(index: i + 1, source: s),
              ],
              const SizedBox(height: 20),
              OmeoBanner(
                icon: OmeoIcons.info,
                tone: OmeoTone.warning,
                child: Text(l.appBlogDisclaimer),
              ),
              const SizedBox(height: 20),
              Center(
                child: Semantics(
                  button: true,
                  toggled: like.liked,
                  label:
                      '${l.appBlogLikeArticle}, '
                      '${l.appBlogLikes(like.likesCount)}',
                  excludeSemantics: true,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: like.liked ? t.danger : t.text,
                      side: BorderSide(
                        color: like.liked ? t.danger : t.lineStrong,
                      ),
                      shape: const StadiumBorder(),
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    onPressed: () => _toggleLike(a),
                    icon: OmeoIcon(
                      OmeoIcons.heart,
                      size: 20,
                      color: like.liked ? t.danger : t.text2,
                    ),
                    label: Text(
                      '${l.appBlogLikeArticle} · '
                      '${context.number(like.likesCount)}',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              KeyedSubtree(
                key: _commentsKey,
                child: BlogCommentsSection(slug: a.slug),
              ),
            ],
          ),
        ),
        if (a.related.isNotEmpty) ...[
          const SizedBox(height: 24),
          SectionTitle(l.appBlogRelated),
          SizedBox(
            height: 268,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: a.related.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) => SizedBox(
                width: 248,
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: BlogArticleCard(
                    article: a.related[i],
                    compact: true,
                    onTap: () => widget.onArticle(a.related[i]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _QuoteBlock extends StatelessWidget {
  const _QuoteBlock({required this.quote});

  final BlogArticleAllOfQuotes quote;

  @override
  Widget build(BuildContext context) {
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final uri = safeLink(quote.sourceUrl);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 0, 4),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: t.primary, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            quote.text,
            style: text.titleMedium?.copyWith(
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: uri == null ? null : () => unawaited(openExternal(uri)),
            child: Text(
              '- ${quote.author}',
              style: text.bodySmall?.copyWith(
                color: t.primaryText,
                decoration: uri == null ? null : TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Crédit du photographe (Unsplash), exigé par la licence :
/// nom et lien vers son profil.
class _PhotoCredit extends StatelessWidget {
  const _PhotoCredit({required this.credit});

  final BlogArticleAllOfCoverCredit credit;

  @override
  Widget build(BuildContext context) {
    final uri = safeLink(credit.url);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 20, 0),
      child: InkWell(
        onTap: uri == null ? null : () => unawaited(openExternal(uri)),
        child: Text(
          AppLocalizations.of(context).appBlogPhotoCredit(credit.name),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: context.omeo.text2,
            decoration: uri == null ? null : TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}

class _SourceLink extends StatelessWidget {
  const _SourceLink({required this.index, required this.source});

  final int index;
  final BlogArticleAllOfSources source;

  @override
  Widget build(BuildContext context) {
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final uri = safeLink(source.url);
    final detail = [
      source.publisher,
      if (source.year case final year?) '$year',
    ].join(', ');
    return InkWell(
      onTap: uri == null ? null : () => unawaited(openExternal(uri)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '$index. '),
              TextSpan(
                text: source.title,
                style: TextStyle(
                  color: t.primaryText,
                  decoration: TextDecoration.underline,
                ),
              ),
              TextSpan(
                text: ' - $detail',
                style: TextStyle(color: t.text3),
              ),
            ],
          ),
          style: text.bodySmall,
        ),
      ),
    );
  }
}
