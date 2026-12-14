/// The few Markdown shapes used by docs/legal, parsed without Flutter so the
/// terms and privacy policy can be shown in the app exactly as published.
sealed class LegalBlock {
  const LegalBlock();
}

class LegalHeading extends LegalBlock {
  const LegalHeading(this.level, this.text);

  /// 1 for `#`, 2 for `##`, 3 for `###`.
  final int level;
  final String text;
}

class LegalParagraph extends LegalBlock {
  const LegalParagraph(this.lines);
  final List<String> lines;
}

class LegalList extends LegalBlock {
  const LegalList(this.items, {required this.ordered});
  final List<String> items;
  final bool ordered;
}

class LegalTable extends LegalBlock {
  const LegalTable(this.header, this.rows);
  final List<String> header;
  final List<List<String>> rows;
}

/// A run of text, bold or not.
typedef LegalSpan = ({String text, bool bold});

final _heading = RegExp(r'^(#{1,3})\s+(.*?)\s*$');
final _bullet = RegExp(r'^[-*]\s+(.*)$');
final _number = RegExp(r'^\d+\.\s+(.*)$');
final _separator = RegExp(r'^\|?\s*:?-{3,}');

List<LegalBlock> parseLegalMarkdown(String source) {
  final blocks = <LegalBlock>[];
  var paragraph = <String>[];
  List<String>? list;
  var ordered = false;
  List<List<String>>? table;

  void flush() {
    if (paragraph.isNotEmpty) blocks.add(LegalParagraph(paragraph));
    paragraph = [];
    if (list != null) blocks.add(LegalList(list!, ordered: ordered));
    list = null;
    final rows = table;
    if (rows != null && rows.isNotEmpty) {
      blocks.add(LegalTable(rows.first, rows.skip(1).toList()));
    }
    table = null;
  }

  for (final raw in source.replaceAll('\r\n', '\n').split('\n')) {
    final line = raw.trimRight();
    if (line.trim().isEmpty) {
      flush();
      continue;
    }
    final head = _heading.firstMatch(line);
    if (head != null) {
      flush();
      blocks.add(LegalHeading(head.group(1)!.length, head.group(2)!));
      continue;
    }
    if (line.startsWith('|')) {
      if (paragraph.isNotEmpty || list != null) flush();
      if (_separator.hasMatch(line)) continue;
      final cells = line
          .replaceFirst(RegExp(r'^\|'), '')
          .replaceFirst(RegExp(r'\|$'), '')
          .split('|')
          .map((cell) => cell.trim())
          .toList();
      (table ??= []).add(cells);
      continue;
    }
    final bullet = _bullet.firstMatch(line);
    final number = _number.firstMatch(line);
    if (bullet != null || number != null) {
      if (paragraph.isNotEmpty || table != null) flush();
      final isOrdered = number != null && bullet == null;
      if (list != null && ordered != isOrdered) flush();
      ordered = isOrdered;
      // Numbered items keep their own number ("3. …"); bullets lose the dash.
      (list ??= []).add(isOrdered ? line : bullet!.group(1)!);
      continue;
    }
    if (list != null || table != null) flush();
    paragraph.add(line);
  }
  flush();
  return blocks;
}

/// Splits [text] on `**bold**` markers.
List<LegalSpan> legalSpans(String text) {
  final spans = <LegalSpan>[];
  var start = 0;
  for (final match in RegExp(r'\*\*(.+?)\*\*').allMatches(text)) {
    if (match.start > start) {
      spans.add((text: text.substring(start, match.start), bold: false));
    }
    spans.add((text: match.group(1)!, bold: true));
    start = match.end;
  }
  if (start < text.length) {
    spans.add((text: text.substring(start), bold: false));
  }
  return spans;
}
