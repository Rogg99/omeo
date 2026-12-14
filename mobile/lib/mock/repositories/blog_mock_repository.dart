import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/features/blog/application/blog_controller.dart';
import 'package:omeo/features/blog/data/blog_repository.dart';
import 'package:omeo/mock/fixtures/blog_fixtures.dart';
import 'package:omeo/mock/mock_backend.dart';
import 'package:omeo_api/omeo_api.dart';

/// Écritures de la session : likes et commentaires, avec les règles de
/// l'API (réponse à un niveau, 15 minutes pour modifier, racine supprimée
/// conservée si elle a des réponses).
final class _BlogState {
  _BlogState() {
    final first = blogArticleFixtures.first.id;
    articleLikes[first] = 12;
    final root = _seed(first, 'Mireille N.', 'MN', 'Très clair, merci !', 300);
    _seed(first, 'Ousmane S.', 'OS', 'Pareil, je dors mieux.', 240, root.id);
    _seed(first, 'Aya K.', 'AK', 'Les escaliers comptent aussi ?', 60);
  }

  final articleLikes = <String, int>{};
  final likedArticles = <String>{};
  final comments = <BlogComment>[];
  final articleOf = <String, String>{};
  var _next = 0;

  String nextId() =>
      '0193c000-0000-7000-8000-${(++_next).toString().padLeft(12, '0')}';

  BlogComment _seed(
    String articleId,
    String name,
    String initials,
    String body,
    int minutesAgo, [
    String? parentId,
  ]) {
    final c = BlogComment(
      id: nextId(),
      parentId: parentId,
      author: BlogCommentAuthor(name: name, initials: initials),
      body: body,
      status: BlogCommentStatusEnum.visible,
      isMine: false,
      liked: false,
      likesCount: minutesAgo ~/ 60,
      repliesCount: 0,
      replyToName: null,
      edited: false,
      canEdit: false,
      createdAt: DateTime.now().toUtc().subtract(
        Duration(minutes: minutesAgo),
      ),
    );
    comments.add(c);
    articleOf[c.id] = articleId;
    return c;
  }
}

final class BlogMockRepository implements BlogRepository {
  BlogMockRepository(this._backend);

  final MockBackend _backend;

  static const _notFound = ProblemFailure(status: 404, code: 'not_found');
  static const _editWindow = Duration(minutes: 15);

  _BlogState get _state =>
      (_backend.state['blog'] ??= _BlogState()) as _BlogState;

  String get _lang => _backend.language;

  BlogArticleFixture _fixture(String slug) => blogArticleFixtures.firstWhere(
    (a) => a.slug.fr == slug || a.slug.en == slug,
    orElse: () => throw _notFound,
  );

