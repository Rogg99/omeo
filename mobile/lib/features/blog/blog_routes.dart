import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:omeo/app/navigation/feature_routes.dart';
import 'package:omeo/features/blog/blog_paths.dart';
import 'package:omeo/features/blog/presentation/blog_article_screen.dart';
import 'package:omeo/features/blog/presentation/blog_list_screen.dart';

/// Routes du blog : liste, article, et adresses du site reçues par les liens
/// d'application (`https://my-omeo.app/fr/blog/...`), ramenées aux écrans.
FeatureRoutes blogRoutes(Ref ref) => FeatureRoutes(
  routes: [
    GoRoute(
      path: BlogPaths.list,
      builder: (context, state) => BlogListScreen(
        initialPillar: state.uri.queryParameters['pillar'],
        onBack: context.pop,
        onArticle: (a) => unawaited(context.push(BlogPaths.articleOf(a.slug))),
      ),
    ),
    GoRoute(
      path: BlogPaths.article,
      builder: (context, state) => BlogArticleScreen(
        slug: state.pathParameters['slug']!,
        focusComments: state.uri.queryParameters.containsKey('comment'),
        onBack: context.pop,
        onArticle: (a) => unawaited(context.push(BlogPaths.articleOf(a.slug))),
      ),
    ),
    GoRoute(
      path: BlogPaths.webArticle,
      redirect: (context, state) =>
          BlogPaths.articleOf(state.pathParameters['slug']!),
    ),
    GoRoute(
      path: BlogPaths.webPillar,
      redirect: (context, state) =>
          '${BlogPaths.list}?pillar=${state.pathParameters['pillar']}',
    ),
    GoRoute(
      path: BlogPaths.webList,
      redirect: (context, state) => BlogPaths.list,
    ),
  ],
);
