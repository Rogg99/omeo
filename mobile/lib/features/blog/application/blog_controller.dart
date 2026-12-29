import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_providers.dart';
import 'package:omeo/core/offline/read_cache.dart';
import 'package:omeo/features/blog/data/blog_repository.dart';
import 'package:omeo_api/omeo_api.dart';
import 'package:omeo_client/api_failure.dart';

/// Carrousel « À lire » de l'accueil : les 8 derniers articles.
final FutureProvider<List<BlogArticleSummary>> homeBlogProvider =
    FutureProvider.autoDispose(
      (ref) => cachedLoad(
        ref,
        () => ref.watch(blogRepositoryProvider).homeArticles(),
      ),
    );

/// Rubriques du blog (filtres de la liste).
final FutureProvider<List<BlogPillar>> blogPillarsProvider =
    FutureProvider.autoDispose(
      (ref) =>
          cachedLoad(ref, () => ref.watch(blogRepositoryProvider).pillars()),
    );

/// Article affiché (adresse dans l'une des langues rédigées).
// Le type d'une famille de providers n'est pas exporté par Riverpod 3.
// ignore: specify_nonobvious_property_types
final blogArticleProvider = FutureProvider.autoDispose
    .family<BlogArticle, String>(
      (ref, slug) => cachedLoad(
        ref,
        () => ref.watch(blogRepositoryProvider).article(slug),
      ),
    );

/// Liste des articles d'une rubrique (null : toutes), chargée page par page.
class BlogArticles extends AsyncNotifier<BlogArticlesPage> {
  BlogArticles(this.pillar);

  final String? pillar;
  bool _loadingMore = false;

  @override
  Future<BlogArticlesPage> build() =>
      ref.watch(blogRepositoryProvider).articles(pillar: pillar);

  Future<void> loadMore() async {
    final current = state.value;
    final cursor = current?.nextCursor;
    if (current == null || cursor == null || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await ref
          .read(blogRepositoryProvider)
          .articles(pillar: pillar, cursor: cursor);
      state = AsyncData((
        results: [...current.results, ...next.results],
        nextCursor: next.nextCursor,
      ));
    } on ApiFailure catch (e) {
      ref.read(globalErrorBusProvider).report(e);
    } finally {
      _loadingMore = false;
    }
  }
}

// Le type d'une famille de providers n'est pas exporté par Riverpod 3.
// ignore: specify_nonobvious_property_types
final blogArticlesProvider = AsyncNotifierProvider.autoDispose
    .family<BlogArticles, BlogArticlesPage, String?>(BlogArticles.new);

/// Copie d'un commentaire avec quelques champs changés (le modèle généré
/// est immuable et n'a pas de copyWith).
BlogComment copyComment(
  BlogComment c, {
  String? body,
  BlogCommentStatusEnum? status,
  bool? liked,
  int? likesCount,
  int? repliesCount,
  bool? edited,
  bool? canEdit,
  bool? isMine,
  List<BlogComment>? replies,
  bool clearAuthor = false,
}) => BlogComment(
  id: c.id,
  parentId: c.parentId,
  author: clearAuthor ? null : c.author,
  body: body ?? c.body,
  status: status ?? c.status,
  isMine: isMine ?? c.isMine,
  liked: liked ?? c.liked,
  likesCount: likesCount ?? c.likesCount,
  repliesCount: repliesCount ?? c.repliesCount,
  replyToName: c.replyToName,
  edited: edited ?? c.edited,
  canEdit: canEdit ?? c.canEdit,
  createdAt: c.createdAt,
  replies: replies ?? c.replies,
);

/// Commentaires d'un article : racines du plus récent au plus ancien, avec
/// leurs premières réponses. Les écritures mettent l'arbre à jour sur place ;
/// les erreurs remontent à l'écran (message adapté au code).
class BlogComments extends AsyncNotifier<BlogCommentsPage> {
  BlogComments(this.slug);

  final String slug;
  bool _loadingMore = false;

  BlogRepository get _repo => ref.read(blogRepositoryProvider);

  @override
  Future<BlogCommentsPage> build() =>
      ref.watch(blogRepositoryProvider).comments(slug);

