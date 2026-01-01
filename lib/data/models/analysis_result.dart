class AnalysisResult {
  final String transcript;
  final String feedback;
  final int fillerWordCount;
  final double durationSeconds;

  AnalysisResult({
    required this.transcript,
    required this.feedback,
    required this.fillerWordCount,
    required this.durationSeconds,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    return AnalysisResult(
      transcript: json['transcript'] ?? '',
      feedback: json['feedback'] ?? '',
      fillerWordCount: json['filler_word_count'] ?? 0,
      durationSeconds: (json['duration_seconds'] ?? 0).toDouble(),
    );
  }
}

class Mode2AnalysisResponse {
  final String transcript;
  final String feedback;
  final double bodyLanguageScore;
  final double overallScore;

  Mode2AnalysisResponse({
    required this.transcript,
    required this.feedback,
    required this.bodyLanguageScore,
    required this.overallScore,
  });

  factory Mode2AnalysisResponse.fromJson(Map<String, dynamic> json) {
    return Mode2AnalysisResponse(
      transcript: json['transcript'] ?? '',
      feedback: json['feedback'] ?? '',
      bodyLanguageScore: (json['body_language_score'] ?? 0).toDouble(),
      overallScore: (json['overall_score'] ?? 0).toDouble(),
    );
  }
}
