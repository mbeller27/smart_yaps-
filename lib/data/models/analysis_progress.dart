import '../../core/app_strings.dart';

/// Model for tracking analysis progress
class AnalysisProgress {
  final int currentStep;
  final int totalSteps;
  final String currentOperation;
  final double percentage;
  final Duration estimatedRemaining;

  AnalysisProgress({
    required this.currentStep,
    required this.totalSteps,
    required this.currentOperation,
    required this.percentage,
    required this.estimatedRemaining,
  });

  /// Format step as "2/4"
  String get stepText => '$currentStep/$totalSteps';

  /// Format remaining time as "2:30"
  String get timeRemaining {
    final minutes = estimatedRemaining.inMinutes;
    final seconds = estimatedRemaining.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  /// Create initial progress (0%)
  factory AnalysisProgress.initial(int totalSteps) {
    return AnalysisProgress(
      currentStep: 0,
      totalSteps: totalSteps,
      currentOperation: AppStrings.get('starting'),
      percentage: 0.0,
      estimatedRemaining: Duration.zero,
    );
  }

  /// Create completed progress (100%)
  factory AnalysisProgress.completed(int totalSteps) {
    return AnalysisProgress(
      currentStep: totalSteps,
      totalSteps: totalSteps,
      currentOperation: AppStrings.get('completed'),
      percentage: 100.0,
      estimatedRemaining: Duration.zero,
    );
  }
}

/// Represents a single stage in the analysis process
class ProgressStage {
  final String name;
  final int durationSeconds;
  final int weightPercentage;

  const ProgressStage({
    required this.name,
    required this.durationSeconds,
    required this.weightPercentage,
  });
}

/// Predefined stages for Mode 1 analysis
List<ProgressStage> get mode1Stages => [
  ProgressStage(
    name: AppStrings.get('uploading_audio'),
    durationSeconds: 2,
    weightPercentage: 5,
  ),
  ProgressStage(
    name: AppStrings.get('transcribing_voice'),
    durationSeconds: 8,
    weightPercentage: 15,
  ),
  ProgressStage(
    name: AppStrings.get('analyzing_content'),
    durationSeconds: 2,
    weightPercentage: 5,
  ),
  ProgressStage(
    name: AppStrings.get('generating_feedback'),
    durationSeconds: 85, // REALITY: ~82s
    weightPercentage: 75,
  ),
];

/// Predefined stages for Mode 2 analysis
List<ProgressStage> get mode2Stages => [
  ProgressStage(
    name: AppStrings.get('uploading_video'),
    durationSeconds: 4,
    weightPercentage: 5,
  ),
  ProgressStage(
    name: AppStrings.get('extracting_audio'),
    durationSeconds: 3,
    weightPercentage: 10,
  ),
  ProgressStage(
    name: AppStrings.get('transcribing_voice'),
    durationSeconds: 8,
    weightPercentage: 10,
  ),
  ProgressStage(
    name: AppStrings.get('analyzing_body_language'),
    durationSeconds: 10,
    weightPercentage: 10,
  ),
  ProgressStage(
    name: AppStrings.get('generating_holistic_feedback'),
    durationSeconds: 100, // Roughly 100s for holistic
    weightPercentage: 65,
  ),
];
