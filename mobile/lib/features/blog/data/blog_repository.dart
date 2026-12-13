import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/core/api/api_providers.dart';
import 'package:omeo_api/omeo_api.dart';

/// Page d'articles (curseur sur la date de parution).
typedef BlogArticlesPage = ({
  List<BlogArticleSummary> results,
  String? nextCursor,
});

/// Page de commentaires racines, du plus récent au plus ancien.
typedef BlogCommentsPage = ({
  List<BlogComment> results,
  String? nextCursor,
  int commentsCount,
});

/// Blog : lecture publique, likes et commentaires de l'utilisateur connecté.
abstract interface class BlogRepository {
  Future<List<BlogArticleSummary>> homeArticles();

  Future<List<BlogPillar>> pillars();

  Future<BlogArticlesPage> articles({String? pillar, String? cursor});

  Future<BlogArticle> article(String slug);

  Future<BlogLikeState> likeArticle(String slug, {required bool liked});

  Future<BlogCommentsPage> comments(String slug, {String? cursor});

  Future<List<BlogComment>> replies(String commentId);

  Future<BlogComment> createComment(
    String slug,
    String body, {
    String? parentId,
  });

  Future<BlogComment> editComment(String id, String body);

  Future<void> deleteComment(String id);

  Future<BlogLikeState> likeComment(String id, {required bool liked});

  Future<void> reportComment(
    String id,
    ReportBlogCommentRequestReasonEnum reason,
  );
}

/// Implémentation sur l'API réelle.
final class BlogApiRepository implements BlogRepository {
  const BlogApiRepository(this._api);

  final BlogApi _api;

  @override
  Future<List<BlogArticleSummary>> homeArticles() =>
      guardApi(_api.listHomeBlogArticles);

  @override
  Future<List<BlogPillar>> pillars() => guardApi(_api.listBlogPillars);

  @override
  Future<BlogArticlesPage> articles({String? pillar, String? cursor}) async {
    final page = await guardApi(
      () => _api.listBlogArticles(pillar: pillar, cursor: cursor),
    );
    return (results: page.results, nextCursor: page.nextCursor);
  }

  @override
  Future<BlogArticle> article(String slug) =>
      guardApi(() => _api.getBlogArticle(slug: slug));

  @override
  Future<BlogLikeState> likeArticle(String slug, {required bool liked}) =>
      guardApi(
        () => liked
            ? _api.likeBlogArticle(slug: slug)
            : _api.unlikeBlogArticle(slug: slug),
      );

  @override
  Future<BlogCommentsPage> comments(String slug, {String? cursor}) async {
    final page = await guardApi(
      () => _api.listBlogComments(slug: slug, cursor: cursor),
    );
    return (
      results: page.results,
      nextCursor: page.nextCursor,
      commentsCount: page.commentsCount,
    );
  }

  @override
  Future<List<BlogComment>> replies(String commentId) =>
      guardApi(() => _api.listBlogCommentReplies(id: commentId));

  @override
  Future<BlogComment> createComment(
    String slug,
    String body, {
    String? parentId,
  }) => guardApi(
    () => _api.createBlogComment(
      slug: slug,
      createBlogCommentRequest: CreateBlogCommentRequest(
        body: body,
        parentId: parentId,
      ),
    ),
  );

  @override
  Future<BlogComment> editComment(String id, String body) => guardApi(
    () => _api.updateBlogComment(
      id: id,
      updateBlogCommentRequest: UpdateBlogCommentRequest(body: body),
    ),
  );

  @override
  Future<void> deleteComment(String id) =>
      guardApi(() => _api.deleteBlogComment(id: id));

  @override
  Future<BlogLikeState> likeComment(String id, {required bool liked}) =>
      guardApi(
        () => liked
            ? _api.likeBlogComment(id: id)
            : _api.unlikeBlogComment(id: id),
      );

  @override
  Future<void> reportComment(
    String id,
    ReportBlogCommentRequestReasonEnum reason,
  ) => guardApi(
    () => _api.reportBlogComment(
      id: id,
      reportBlogCommentRequest: ReportBlogCommentRequest(reason: reason),
    ),
  );
}

final blogRepositoryProvider = Provider<BlogRepository>(
  (ref) => BlogApiRepository(ref.watch(omeoApiProvider).getBlogApi()),
);
