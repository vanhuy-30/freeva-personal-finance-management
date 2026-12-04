/// One question in Câu hỏi thường gặp, as the server sends it (WA-P7-E01).
class FaqEntry {
  const FaqEntry(this.question, this.answer);

  final String question;
  final String answer;

  Map<String, String> toJson() => {'question': question, 'answer': answer};

  /// Reads `{items: [{question, answer}]}`; skips entries that are not text.
  static List<FaqEntry> listFromJson(Object? json) {
    final items = json is Map ? json['items'] : null;
    if (items is! List) throw const FormatException('faq');
    return [
      for (final item in items)
        if (item is Map &&
            item['question'] is String &&
            item['answer'] is String &&
            (item['question'] as String).trim().isNotEmpty)
          FaqEntry(item['question'] as String, item['answer'] as String),
    ];
  }
}

abstract class FaqRepository {
  /// Last list saved on this device for [locale], or null.
  Future<List<FaqEntry>?> readCached(String locale);

  /// The app's published questions for [locale]; saved on success, null when
  /// the server cannot be reached.
  Future<List<FaqEntry>?> fetch(String locale);
}