  List<BlogComment> _repliesOf(String id) => [
    for (final c in _state.comments)
      if (c.parentId == id && c.status == BlogCommentStatusEnum.visible) c,
  ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  int _visibleCount(String articleId) => _state.comments
      .where(
        (c) =>
            _state.articleOf[c.id] == articleId &&
            c.status == BlogCommentStatusEnum.visible,
      )
      .length;

  BlogArticleSummary _summary(BlogArticleFixture a) => blogSummaryFixture(
    a,
    _lang,
    likes: _state.articleLikes[a.id] ?? 0,
    comments: _visibleCount(a.id),
  );

  /// Vue d'un commentaire pour l'utilisateur de la démo.
  BlogComment _view(BlogComment c, {bool withReplies = false}) {
    final replies = c.parentId == null
        ? _repliesOf(c.id)
        : const <BlogComment>[];
    return copyComment(
      c,
      repliesCount: replies.length,
      canEdit:
          c.isMine &&
          DateTime.now().toUtc().difference(c.createdAt) < _editWindow,
      replies: withReplies ? [for (final r in replies.take(2)) _view(r)] : null,
    );
  }

  BlogComment _find(String id) => _state.comments.firstWhere(
    (c) => c.id == id && c.status == BlogCommentStatusEnum.visible,
    orElse: () => throw _notFound,
  );

  void _replace(BlogComment updated) {
    final i = _state.comments.indexWhere((c) => c.id == updated.id);
    _state.comments[i] = updated;
  }

  @override
  Future<List<BlogArticleSummary>> homeArticles() =>
      _backend.call(() => [for (final a in blogArticleFixtures) _summary(a)]);

  @override
  Future<List<BlogPillar>> pillars() =>
      _backend.call(() => blogPillarsFixture(_lang));

  @override
  Future<BlogArticlesPage> articles({String? pillar, String? cursor}) =>
      _backend.call(
        () => (
          results: [
            for (final a in blogArticleFixtures)
              if (pillar == null || a.pillar == pillar) _summary(a),
          ],
          nextCursor: null,
        ),
      );

  @override
  Future<BlogArticle> article(String slug) => _backend.call(() {
    final a = _fixture(slug);
    final s = _summary(a);
    final lang = s.locale;
    return BlogArticle(
      id: s.id,
      slug: s.slug,
      locale: lang,
      pillar: s.pillar,
      title: s.title,
      excerpt: s.excerpt,
      cover: null,
      coverAlt: '',
      readingMinutes: s.readingMinutes,
      publishedAt: s.publishedAt,
      updatedAt: s.updatedAt,
      likesCount: s.likesCount,
      commentsCount: s.commentsCount,
      locales: const ['fr', 'en'],
      slugs: {'fr': a.slug.fr, 'en': a.slug.en},
      body: lang == 'fr' ? a.body.fr : a.body.en,
      keyPoints: lang == 'fr'
          ? const ['Bouger un peu vaut mieux que rien', 'La régularité compte']
          : const ['Some movement beats none', 'Consistency matters'],
      faq: [
        BlogArticleAllOfFaq(
          question: lang == 'fr'
              ? 'Faut-il viser 10 000 pas ?'
              : 'Aim for 10,000?',
          answer: lang == 'fr'
              ? 'Non : 7 000 à 8 000 pas suffisent déjà.'
              : 'No: 7,000 to 8,000 steps already help.',
        ),
      ],
      quotes: [
        BlogArticleAllOfQuotes(
          text: lang == 'fr'
              ? 'Chaque mouvement compte.'
              : 'Every move counts.',
          author: 'Organisation mondiale de la Santé',
          sourceUrl: 'https://www.who.int/',
        ),
      ],
      sources: [
        BlogArticleAllOfSources(
          title: 'Physical activity',
          publisher: 'WHO',
          url: 'https://www.who.int/',
          doi: null,
          year: 2024,
        ),
      ],
      seo: BlogArticleAllOfSeo(
        title: s.title,
        description: s.excerpt,
        keyword: '',
      ),
      authorName: 'Omeo',
      reviewedByName: null,
      related: [
        for (final r in blogArticleFixtures)
          if (r.id != a.id) _summary(r),
      ],
      liked: _state.likedArticles.contains(a.id),
    );
  });

  @override
  Future<BlogLikeState> likeArticle(String slug, {required bool liked}) =>
      _backend.call(() {
        final id = _fixture(slug).id;
        final had = _state.likedArticles.contains(id);
        if (liked && !had) {
          _state.likedArticles.add(id);
          _state.articleLikes[id] = (_state.articleLikes[id] ?? 0) + 1;
        } else if (!liked && had) {
          _state.likedArticles.remove(id);
          _state.articleLikes[id] = (_state.articleLikes[id] ?? 1) - 1;
        }
        return BlogLikeState(
          liked: liked,
          likesCount: _state.articleLikes[id] ?? 0,
        );
      });

  @override
  Future<BlogCommentsPage> comments(String slug, {String? cursor}) =>
      _backend.call(() {
        final id = _fixture(slug).id;
        final roots = [
          for (final c in _state.comments)
            if (_state.articleOf[c.id] == id &&
                c.parentId == null &&
                (c.status == BlogCommentStatusEnum.visible ||
                    (c.status == BlogCommentStatusEnum.deleted &&
                        _repliesOf(c.id).isNotEmpty)))
              _view(c, withReplies: true),
        ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return (
          results: roots,
          nextCursor: null,
          commentsCount: _visibleCount(id),
        );
      });

  @override
  Future<List<BlogComment>> replies(String commentId) => _backend.call(
    () => [for (final r in _repliesOf(commentId)) _view(r)],
  );

  @override
  Future<BlogComment> createComment(
    String slug,
    String body, {
    String? parentId,
  }) => _backend.call(() {
    final articleId = _fixture(slug).id;
    var parent = parentId == null ? null : _find(parentId);
    String? replyTo;
    if (parent?.parentId case final rootId?) {
      replyTo = parent!.author?.name;
      parent = _find(rootId);
    }
    final c = BlogComment(
      id: _state.nextId(),
      parentId: parent?.id,
      author: BlogCommentAuthor(name: 'Franck E.', initials: 'FE'),
      body: body.trim(),
      status: BlogCommentStatusEnum.visible,
      isMine: true,
      liked: false,
      likesCount: 0,
      repliesCount: 0,
      replyToName: replyTo,
      edited: false,
      canEdit: true,
      createdAt: DateTime.now().toUtc(),
    );
    _state.comments.add(c);
    _state.articleOf[c.id] = articleId;
    return _view(c, withReplies: c.parentId == null);
  });

  BlogComment _mine(String id) {
    final c = _find(id);
    if (!c.isMine) {
      throw const ProblemFailure(status: 403, code: 'not_comment_author');
    }
    return c;
  }

  @override
  Future<BlogComment> editComment(String id, String body) => _backend.call(() {
    final c = _mine(id);
    if (DateTime.now().toUtc().difference(c.createdAt) >= _editWindow) {
      throw const ProblemFailure(status: 409, code: 'edit_window_closed');
    }
    final edited = copyComment(c, body: body.trim(), edited: true);
    _replace(edited);
    return _view(edited);
  });

  @override
  Future<void> deleteComment(String id) => _backend.call(() {
    final c = _mine(id);
    if (c.parentId == null && _repliesOf(c.id).isNotEmpty) {
      _replace(
        copyComment(
          c,
          status: BlogCommentStatusEnum.deleted,
          body: '',
          isMine: false,
          clearAuthor: true,
        ),
      );
    } else {
      _state.comments.removeWhere((x) => x.id == id);
    }
  });

  @override
  Future<BlogLikeState> likeComment(String id, {required bool liked}) =>
      _backend.call(() {
        final c = _find(id);
        final count = c.liked == liked
            ? c.likesCount
            : c.likesCount + (liked ? 1 : -1);
        _replace(copyComment(c, liked: liked, likesCount: count));
        return BlogLikeState(liked: liked, likesCount: count);
      });

  @override
  Future<void> reportComment(
    String id,
    ReportBlogCommentRequestReasonEnum reason,
  ) => _backend.call(() {
    if (_find(id).isMine) {
      throw const ProblemFailure(
        status: 409,
        code: 'cannot_report_own_comment',
      );
    }
  });
}
