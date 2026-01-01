import 'dart:async';
import '../data/models/analysis_progress.dart';

/// Controller for managing timer-based progress tracking
class ProgressController {
  final List<ProgressStage> stages;
  final Function(AnalysisProgress) onUpdate;

  Timer? _timer;
  int _currentStageIndex = 0;
  int _elapsedSeconds = 0;
  bool _isRunning = false;

  ProgressController({required this.stages, required this.onUpdate});

  /// Start progress tracking
  void start() {
    if (_isRunning) return;

    _isRunning = true;
    _currentStageIndex = 0;
    _elapsedSeconds = 0;

    // Send initial progress
    _updateProgress();

    // Update every second
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _elapsedSeconds++;
      _updateProgress();

      // Auto-stop when all stages complete
      final totalDuration = _getTotalDuration();
      if (_elapsedSeconds >= totalDuration) {
        stop(complete: true);
      }
    });
  }

  /// Update progress calculation
  void _updateProgress() {
    // Determine current stage based on elapsed time
    int cumulativeDuration = 0;
    for (int i = 0; i < stages.length; i++) {
      cumulativeDuration += stages[i].durationSeconds;
      if (_elapsedSeconds < cumulativeDuration) {
        _currentStageIndex = i;
        break;
      }
    }

    // Clamp to last stage if over time
    if (_currentStageIndex >= stages.length) {
      _currentStageIndex = stages.length - 1;
    }

    final currentStage = stages[_currentStageIndex];

    // Calculate cumulative percentage from completed stages
    int cumulativeWeight = 0;
    for (int i = 0; i < _currentStageIndex; i++) {
      cumulativeWeight += stages[i].weightPercentage;
    }

    // Calculate progress within current stage
    final stageStartTime = _getStageStartTime(_currentStageIndex);
    final stageElapsed = _elapsedSeconds - stageStartTime;
    final stageProgress = (stageElapsed / currentStage.durationSeconds).clamp(
      0.0,
      1.0,
    );
    final currentStagePercentage =
        stageProgress * currentStage.weightPercentage;

    // Total percentage
    final totalPercentage = (cumulativeWeight + currentStagePercentage).clamp(
      0.0,
      100.0,
    );

    // Calculate remaining time
    final totalDuration = _getTotalDuration();
    final remainingSeconds = (totalDuration - _elapsedSeconds).clamp(
      0,
      totalDuration,
    );
    final remaining = Duration(seconds: remainingSeconds);

    // Send update
    onUpdate(
      AnalysisProgress(
        currentStep: _currentStageIndex + 1,
        totalSteps: stages.length,
        currentOperation: currentStage.name,
        percentage: totalPercentage,
        estimatedRemaining: remaining,
      ),
    );
  }

  /// Get start time of specific stage
  int _getStageStartTime(int stageIndex) {
    int start = 0;
    for (int i = 0; i < stageIndex; i++) {
      start += stages[i].durationSeconds;
    }
    return start;
  }

  /// Get total duration of all stages
  int _getTotalDuration() {
    return stages.fold<int>(0, (sum, stage) => sum + stage.durationSeconds);
  }

  /// Stop progress tracking
  void stop({bool complete = false}) {
    _timer?.cancel();
    _timer = null;
    _isRunning = false;

    if (complete) {
      // Send completion update
      onUpdate(AnalysisProgress.completed(stages.length));
    }
  }

  /// Check if controller is running
  bool get isRunning => _isRunning;

  /// Dispose controller
  void dispose() {
    stop();
  }
}
