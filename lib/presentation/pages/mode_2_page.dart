import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart'; // For WriteBuffer
import 'package:flutter/services.dart'; // For DeviceOrientation
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:smart_yaps/data/services/api_service.dart';
import 'package:smart_yaps/data/models/vector_stats.dart';
import 'package:record/record.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:smart_yaps/presentation/widgets/gemini_feedback_sheet.dart';
import '../themes/app_theme.dart';
import '../../core/app_strings.dart';

// Progress Indicator
import '../../data/models/analysis_progress.dart';
import '../../utils/progress_controller.dart';
import '../widgets/analysis_progress_indicator.dart';
import '../../core/utils/toast_utils.dart';

class Mode2Page extends StatefulWidget {
  const Mode2Page({super.key});

  @override
  State<Mode2Page> createState() => _Mode2PageState();
}

class _Mode2PageState extends State<Mode2Page>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  CameraController? _cameraController;
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableClassification: true,
      enableTracking: true,
      enableLandmarks: true,
      performanceMode: FaceDetectorMode.accurate,
    ),
  );

  // Audio Recording
  late final AudioRecorder _audioRecorder;
  String? _audioPath;

  // Pose Detection
  final PoseDetector _poseDetector = PoseDetector(
    options: PoseDetectorOptions(),
  );

  bool _isProcessing = false;
  List<Face> _faces = [];
  int _frameCounter = 0;

  // Recording State
  bool _isRecording = false;
  int _recordDuration = 0; // in seconds
  Timer? _recordTimer;

  // Orb Animation
  late AnimationController _orbController;
  late Animation<double> _orbAnimation;

  // Progress tracking
  ProgressController? _progressController;
  AnalysisProgress? _currentProgress;

  // === ENHANCED ML KIT METRICS (Accuracy Tuning) ===

  // Smoothing filters (Exponential Moving Average)
  double _smoothedGestureIntensity = 0.0;
  double _smoothedPostureScore = 50.0;
  final double _alpha = 0.3; // Smoothing factor (0-1, lower = smoother)

  // Debouncing for face touch
  int _lastFaceTouchFrame = -100; // Prevent spam detection
  final int _faceTouchCooldown = 10; // frames

  // Confidence tracking
  final List<double> _gestureSymmetryHistory = [];
  final List<double> _postureHistory = [];
  final int _historySize = 5; // Keep last 5 measurements

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _audioRecorder = AudioRecorder();
    _initializeCamera();
    _setupOrbAnimation();
    // Note: Recording does NOT auto-start. User must press Start.
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // App enters background/inactive state
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      if (_cameraController != null && _cameraController!.value.isInitialized) {
        // Safely stop stream if running
        if (_cameraController!.value.isStreamingImages) {
          _cameraController!.stopImageStream();
        }
        _cameraController?.dispose();
        _cameraController = null; // Prevent use
        debugPrint("Camera paused/disposed (Background)");
      }
    }
    // App resumes
    else if (state == AppLifecycleState.resumed) {
      if (_cameraController == null) {
        _initializeCamera();
        debugPrint("Camera resuming...");
      }
    }
  }

  // ... (rest of methods)

  /// Start recording session (audio + face/pose detection)
  Future<void> _startRecording() async {
    if (_isRecording) return;

    try {
      // 1. Start Audio
      if (await _audioRecorder.hasPermission()) {
        final directory = await getTemporaryDirectory();
        final path =
            '${directory.path}/mode2_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await _audioRecorder.start(const RecordConfig(), path: path);
        _audioPath = path;
      }

      // 2. Reset Stats - All body language metrics
      _totalFrames = 0;
      _faceDetectedFrames = 0;
      _totalHeadRotationY = 0;
      _totalGestureIntensity = 0;
      _gestureSymmetryScore = 50;
      _postureStabilityScore = 50;
      _bodyOpennessScore = 50;
      _faceTouchCount = 0;
      _lastWristPosition = null;
      _recordDuration = 0;

      // 3. Start Timer
      _recordTimer?.cancel();
      _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (mounted) {
          setState(() => _recordDuration++);
        }
      });

      // 4. Start Camera Stream (Face/Pose Detection)
      if (_cameraController != null &&
          !_cameraController!.value.isStreamingImages) {
        await _cameraController!.startImageStream(_processCameraImage);
        debugPrint("Camera stream started.");
      }

      setState(() => _isRecording = true);
      debugPrint("Recording started.");
    } catch (e) {
      debugPrint("Start Recording Error: $e");
    }
  }

  /// Stop recording session
  Future<void> _stopRecording() async {
    if (!_isRecording) return;

    // VALIDATION: Minimum 10 seconds
    if (_recordDuration < 10) {
      ToastUtils.showTopToast(
        context,
        "Rekaman minimal 10 detik. Silakan lanjutkan.",
        isError: false, // Warning, not error
      );
      return; // Do not stop
    }

    _recordTimer?.cancel();
    _recordTimer = null;

    // Stop camera stream
    if (_cameraController != null &&
        _cameraController!.value.isStreamingImages) {
      await _cameraController!.stopImageStream();
      debugPrint("Camera stream stopped.");
    }

    // Audio will be stopped in _finishAndAnalyze or dispose
    setState(() => _isRecording = false);
    debugPrint("Recording stopped.");
  }

  String _formatDuration(int seconds) {
    final minutes = (seconds / 60).floor();
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _setupOrbAnimation() {
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _orbAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _orbController, curve: Curves.easeInOut));
    _orbController.repeat(reverse: true);
  }

  Future<void> _initializeCamera() async {
    if (await Permission.camera.request().isGranted) {
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );

      await _cameraController?.initialize();
      if (!mounted) return;

      // Note: Image stream starts only when START is pressed
      setState(() {});
    }
  }

  // Vector Stats State - Full Body Language Metrics
  int _totalFrames = 0;
  int _faceDetectedFrames = 0;
  double _totalHeadRotationY = 0;

  // Gesture metrics
  double _totalGestureIntensity = 0; // Accumulated gesture movement
  int _gestureSymmetryScore = 50; // 0-100, 50 = balanced

  // Posture metrics
  int _postureStabilityScore = 50; // 0-100
  int _bodyOpennessScore = 50; // 0-100

  // Face touch detection
  int _faceTouchCount = 0;
  Offset? _lastWristPosition;

  // Timing
  int _lastProcessedTime = 0;
  static const int _processInterval = 500; // Process every 500ms per utama.txt

  Future<void> _processCameraImage(CameraImage image) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_isProcessing ||
        _cameraController == null ||
        (now - _lastProcessedTime < _processInterval)) {
      return;
    }

    _isProcessing = true;
    _lastProcessedTime = now;
    _frameCounter++;

    try {
      final inputImage = _inputImageFromCameraImage(image);
      if (inputImage == null) return;

      // Update Total Frames count
      _totalFrames++;

      // Alternate Processing: Face (Even) / Pose (Odd)
      if (_frameCounter % 2 == 0) {
        final faces = await _faceDetector.processImage(inputImage);
        if (mounted) setState(() => _faces = faces);

        if (faces.isNotEmpty) {
          _faceDetectedFrames++; // Approximate since checking every 2nd frame
          final face = faces.first;
          if (face.headEulerAngleY != null) {
            _totalHeadRotationY += face.headEulerAngleY!.abs();
          }
        }
      } else {
        final poses = await _poseDetector.processImage(inputImage);

        if (poses.isNotEmpty) {
          final pose = poses.first;
          _calculateBodyLanguageMetrics(pose, now);
        }
      }
    } catch (e) {
      debugPrint('Error processing frame: $e');
    } finally {
      _isProcessing = false;
    }
  }

  /// Calculate body language metrics from pose landmarks (ENHANCED VERSION)
  void _calculateBodyLanguageMetrics(Pose pose, int timestamp) {
    final landmarks = pose.landmarks;

    // Get key landmarks
    final leftWrist = landmarks[PoseLandmarkType.leftWrist];
    final rightWrist = landmarks[PoseLandmarkType.rightWrist];
    final leftShoulder = landmarks[PoseLandmarkType.leftShoulder];
    final rightShoulder = landmarks[PoseLandmarkType.rightShoulder];
    final leftHip = landmarks[PoseLandmarkType.leftHip];
    final rightHip = landmarks[PoseLandmarkType.rightHip];
    final nose = landmarks[PoseLandmarkType.nose];

    // === 1. GESTURE INTENSITY (Enhanced with smoothing) ===
    if (leftWrist != null && rightWrist != null) {
      final currentWristCenter = Offset(
        (leftWrist.x + rightWrist.x) / 2,
        (leftWrist.y + rightWrist.y) / 2,
      );

      if (_lastWristPosition != null) {
        final movement = (currentWristCenter - _lastWristPosition!).distance;
        final normalizedMovement = movement / 100; // Normalize

        // Exponential Moving Average for smooth tracking
        _smoothedGestureIntensity =
            (_alpha * normalizedMovement) +
            ((1 - _alpha) * _smoothedGestureIntensity);
        _totalGestureIntensity += _smoothedGestureIntensity;
      }
      _lastWristPosition = currentWristCenter;

      // === 2. GESTURE SYMMETRY (Enhanced with temporal averaging) ===
      final heightDiff = (leftWrist.y - rightWrist.y).abs();
      final rawSymmetry = (100 - heightDiff.clamp(0, 100)).toDouble();

      // Add to history
      _gestureSymmetryHistory.add(rawSymmetry);
      if (_gestureSymmetryHistory.length > _historySize) {
        _gestureSymmetryHistory.removeAt(0);
      }

      // Average over last N frames for stability
      final avgSymmetry =
          _gestureSymmetryHistory.reduce((a, b) => a + b) /
          _gestureSymmetryHistory.length;
      _gestureSymmetryScore = avgSymmetry.toInt();
    }

    // === 3. POSTURE STABILITY (Enhanced with shoulder+hip alignment) ===
    if (leftShoulder != null &&
        rightShoulder != null &&
        leftHip != null &&
        rightHip != null) {
      // Shoulder tilt
      final shoulderTilt = (leftShoulder.y - rightShoulder.y).abs();

      // Hip alignment (bonus check)
      final hipTilt = (leftHip.y - rightHip.y).abs();

      // Combined posture score (weighted average)
      final rawPosture =
          (100 - (shoulderTilt * 0.7 + hipTilt * 0.3).clamp(0, 100)).toDouble();

      // Temporal smoothing
      _postureHistory.add(rawPosture);
      if (_postureHistory.length > _historySize) {
        _postureHistory.removeAt(0);
      }

      _smoothedPostureScore =
          _postureHistory.reduce((a, b) => a + b) / _postureHistory.length;
      _postureStabilityScore = _smoothedPostureScore.toInt();
    }

    // === 4. BODY OPENNESS (Improved calculation) ===
    if (leftShoulder != null && rightShoulder != null) {
      final shoulderWidth = (leftShoulder.x - rightShoulder.x).abs();
      // Better normalization based on typical shoulder width range (50-200)
      _bodyOpennessScore = ((shoulderWidth - 50) / 150 * 100)
          .clamp(0, 100)
          .toInt();
    }

    // === 5. FACE TOUCH DETECTION (Debounced for accuracy) ===
    if (nose != null && (leftWrist != null || rightWrist != null)) {
      final nosePos = Offset(nose.x, nose.y);

      // Check cooldown to prevent spam detection
      if (_frameCounter - _lastFaceTouchFrame > _faceTouchCooldown) {
        bool touchDetected = false;

        if (leftWrist != null) {
          final leftWristPos = Offset(leftWrist.x, leftWrist.y);
          // Tighter threshold for accuracy (80 instead of 100)
          if ((leftWristPos - nosePos).distance < 80) {
            touchDetected = true;
          }
        }
        if (rightWrist != null) {
          final rightWristPos = Offset(rightWrist.x, rightWrist.y);
          if ((rightWristPos - nosePos).distance < 80) {
            touchDetected = true;
          }
        }

        if (touchDetected) {
          _faceTouchCount++;
          _lastFaceTouchFrame = _frameCounter;
        }
      }
    }

    // Update last face detected time
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    if (_cameraController == null) return null;

    final camera = _cameraController!.description;
    final sensorOrientation = camera.sensorOrientation;
    InputImageRotation? rotation;
    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    } else if (Platform.isAndroid) {
      var rotationCompensation =
          _orientations[_cameraController!.value.deviceOrientation];
      if (rotationCompensation == null) return null;
      if (camera.lensDirection == CameraLensDirection.front) {
        rotationCompensation = (sensorOrientation + rotationCompensation) % 360;
      } else {
        rotationCompensation =
            (sensorOrientation - rotationCompensation + 360) % 360;
      }
      rotation = InputImageRotationValue.fromRawValue(rotationCompensation);
    }
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null ||
        (Platform.isAndroid && format != InputImageFormat.nv21)) {
      return null;
    }

    if (image.planes.length != 1 && Platform.isAndroid) {
      // simplified handling
    }

    return InputImage.fromBytes(
      bytes: _concatenatePlanes(image.planes),
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );
  }

  Uint8List _concatenatePlanes(List<Plane> planes) {
    final allBytes = WriteBuffer();
    for (var plane in planes) {
      allBytes.putUint8List(plane.bytes);
    }
    return allBytes.done().buffer.asUint8List();
  }

  static final _orientations = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  bool _isProcessingNetwork = false;
  final ApiService _apiService = ApiService();

  Future<void> _finishAndAnalyze() async {
    // Pre-check: Must have recorded something
    if (_audioPath == null && !await _audioRecorder.isRecording()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.get('start_recording_warning')),
          backgroundColor: Colors.orangeAccent,
        ),
      );
      return;
    }

    setState(() {
      _isProcessingNetwork = true;
      _currentProgress = null;
    });

    // Show progress dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => PopScope(
          canPop: false,
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: _currentProgress == null
                ? const Center(child: CircularProgressIndicator())
                : AnalysisProgressIndicator(
                    progress: _currentProgress!,
                    accentColor: AppTheme.primary, // Deep purple for Mode 2
                  ),
          ),
        ),
      );
    }

    // Start progress tracking (Mode 2 has 5 stages)
    _progressController = ProgressController(
      stages: mode2Stages,
      onUpdate: (progress) {
        if (mounted) {
          setState(() => _currentProgress = progress);
        }
      },
    );
    _progressController!.start();

    // Stop timer
    _recordTimer?.cancel();
    _recordTimer = null;

    try {
      // 1. Calculate Aggregated Stats
      final eyeContact = _totalFrames > 0
          ? (_faceDetectedFrames / _totalFrames)
          : 0.0;
      final avgHeadRotation = _faceDetectedFrames > 0
          ? (_totalHeadRotationY / _faceDetectedFrames)
          : 0.0;
      final gestureIntensity = _totalFrames > 0
          ? (_totalGestureIntensity / _totalFrames).clamp(0.0, 1.0)
          : 0.0;

      final noFace = _faceDetectedFrames == 0;

      final stats = VectorStats(
        eyeContactPercent: eyeContact,
        avgHeadRotationY: avgHeadRotation,
        gestureIntensity: gestureIntensity,
        gestureSymmetryScore: _gestureSymmetryScore,
        postureStabilityScore: _postureStabilityScore,
        bodyOpennessScore: _bodyOpennessScore,
        faceTouchCount: _faceTouchCount,
        noFaceDetected: noFace,
      );

      // 2. Stop Audio Recording
      String? finalAudioPath;
      if (await _audioRecorder.isRecording()) {
        finalAudioPath = await _audioRecorder.stop();
        debugPrint("Audio stopped. Path: $finalAudioPath");
      } else {
        finalAudioPath = _audioPath;
        debugPrint("Using existing audio path: $finalAudioPath");
      }

      if (finalAudioPath == null || !File(finalAudioPath).existsSync()) {
        throw AppStrings.get('video_analysis_error');
      }

      setState(() => _isRecording = false);

      // 3. Send to Backend
      debugPrint("Sending to backend...");
      final result = await _apiService.analyzeVideoSession(
        finalAudioPath,
        stats,
      );
      debugPrint("Backend response received.");

      // Stop progress
      _progressController?.stop();

      // Close dialog
      if (mounted) Navigator.pop(context);

      // 4. Show Result
      if (!mounted) return;
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (context) => GeminiFeedbackSheet(
          title: AppStrings.get('analysis_complete'),
          feedback: result.feedback,
          score: double.tryParse(result.bodyLanguageScore.toString()) ?? 0,
          customContent: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Expanded(
                  child: _buildResultCard(
                    AppStrings.get('body_language'),
                    result.bodyLanguageScore.toStringAsFixed(0),
                    Icons.accessibility_new,
                    Colors.deepPurple,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildResultCard(
                    AppStrings.get('head_rotation'),
                    "${stats.avgHeadRotationY.toStringAsFixed(1)}°",
                    Icons.face_retouching_natural,
                    Colors.pink,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingNetwork = false;
        });
      }
    }
  }

  Widget _buildResultCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, // Solid white card
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.softShadow,
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color, // Solid color for icon background
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 20), // White icon
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.deepTeal,
            ),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeResources();
    super.dispose();
  }

  Future<void> _disposeResources() async {
    try {
      debugPrint("Stopping Mode 2 resources...");

      // 1. Stop Camera Immediately
      final camera = _cameraController;
      _cameraController = null; // Prevent future access
      if (camera != null) {
        if (camera.value.isStreamingImages) {
          await camera.stopImageStream();
        }
        await camera.dispose();
        debugPrint("Camera disposed.");
      }

      // 2. Stop Audio Recording
      if (await _audioRecorder.isRecording()) {
        await _audioRecorder.stop();
      }
      await _audioRecorder.dispose();
      debugPrint("Audio recorder disposed.");

      // 3. Close ML Detectors
      await _faceDetector.close();
      await _poseDetector.close();

      // 4. Dispose Animation
      _orbController.dispose();

      // 5. Dispose Progress Controller
      _progressController?.dispose();

      debugPrint("All Mode 2 resources stopped successfully.");
    } catch (e) {
      debugPrint("Error disposing Mode 2 resources: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return Scaffold(
        backgroundColor: AppTheme.backgroundDark,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.4),
                      blurRadius: 30,
                    ),
                  ],
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                AppStrings.get('initializing_camera'),
                style: const TextStyle(color: Colors.white60, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Camera Preview (Full Screen with safe area handling)
          LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.biggest;
              var scale =
                  size.aspectRatio * _cameraController!.value.aspectRatio;
              if (scale < 1) scale = 1 / scale;
              return Transform.scale(
                scale: scale,
                child: Center(child: CameraPreview(_cameraController!)),
              );
            },
          ),

          // 2. Light Gradient Overlay (Subtle Vignette for text readability)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(
                      alpha: 0.3,
                    ), // Top darkening for buttons
                    Colors.transparent,
                    Colors.black.withValues(
                      alpha: 0.3,
                    ), // Bottom darkening for controls
                  ],
                  stops: const [0.0, 0.2, 0.8],
                ),
              ),
            ),
          ),

          // 3. AI Orb (Fluentify Style - Violet/Pink)
          Positioned(
            bottom: 120,
            left: 0,
            right: 0,
            child: Column(
              children: [
                AnimatedBuilder(
                  animation: _orbAnimation,
                  builder: (context, child) {
                    return Container(
                      height: 100 * _orbAnimation.value,
                      width: 100 * _orbAnimation.value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppTheme.primary.withValues(alpha: 0.6),
                            AppTheme.secondary.withValues(alpha: 0.4),
                            Colors.white.withValues(alpha: 0.1),
                            Colors.transparent,
                          ],
                          stops: const [0.2, 0.5, 0.8, 1.0],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primary.withValues(alpha: 0.3),
                            blurRadius: 40,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // 4. Face Detection Status (Top Center)
          Positioned(
            top: 50,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.face_unlock_outlined,
                      color: _faces.isNotEmpty ? Colors.green : Colors.grey,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _faces.isNotEmpty
                          ? "Face Detected"
                          : "Looking for you...",
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 5. Top Bar (Close Button)
          Positioned(
            top: 50,
            left: 20,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: const Icon(Icons.close_rounded, color: Colors.black87),
              ),
            ),
          ),

          // 5. Bottom Controls (Timer + Start/Stop + Finish)
          Positioned(
            bottom: 40,
            left: 24,
            right: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Timer Display
                if (_isRecording)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.fiber_manual_record,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatDuration(_recordDuration),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            fontFamily: 'Courier',
                          ),
                        ),
                      ],
                    ),
                  ),

                // Control Buttons Row
                Row(
                  children: [
                    // Start/Stop Toggle Button
                    Expanded(
                      child: GestureDetector(
                        onTap: _isProcessingNetwork
                            ? null
                            : (_isRecording ? _stopRecording : _startRecording),
                        child: Container(
                          height: 60,
                          decoration: BoxDecoration(
                            color: _isRecording
                                ? Colors.redAccent
                                : AppTheme.success, // Green
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    (_isRecording
                                            ? Colors.redAccent
                                            : AppTheme.success)
                                        .withValues(alpha: 0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _isRecording ? Icons.pause : Icons.play_arrow,
                                  color: Colors.white,
                                  size: 28,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _isRecording ? "STOP" : "START",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 16),

                    // Finish & Analyze Button
                    Expanded(
                      child: GestureDetector(
                        onTap:
                            (_isProcessingNetwork ||
                                !_isRecording && _recordDuration == 0)
                            ? null
                            : _finishAndAnalyze,
                        child: Container(
                          height: 60,
                          decoration: BoxDecoration(
                            gradient: (_isRecording || _recordDuration > 0)
                                ? const LinearGradient(
                                    colors: [
                                      AppTheme.primary,
                                      AppTheme.accentDark,
                                    ],
                                  )
                                : LinearGradient(
                                    colors: [
                                      Colors.grey.shade400,
                                      Colors.grey.shade500,
                                    ],
                                  ),
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primary.withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Center(
                            child: _isProcessingNetwork
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.auto_awesome,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        "ANALYZE",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
