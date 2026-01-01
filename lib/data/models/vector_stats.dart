class VectorStats {
  final double eyeContactPercent; // 0.0 - 1.0
  final double avgHeadRotationY;
  final double gestureIntensity; // 0.0 - 1.0
  final int gestureSymmetryScore; // 0 - 100
  final int postureStabilityScore; // 0 - 100
  final int bodyOpennessScore; // 0 - 100
  final int faceTouchCount;
  final bool noFaceDetected;

  VectorStats({
    required this.eyeContactPercent,
    required this.avgHeadRotationY,
    required this.gestureIntensity,
    required this.gestureSymmetryScore,
    required this.postureStabilityScore,
    required this.bodyOpennessScore,
    required this.faceTouchCount,
    required this.noFaceDetected,
  });

  Map<String, dynamic> toJson() {
    return {
      'version': 2,
      'eye_contact_percent': eyeContactPercent,
      'avg_head_rotation_y': avgHeadRotationY,
      'gesture_intensity': gestureIntensity,
      'gesture_symmetry_score': gestureSymmetryScore,
      'posture_stability_score': postureStabilityScore,
      'body_openness_score': bodyOpennessScore,
      'face_touch_count': faceTouchCount,
      'no_face_detected': noFaceDetected,
    };
  }
}
