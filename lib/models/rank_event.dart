class RankDocument {
  final int originalIndex;
  final String text;
  final double score;

  RankDocument({
    required this.originalIndex,
    required this.text,
    required this.score,
  });

  factory RankDocument.fromJson(Map<String, dynamic> json) {
    return RankDocument(
      originalIndex: json['original_index'] ?? 0,
      text: json['text'] ?? '',
      score: (json['score'] ?? 0.0).toDouble(),
    );
  }
}