class SessionModel {
  final int id;
  final String mode;
  final String? title;
  final DateTime createdAt;
  final double durationSeconds;
  final double? overallScore;
  final String? transcript;
  final String? feedback;
  final Map<String, dynamic>? stats;

  SessionModel({
    required this.id,
    required this.mode,
    this.title,
    required this.createdAt,
    required this.durationSeconds,
    this.overallScore,
    this.transcript,
    this.feedback,
    this.stats,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      id: json['id'],
      mode: json['mode'],
      title: json['title'],
      createdAt: DateTime.parse(json['created_at']),
      durationSeconds: (json['duration_seconds'] as num).toDouble(),
      overallScore: json['overall_score'] != null
          ? (json['overall_score'] as num).toDouble()
          : null,
      transcript: json['transcript'],
      feedback: json['feedback'],
      stats: json['stats'],
    );
  }
}
