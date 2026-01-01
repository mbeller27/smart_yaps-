import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:smart_yaps/presentation/widgets/gemini_feedback_sheet.dart';
import 'package:smart_yaps/data/services/api_service.dart';
import 'package:smart_yaps/data/models/analysis_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import '../themes/app_theme.dart';
import '../../core/app_strings.dart';

// Progress Indicator
import '../../data/models/analysis_progress.dart';
import '../../utils/progress_controller.dart';
import '../widgets/analysis_progress_indicator.dart';
import '../../core/utils/toast_utils.dart';

class Mode1Page extends StatefulWidget {
  const Mode1Page({super.key});

  @override
  State<Mode1Page> createState() => _Mode1PageState();
}

class _Mode1PageState extends State<Mode1Page> with TickerProviderStateMixin {
  late final AudioRecorder _audioRecorder;
  final ApiService _apiService = ApiService();
  final SpeechToText _speechToText = SpeechToText();

  bool _isRecording = false;
  bool _isAnalyzing = false;
  bool _speechEnabled = false;
  String? _audioPath;
  String _liveTranscript = "";
  int _recordDuration = 0;
  Timer? _timer;

  // Progress tracking
  ProgressController? _progressController;
  AnalysisProgress? _currentProgress;
  AnalysisResult? _result;
  String? _errorMessage;

