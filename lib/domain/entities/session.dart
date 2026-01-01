class Session {
  final int id;
  final String mode;
  final String? title;
  final String transcript;
  final String feedback;
  final DateTime createdAt;
  final Map<String, dynamic> stats;

  Session({
    required this.id,
    required this.mode,
    this.title,
    required this.transcript,
    required this.feedback,
    required this.createdAt,
    required this.stats,
  });

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      id: json['id'],
      mode: json['mode'] ?? 'unknown',
      title: json['title'],
      transcript: json['transcript'] ?? '',
      feedback: json['feedback'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
      stats: json['stats'] ?? {},
    );
  }
}
