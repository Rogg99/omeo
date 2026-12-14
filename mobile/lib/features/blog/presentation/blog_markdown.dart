import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:omeo/core/platform/external_links.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';

/// Bloc d'un article : le corps est du Markdown simple (titres, paragraphes,
/// listes, citations, tableaux), écrit et relu par l'équipe.
sealed class MdBlock {
  const MdBlock();
}

final class MdHeading extends MdBlock {
  const MdHeading(this.level, this.text);
  final int level;
  final String text;
}

final class MdParagraph extends MdBlock {
  const MdParagraph(this.text);
  final String text;
}

final class MdList extends MdBlock {
  const MdList(this.items, {required this.ordered});
  final List<String> items;
  final bool ordered;
}

final class MdQuote extends MdBlock {
  const MdQuote(this.text);
  final String text;
}

final class MdTable extends MdBlock {
  const MdTable(this.header, this.rows);
  final List<String> header;
  final List<List<String>> rows;
}

final _heading = RegExp(r'^(#{1,6})\s+(.*)$');
final _bullet = RegExp(r'^\s*[-*+]\s+(.*)$');
final _ordered = RegExp(r'^\s*\d+[.)]\s+(.*)$');
final _tableSeparator = RegExp(r'^\|?\s*:?-{3,}:?\s*(\|\s*:?-{3,}:?\s*)*\|?$');

List<String> _cells(String line) {
  var row = line.trim();
  if (row.startsWith('|')) row = row.substring(1);
  if (row.endsWith('|')) row = row.substring(0, row.length - 1);
  return [for (final c in row.split('|')) c.trim()];
}

/// Découpe le Markdown en blocs. Le HTML brut n'est jamais interprété.
List<MdBlock> parseMarkdown(String source) {
  final lines = source.replaceAll('\r\n', '\n').split('\n');
  final blocks = <MdBlock>[];
  final paragraph = <String>[];

  void flush() {
    if (paragraph.isEmpty) return;
    blocks.add(MdParagraph(paragraph.join(' ')));
    paragraph.clear();
  }

  var i = 0;
  while (i < lines.length) {
    final line = lines[i];
    final trimmed = line.trim();
    if (trimmed.isEmpty) {
      flush();
      i++;
      continue;
    }
    if (_heading.firstMatch(trimmed) case final m?) {
      flush();
      blocks.add(MdHeading(m.group(1)!.length, m.group(2)!.trim()));
      i++;
      continue;
    }
    if (trimmed.startsWith('|') &&
        i + 1 < lines.length &&
        _tableSeparator.hasMatch(lines[i + 1].trim())) {
      flush();
      final header = _cells(trimmed);
      final rows = <List<String>>[];
      i += 2;
      while (i < lines.length && lines[i].trim().startsWith('|')) {
        rows.add(_cells(lines[i]));
        i++;
      }
      blocks.add(MdTable(header, rows));
      continue;
    }
    final bullet = _bullet.firstMatch(line);
    final ordered = _ordered.firstMatch(line);
    if (bullet != null || ordered != null) {
      flush();
      final isOrdered = ordered != null;
      final pattern = isOrdered ? _ordered : _bullet;
      final items = <String>[];
      while (i < lines.length) {
        final m = pattern.firstMatch(lines[i]);
        if (m != null) {
          items.add(m.group(1)!.trim());
        } else if (lines[i].trim().isNotEmpty &&
            lines[i].startsWith('  ') &&
            items.isNotEmpty) {
          items[items.length - 1] = '${items.last} ${lines[i].trim()}';
        } else {
          break;
        }
        i++;
      }
      blocks.add(MdList(items, ordered: isOrdered));
      continue;
    }
    if (trimmed.startsWith('>')) {
      flush();
      final quote = <String>[];
      while (i < lines.length && lines[i].trim().startsWith('>')) {
        quote.add(lines[i].trim().replaceFirst(RegExp(r'^>\s?'), ''));
        i++;
      }
      blocks.add(MdQuote(quote.join(' ')));
      continue;
    }
    paragraph.add(trimmed);
    i++;
  }
  flush();
  return blocks;
}

/// Morceau de texte en ligne : gras, italique, code, lien.
typedef MdSpan = ({
  String text,
  bool bold,
  bool italic,
  bool code,
  String? link,
});

final _inline = RegExp(
  r'\*\*(.+?)\*\*|__(.+?)__|\[([^\]]+)\]\(([^)\s]+)\)|`([^`]+)`|\*(.+?)\*|_(.+?)_',
);

