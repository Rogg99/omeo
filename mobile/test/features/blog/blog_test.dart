import 'package:flutter_test/flutter_test.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/features/blog/presentation/blog_markdown.dart';
import 'package:omeo/mock/fixtures/blog_fixtures.dart';
import 'package:omeo/mock/mock_backend.dart';
import 'package:omeo/mock/repositories/blog_mock_repository.dart';
import 'package:omeo_api/omeo_api.dart';

void main() {
  group('Markdown des articles', () {
    test('découpe titres, listes, citations et tableaux', () {
      final blocks = parseMarkdown('''
## Titre

Un paragraphe
sur deux lignes.

- un
- deux

1. premier

> citation

| A | B |
|---|---|
| 1 | 2 |
''');
      expect(blocks, hasLength(6));
      expect(blocks[0], isA<MdHeading>().having((h) => h.level, 'level', 2));
      expect(
        blocks[1],
        isA<MdParagraph>().having(
          (p) => p.text,
          'text',
          'Un paragraphe sur deux lignes.',
        ),
      );
      expect(
        blocks[2],
        isA<MdList>().having((l) => l.items, 'items', ['un', 'deux']),
      );
      expect(
        blocks[3],
        isA<MdList>().having((l) => l.ordered, 'ordered', true),
      );
      expect(blocks[4], isA<MdQuote>());
      expect(
        blocks[5],
        isA<MdTable>().having((t) => t.rows.single, 'row', ['1', '2']),
      );
    });

    test('styles en ligne et liens', () {
      final spans = parseInline(
        "Du **gras**, de l'*italique* et [un lien](https://who.int).",
      );
      expect(spans.firstWhere((s) => s.bold).text, 'gras');
      expect(spans.firstWhere((s) => s.italic).text, 'italique');
      expect(spans.firstWhere((s) => s.link != null).link, 'https://who.int');
    });

    test("n'ouvre que les liens web", () {
      expect(safeLink('https://who.int'), isNotNull);
      expect(safeLink('javascript:alert(1)'), isNull);
      expect(safeLink('omeo://journal'), isNull);
    });
  });

  group('Blog simulé', () {
    late BlogMockRepository repo;
    final slug = blogArticleFixtures.first.slug.fr;

    setUp(() {
      repo = BlogMockRepository(MockBackend(latency: Duration.zero));
    });

    test('like idempotent', () async {
      final before = (await repo.article(slug)).likesCount;
      await repo.likeArticle(slug, liked: true);
      final twice = await repo.likeArticle(slug, liked: true);
      expect(twice.likesCount, before + 1);
      expect((await repo.likeArticle(slug, liked: false)).likesCount, before);
    });

    test('une réponse à une réponse se rattache à la racine', () async {
      final root = await repo.createComment(slug, 'Racine');
      final reply = await repo.createComment(slug, 'R1', parentId: root.id);
      final nested = await repo.createComment(slug, 'R2', parentId: reply.id);
      expect(nested.parentId, root.id);
      expect(nested.replyToName, reply.author?.name);
    });

    test('une racine avec réponses devient « supprimée »', () async {
      final root = await repo.createComment(slug, 'Racine');
      await repo.createComment(slug, 'Réponse', parentId: root.id);
      await repo.deleteComment(root.id);
      final page = await repo.comments(slug);
      final kept = page.results.firstWhere((c) => c.id == root.id);
      expect(kept.status, BlogCommentStatusEnum.deleted);
      expect(kept.author, isNull);
    });

    test('on ne signale pas son propre commentaire', () async {
      final mine = await repo.createComment(slug, 'Moi');
      expect(
        () => repo.reportComment(
          mine.id,
          ReportBlogCommentRequestReasonEnum.spam,
        ),
        throwsA(
          isA<ProblemFailure>().having(
            (f) => f.code,
            'code',
            'cannot_report_own_comment',
          ),
        ),
      );
    });
  });
}