  // Animation
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _audioRecorder = AudioRecorder();
    _initSpeech();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  void _initSpeech() async {
    try {
      _speechEnabled = await _speechToText.initialize();
      setState(() {});
    } catch (e) {
      debugPrint("Speech init error: $e");
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    _waveController.dispose();
    _progressController?.dispose();
    _stopRecordingAndDispose();
    super.dispose();
  }

  Future<void> _stopRecordingAndDispose() async {
    try {
      if (await _audioRecorder.isRecording()) {
        await _audioRecorder.stop();
      }
      await _audioRecorder.dispose();
      await _speechToText.stop();
      _speechToText.cancel();
    } catch (e) {
      debugPrint("Error disposing Mode 1 audio: $e");
    }
  }

  Future<void> _startRecording() async {
    HapticFeedback.mediumImpact();
    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getApplicationDocumentsDirectory();
        final path =
            '${directory.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';

        if (_speechEnabled) {
          _liveTranscript = "";
          await _speechToText.listen(
            onResult: _onSpeechResult,
            listenFor: const Duration(minutes: 10),
            pauseFor: const Duration(seconds: 30),
            listenOptions: SpeechListenOptions(partialResults: true),
            listenMode: ListenMode.dictation,
          );
        }

        await _audioRecorder.start(const RecordConfig(), path: path);
        setState(() {
          _isRecording = true;
          _audioPath = path;
          _recordDuration = 0;
          _errorMessage = null;
        });
        _startTimer();
      }
    } catch (e) {
      setState(() => _errorMessage = "Failed to start recording: $e");
    }
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    setState(() => _liveTranscript = result.recognizedWords);
  }

  Future<void> _stopRecording() async {
    HapticFeedback.lightImpact();
    _timer?.cancel();
    await _speechToText.stop();
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _audioPath = path;
      });
    } catch (e) {
      setState(() {
        _isRecording = false;
        _errorMessage = "Failed to stop recording: $e";
      });
    }
  }

  Future<void> _analyzeRecording() async {
    if (_audioPath == null) return;

    // VALIDATION: Minimum 10 seconds
    if (_recordDuration < 10) {
      ToastUtils.showTopToast(
        context,
        "Rekaman minimal 10 detik agar analisis akurat.",
        isError: true,
      );
      return;
    }

    HapticFeedback.heavyImpact();

    setState(() {
      _isAnalyzing = true;
      _errorMessage = null;
    });

    // Show progress dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: _currentProgress == null
                    ? const CircularProgressIndicator(color: AppTheme.primary)
                    : AnalysisProgressIndicator(
                        progress: _currentProgress!,
                        accentColor: AppTheme.primary,
                      ),
              ),
            ),
          ),
        ),
      );
    }

    _progressController = ProgressController(
      stages: mode1Stages,
      onUpdate: (progress) {
        if (mounted) setState(() => _currentProgress = progress);
      },
    );
    _progressController!.start();

    try {
      final result = await _apiService.analyzeAudioMode1(_audioPath!);
      _progressController?.stop();
      if (mounted) Navigator.pop(context);
      setState(() => _result = result);
    } catch (e) {
      _progressController?.stop();
      if (mounted) Navigator.pop(context);

      String msg = e.toString();
      if (msg.contains("503") || msg.contains("ngrok")) {
        msg =
            "Server tidak dapat dijangkau (503).\nPastikan backend berjalan dan URL Ngrok di pengaturan benar.";
      } else if (msg.contains("Timeout")) {
        msg = "Waktu habis. Koneksi internet lambat atau server sibuk.";
      } else if (msg.contains("401") ||
          msg.contains("expired token") ||
          msg.contains("Unauthorized")) {
        msg =
            "Sesi telah berakhir (401).\nSilakan Logout dan Login kembali untuk memperbarui sesi.";
      } else if (msg.contains("No speech detected") || msg.contains("400")) {
        msg =
            "Suara tidak terdeteksi.\nPastikan Anda berbicara dengan jelas dan mikrofon berfungsi.";
      } else {
        // Clean up nested exception text
        msg = msg
            .replaceAll("Exception: ", "")
            .replaceAll("Network Error (Mode 1): ", "");
      }

      setState(() => _errorMessage = msg);
    } finally {
      setState(() => _isAnalyzing = false);
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      setState(() => _recordDuration++);
    });
  }

  String _formatDuration(int seconds) {
    final minutes = (seconds / 60).floor();
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
        title: Text(
          AppStrings.get('audio_analysis_title'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Aurora Background
          _buildAuroraBackground(),

          // Main Content
          SafeArea(
            child: _result == null
                ? _buildRecordingView()
                : _buildResultsView(),
          ),
        ],
      ),
    );
  }

  Widget _buildAuroraBackground() {
    return AnimatedBuilder(
      animation: _waveController,
      builder: (context, child) {
        return Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.darkBackgroundGradient,
          ),
          child: Stack(
            children: [
              Positioned(
                top: -50 + math.sin(_waveController.value * 2 * math.pi) * 20,
                right: -100,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.primary.withValues(alpha: 0.3),
                        AppTheme.primary.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom:
                    -100 + math.cos(_waveController.value * 2 * math.pi) * 30,
                left: -50,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.secondary.withValues(alpha: 0.2),
                        AppTheme.secondary.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecordingView() {
    return Column(
      children: [
        const Spacer(),

        // Timer Display
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _isRecording ? _pulseAnimation.value : 1.0,
              child: Text(
                _formatDuration(_recordDuration),
                style: TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.w200,
                  color: _isRecording ? AppTheme.accent : Colors.white,
                  letterSpacing: -2,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Text(
          _isRecording
              ? AppStrings.get('recording_state')
              : (_audioPath != null
                    ? AppStrings.get('ready_state')
                    : AppStrings.get('tap_to_start')),
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 16,
            letterSpacing: 1,
          ),
        ),

        const SizedBox(height: 40),

        // Audio Visualizer
        _buildAudioVisualizer(),

        const SizedBox(height: 32),

        // Live Transcript Glass Card
        if (_isRecording || _liveTranscript.isNotEmpty) _buildTranscriptCard(),

        // Error Message
        if (_errorMessage != null) _buildErrorMessage(),

        const Spacer(),

        // Control Buttons
        _buildControlPanel(),

        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildAudioVisualizer() {
    return SizedBox(
      height: 60,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(20, (index) {
          return AnimatedBuilder(
            animation: _waveController,
            builder: (context, child) {
              final wave = math.sin(
                (_waveController.value * 2 * math.pi) + (index * 0.3),
              );
              return AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 5,
                height: _isRecording
                    ? 15 + (wave * 20).abs() + (index % 3) * 8
                    : 5,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: _isRecording
                        ? [AppTheme.primary, AppTheme.secondary]
                        : [Colors.white24, Colors.white24],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            },
          );
        }),
      ),
    );
  }

  Widget _buildTranscriptCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      height: 120,
      decoration: BoxDecoration(
        color: AppTheme.backgroundDarkAlt, // Solid
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: SingleChildScrollView(
        reverse: true,
        child: Text(
          _liveTranscript.isEmpty
              ? AppStrings.get('listening_state')
              : _liveTranscript,
          style: TextStyle(
            color: _liveTranscript.isEmpty ? Colors.white54 : Colors.white,
            fontSize: 15,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.error.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.error.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlPanel() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: AppTheme.backgroundDarkAlt, // Solid
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Delete Button
          if (_audioPath != null && !_isRecording && !_isAnalyzing)
            _buildControlButton(
              icon: Icons.delete_outline_rounded,
              color: Colors.white70,
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() {
                  _audioPath = null;
                  _recordDuration = 0;
                  _liveTranscript = "";
                });
              },
            )
          else
            const SizedBox(width: 56),

          // Main Action Button
          _buildMainButton(),

          // Spacer
          const SizedBox(width: 56),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppTheme.deepTeal, // Solid
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 28), // White in dark mode
      ),
    );
  }

  Widget _buildMainButton() {
    final isReady = _audioPath != null && !_isRecording;

    return GestureDetector(
      onTap: _isAnalyzing
          ? null
          : () {
              if (_isRecording) {
                _stopRecording();
              } else if (isReady) {
                _analyzeRecording();
              } else {
                _startRecording();
              }
            },
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _isRecording ? _pulseAnimation.value : 1.0,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: _isRecording
                    ? null
                    : LinearGradient(
                        colors: isReady
                            ? [AppTheme.secondary, AppTheme.primary]
                            : [AppTheme.primary, AppTheme.primaryLight],
                      ),
                color: _isRecording ? Colors.white : null,
                shape: BoxShape.circle,
                border: _isRecording
                    ? Border.all(color: AppTheme.error, width: 4)
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: (_isRecording ? AppTheme.error : AppTheme.primary)
                        .withValues(alpha: 0.4),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: _isAnalyzing
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      )
                    : Icon(
                        _isRecording
                            ? Icons.stop_rounded
                            : (isReady
                                  ? Icons.auto_awesome_rounded
                                  : Icons.mic_rounded),
                        color: _isRecording ? AppTheme.error : Colors.white,
                        size: 36,
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildResultsView() {
    if (_result == null) return const SizedBox.shrink();

    return GeminiFeedbackSheet(
      title: AppStrings.get('audio_analysis_title'),
      feedback: _result!.feedback,
      onClose: () {
        setState(() {
          _result = null;
          _audioPath = null;
          _recordDuration = 0;
          _liveTranscript = "";
        });
      },
    );
  }
}