/// Découpe le texte en ligne ; l'imbrication (lien en gras…) se réduit au
/// style le plus extérieur, suffisant pour les articles.
List<MdSpan> parseInline(String text) {
  final spans = <MdSpan>[];
  MdSpan plain(String t) =>
      (text: t, bold: false, italic: false, code: false, link: null);
  var last = 0;
  for (final m in _inline.allMatches(text)) {
    if (m.start > last) spans.add(plain(text.substring(last, m.start)));
    if (m.group(1) ?? m.group(2) case final bold?) {
      spans.add((
        text: bold,
        bold: true,
        italic: false,
        code: false,
        link: null,
      ));
    } else if (m.group(3) != null) {
      spans.add((
        text: m.group(3)!,
        bold: false,
        italic: false,
        code: false,
        link: m.group(4),
      ));
    } else if (m.group(5) case final code?) {
      spans.add((
        text: code,
        bold: false,
        italic: false,
        code: true,
        link: null,
      ));
    } else if (m.group(6) ?? m.group(7) case final italic?) {
      spans.add(
        (text: italic, bold: false, italic: true, code: false, link: null),
      );
    }
    last = m.end;
  }
  if (last < text.length) spans.add(plain(text.substring(last)));
  return spans;
}

/// Seuls les liens web s'ouvrent (navigateur externe).
Uri? safeLink(String? link) {
  final uri = link == null ? null : Uri.tryParse(link);
  return uri != null && (uri.scheme == 'https' || uri.scheme == 'http')
      ? uri
      : null;
}

/// Corps d'un article rendu en widgets natifs.
class BlogMarkdown extends StatefulWidget {
  const BlogMarkdown(this.source, {super.key});

  final String source;

  @override
  State<BlogMarkdown> createState() => _BlogMarkdownState();
}

class _BlogMarkdownState extends State<BlogMarkdown> {
  late List<MdBlock> _blocks = parseMarkdown(widget.source);
  final _recognizers = <TapGestureRecognizer>[];

  @override
  void didUpdateWidget(BlogMarkdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source != widget.source) {
      _blocks = parseMarkdown(widget.source);
    }
  }

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  InlineSpan _rich(String text, TextStyle? base) {
    final t = context.omeo;
    return TextSpan(
      style: base,
      children: [
        for (final s in parseInline(text))
          if (safeLink(s.link) case final uri?)
            TextSpan(
              text: s.text,
              style: TextStyle(
                color: t.primaryText,
                decoration: TextDecoration.underline,
                decorationColor: t.primaryText,
              ),
              recognizer:
                  (TapGestureRecognizer()
                        ..onTap = () => unawaited(openExternal(uri)))
                      .also(
                        _recognizers.add,
                      ),
            )
          else
            TextSpan(
              text: s.text,
              style: TextStyle(
                fontWeight: s.bold ? OmeoTokens.weightSemibold : null,
                fontStyle: s.italic ? FontStyle.italic : null,
                fontFamily: s.code ? 'monospace' : null,
                backgroundColor: s.code ? t.surface2 : null,
              ),
            ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Les recognizers sont recréés à chaque construction.
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();

    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final body = text.bodyLarge?.copyWith(height: 1.6, color: t.text);

    Widget block(MdBlock b) => switch (b) {
      MdHeading(:final level, text: final title) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 4),
        child: Semantics(
          header: true,
          child: Text.rich(
            _rich(
              title,
              level <= 2
                  ? text.titleLarge?.copyWith(fontSize: 21)
                  : text.titleMedium?.copyWith(fontSize: 17),
            ),
          ),
        ),
      ),
      MdParagraph(text: final p) => Text.rich(_rich(p, body)),
      MdList(:final items, :final ordered) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, item) in items.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 26,
                    child: Text(
                      ordered ? '${index + 1}.' : '•',
                      style: body?.copyWith(color: t.text2),
                    ),
                  ),
                  Expanded(child: Text.rich(_rich(item, body))),
                ],
              ),
            ),
        ],
      ),
      MdQuote(text: final q) => Container(
        padding: const EdgeInsetsDirectional.only(start: 14),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: t.primary, width: 3),
          ),
        ),
        child: Text.rich(
          _rich(q, body?.copyWith(fontStyle: FontStyle.italic)),
        ),
      ),
      MdTable(:final header, :final rows) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Table(
          defaultColumnWidth: const IntrinsicColumnWidth(),
          border: TableBorder.symmetric(
            inside: BorderSide(color: t.line),
            outside: BorderSide(color: t.line),
          ),
          children: [
            TableRow(
              decoration: BoxDecoration(color: t.surface2),
              children: [
                for (final h in header)
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text.rich(
                      _rich(
                        h,
                        text.bodyMedium?.copyWith(
                          fontWeight: OmeoTokens.weightSemibold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            for (final row in rows)
              TableRow(
                children: [
                  for (var c = 0; c < header.length; c++)
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text.rich(
                        _rich(c < row.length ? row[c] : '', text.bodyMedium),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final b in _blocks)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: block(b),
          ),
      ],
    );
  }
}

extension<T> on T {
  /// Passe la valeur à [use] puis la renvoie (recognizers à libérer).
  T also(void Function(T value) use) {
    use(this);
    return this;
  }
}
