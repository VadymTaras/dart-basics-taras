/// Текстовий аналізатор: підрахунок символів, слів, речень і частот.
class TextStats {
  final int characters;
  final int charactersNoSpaces;
  final int words;
  final int sentences;
  final int uniqueWords;
  final String? longestWord;

  const TextStats({
    required this.characters,
    required this.charactersNoSpaces,
    required this.words,
    required this.sentences,
    required this.uniqueWords,
    required this.longestWord,
  });
}

class TextAnalyzer {
  static final RegExp _wordRe = RegExp(r"[\p{L}\p{N}'’-]+", unicode: true);

  static List<String> tokenize(String text) =>
      _wordRe.allMatches(text.toLowerCase()).map((m) => m.group(0)!).toList();

  static TextStats analyze(String text) {
    final words = tokenize(text);
    final sentences =
        text.split(RegExp(r'[.!?]+')).where((s) => s.trim().isNotEmpty).length;
    String? longest;
    for (final w in words) {
      if (longest == null || w.length > longest.length) longest = w;
    }
    return TextStats(
      characters: text.length,
      charactersNoSpaces: text.replaceAll(RegExp(r'\s'), '').length,
      words: words.length,
      sentences: sentences,
      uniqueWords: words.toSet().length,
      longestWord: longest,
    );
  }

  /// [n] найчастіших слів; при однаковій частоті — за алфавітом.
  static List<MapEntry<String, int>> topWords(String text, {int n = 5}) {
    final freq = <String, int>{};
    for (final w in tokenize(text)) {
      freq[w] = (freq[w] ?? 0) + 1;
    }
    final entries = freq.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    return entries.take(n).toList();
  }
}
