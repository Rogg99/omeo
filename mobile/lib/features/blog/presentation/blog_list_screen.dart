import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/blog/application/blog_controller.dart';
import 'package:omeo/features/blog/presentation/blog_widgets.dart';
import 'package:omeo_api/omeo_api.dart' show BlogArticleSummary;

/// Liste des articles, filtrée par rubrique, chargée au fil du défilement.
class BlogListScreen extends ConsumerStatefulWidget {
  const BlogListScreen({
    required this.onBack,
    required this.onArticle,
    super.key,
    this.initialPillar,
  });

  final VoidCallback onBack;
  final ValueChanged<BlogArticleSummary> onArticle;
  final String? initialPillar;

  @override
  ConsumerState<BlogListScreen> createState() => _BlogListScreenState();
}

class _BlogListScreenState extends ConsumerState<BlogListScreen> {
  late String? _pillar = widget.initialPillar;

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.extentAfter < 600) {
      unawaited(ref.read(blogArticlesProvider(_pillar).notifier).loadMore());
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pillars = ref.watch(blogPillarsProvider).value ?? const [];
    final articles = ref.watch(blogArticlesProvider(_pillar));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            OmeoTopBar(
              title: l.appBlogTitle,
              backLabel: l.commonActionBack,
              onBack: widget.onBack,
            ),
            if (pillars.isNotEmpty)
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  children: [
                    OmeoChip(
                      label: l.appBlogAll,
                      selected: _pillar == null,
                      onTap: () => setState(() => _pillar = null),
                    ),
                    for (final p in pillars) ...[
                      const SizedBox(width: 8),
                      OmeoChip(
                        label: p.name,
                        selected: _pillar == p.slug,
                        onTap: () => setState(() => _pillar = p.slug),
                      ),
                    ],
                  ],
                ),
              ),
            Expanded(
              child: switch (articles) {
                AsyncValue(value: final page?) when page.results.isEmpty =>
                  EmptyState(icon: OmeoIcons.book, title: l.appBlogEmpty),
                AsyncValue(value: final page?) => RefreshIndicator(
                  onRefresh: () =>
                      ref.refresh(blogArticlesProvider(_pillar).future),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 520,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            mainAxisExtent: 330,
                          ),
                      itemCount: page.results.length,
                      itemBuilder: (context, i) => BlogArticleCard(
                        article: page.results[i],
                        onTap: () => widget.onArticle(page.results[i]),
                      ),
                    ),
                  ),
                ),
                AsyncValue(:final error?) => EmptyState(
                  icon: OmeoIcons.alert,
                  title: l.appBlogLoadError,
                  message: failureMessage(l, error),
                  actionLabel: l.commonActionRetry,
                  onAction: () => ref.invalidate(blogArticlesProvider(_pillar)),
                ),
                _ => ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                  children: const [
                    Skeleton(height: 300, radius: OmeoTokens.rLg),
                    SizedBox(height: 14),
                    Skeleton(height: 300, radius: OmeoTokens.rLg),
                  ],
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