  void _update(
    BlogCommentsPage Function(BlogCommentsPage page) change,
  ) {
    final page = state.value;
    if (page != null) state = AsyncData(change(page));
  }

  /// Applique [map] à chaque commentaire (racines et réponses) ; null retire.
  void _map(BlogComment? Function(BlogComment c) map, {int countDelta = 0}) =>
      _update((page) {
        List<BlogComment> walk(List<BlogComment> list) => [
          for (final c in list)
            if (map(c) case final mapped?)
              mapped.replies == null
                  ? mapped
                  : copyComment(mapped, replies: walk(mapped.replies!)),
        ];
        return (
          results: walk(page.results),
          nextCursor: page.nextCursor,
          commentsCount: (page.commentsCount + countDelta).clamp(0, 1 << 31),
        );
      });

  Future<void> loadMore() async {
    final current = state.value;
    final cursor = current?.nextCursor;
    if (current == null || cursor == null || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await _repo.comments(slug, cursor: cursor);
      state = AsyncData((
        results: [...current.results, ...next.results],
        nextCursor: next.nextCursor,
        commentsCount: next.commentsCount,
      ));
    } finally {
      _loadingMore = false;
    }
  }

  Future<void> create(String body, {BlogComment? parent}) async {
    final created = await _repo.createComment(
      slug,
      body,
      parentId: parent?.id,
    );
    final rootId = created.parentId;
    if (rootId == null) {
      _update(
        (page) => (
          results: [
            copyComment(created, replies: const []),
            ...page.results,
          ],
          nextCursor: page.nextCursor,
          commentsCount: page.commentsCount + 1,
        ),
      );
      return;
    }
    _map(
      (c) => c.id == rootId
          ? copyComment(
              c,
              repliesCount: c.repliesCount + 1,
              replies: [...?c.replies, created],
            )
          : c,
      countDelta: 1,
    );
  }

  Future<void> edit(BlogComment comment, String body) async {
    final edited = await _repo.editComment(comment.id, body);
    _map(
      (c) => c.id == comment.id ? copyComment(edited, replies: c.replies) : c,
    );
  }

  Future<void> delete(BlogComment comment) async {
    await _repo.deleteComment(comment.id);
    _map((c) {
      if (c.id == comment.id) {
        // Une racine qui garde des réponses devient « Commentaire supprimé ».
        return c.parentId == null && c.repliesCount > 0
            ? copyComment(
                c,
                status: BlogCommentStatusEnum.deleted,
                body: '',
                isMine: false,
                canEdit: false,
                clearAuthor: true,
              )
            : null;
      }
      if (c.id == comment.parentId) {
        return copyComment(c, repliesCount: c.repliesCount - 1);
      }
      return c;
    }, countDelta: -1);
  }

  /// Like optimiste : l'état revient en arrière si l'API refuse.
  Future<void> toggleLike(BlogComment comment) async {
    final liked = !comment.liked;
    void apply({required bool on, required int count}) => _map(
      (c) =>
          c.id == comment.id ? copyComment(c, liked: on, likesCount: count) : c,
    );
    apply(
      on: liked,
      count: (comment.likesCount + (liked ? 1 : -1)).clamp(0, 1 << 31),
    );
    try {
      final result = await _repo.likeComment(comment.id, liked: liked);
      apply(on: result.liked, count: result.likesCount);
    } on ApiFailure {
      apply(on: comment.liked, count: comment.likesCount);
      rethrow;
    }
  }

  Future<void> expandReplies(BlogComment root) async {
    final replies = await _repo.replies(root.id);
    _map((c) => c.id == root.id ? copyComment(c, replies: replies) : c);
  }

  Future<void> report(
    BlogComment comment,
    ReportBlogCommentRequestReasonEnum reason,
  ) => _repo.reportComment(comment.id, reason);
}

// Le type d'une famille de providers n'est pas exporté par Riverpod 3.
// ignore: specify_nonobvious_property_types
final blogCommentsProvider = AsyncNotifierProvider.autoDispose
    .family<BlogComments, BlogCommentsPage, String>(BlogComments.new);
