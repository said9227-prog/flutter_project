import 'package:flutter_3d_controller/flutter_3d_controller.dart';

/// Named camera presets (azimuth, polar angle in degrees).
class TubeViewPreset {
  const TubeViewPreset(this.id, this.theta, this.phi);

  final String id;
  final double theta;
  final double phi;
}

const List<TubeViewPreset> kTubeViewPresets = [
  TubeViewPreset('view_front', 0, 75),
  TubeViewPreset('view_side', 90, 75),
  TubeViewPreset('view_back', 180, 75),
  TubeViewPreset('view_top', 0, 22.5),
  TubeViewPreset('view_iso', 45, 55),
  TubeViewPreset('view_bottom', 0, 157.5),
];

/// Smooth camera helper around [Flutter3DController].
///
/// Every call is guarded: if the 3D engine is not ready (or failed to start)
/// nothing throws and the rest of the app keeps working.
class TubeCamera {
  TubeCamera() : controller = Flutter3DController();

  final Flutter3DController controller;

  double theta = 0;
  double phi = 75;

  /// Orbit radius in percent of the automatic framing distance.
  double radius = 100;
  bool rotating = false;

  static const double minRadius = 45;
  static const double maxRadius = 200;

  void _apply() {
    try {
      controller.setCameraOrbit(theta, phi, radius);
    } catch (_) {}
  }

  void zoomIn() {
    radius = (radius - 15).clamp(minRadius, maxRadius).toDouble();
    _apply();
  }

  void zoomOut() {
    radius = (radius + 15).clamp(minRadius, maxRadius).toDouble();
    _apply();
  }

  void setPreset(TubeViewPreset preset) {
    theta = preset.theta;
    phi = preset.phi;
    _apply();
  }

  void reset() {
    theta = 0;
    phi = 75;
    radius = 100;
    try {
      if (rotating) controller.stopRotation();
      controller.resetCameraOrbit();
    } catch (_) {}
    rotating = false;
  }

  /// Returns the new rotating state.
  bool toggleRotation() {
    rotating = !rotating;
    try {
      if (rotating) {
        controller.startRotation(rotationSpeed: 30);
      } else {
        controller.pauseRotation();
      }
    } catch (_) {}
    return rotating;
  }
}
