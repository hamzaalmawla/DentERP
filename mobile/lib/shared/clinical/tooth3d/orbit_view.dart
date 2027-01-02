import 'dart:math' as math;

import 'package:flutter_scene/scene.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math.dart' as vm;

import '../../../core/theme/app_tokens.dart';
import 'exam_scene.dart';

/// Where a 3D part is seen from, and how far a finger may turn it from there.
@immutable
class OrbitPose {
  const OrbitPose({
    required this.yaw,
    required this.pitch,
    required this.distance,
    required this.target,
    this.narrow = 1,
    this.turn = .75,
    this.tilt = .8,
  });

  final double yaw;
  final double pitch;
  final double distance;
  final (double, double, double) target;

  /// The width to keep in view, as a part of the height.
  final double narrow;

  /// The furthest it turns to each side, and up or down, in radians.
  final double turn;
  final double tilt;

  OrbitPose _moved({double? yaw, double? pitch, double? distance}) => OrbitPose(
    yaw: yaw ?? this.yaw,
    pitch: pitch ?? this.pitch,
    distance: distance ?? this.distance,
    target: target,
    narrow: narrow,
    turn: turn,
    tilt: tilt,
  );

  static OrbitPose lerp(OrbitPose a, OrbitPose b, double t) {
    double mix(double from, double to) => from + (to - from) * t;
    return OrbitPose(
      yaw: mix(a.yaw, b.yaw),
      pitch: mix(a.pitch, b.pitch),
      distance: mix(a.distance, b.distance),
      target: (
        mix(a.target.$1, b.target.$1),
        mix(a.target.$2, b.target.$2),
        mix(a.target.$3, b.target.$3),
      ),
      narrow: mix(a.narrow, b.narrow),
      turn: b.turn,
      tilt: b.tilt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is OrbitPose &&
      (yaw, pitch, distance, target, narrow, turn, tilt) ==
          (
            other.yaw,
            other.pitch,
            other.distance,
            other.target,
            other.narrow,
            other.turn,
            other.tilt,
          );

  @override
  int get hashCode => Object.hash(yaw, pitch, distance, target, narrow, turn, tilt);

  PerspectiveCamera camera(Size size) {
    final away = distance * math.max(1, narrow * size.height / math.max(size.width, 1));
    final middle = vm.Vector3(target.$1, target.$2, target.$3);
    return PerspectiveCamera(
      fovRadiansY: 28 * vm.degrees2Radians,
      fovNear: .5,
      fovFar: 80,
      position:
          middle +
          vm.Vector3(
                math.sin(yaw) * math.cos(pitch),
                math.sin(pitch),
                math.cos(yaw) * math.cos(pitch),
              ) *
              away,
      target: middle,
      up: vm.Vector3(
        -math.sin(yaw) * math.sin(pitch),
        math.cos(pitch),
        -math.cos(yaw) * math.sin(pitch),
      ),
    );
  }
}

/// A 3D part that a finger turns and zooms. It moves to a new [pose] by itself, and draws
/// only when something changes.
class OrbitView extends StatefulWidget {
  const OrbitView({
    super.key,
    required this.scene,
    required this.pose,
    required this.label,
    this.onTap,
  });

  final Scene scene;
  final OrbitPose pose;

  /// For screen readers.
  final String label;
  final ValueChanged<vm.Ray>? onTap;

  @override
  State<OrbitView> createState() => _OrbitViewState();
}

class _OrbitViewState extends State<OrbitView> with SingleTickerProviderStateMixin {
  final _frames = SceneViewController();
  late final AnimationController _way;
  late OrbitPose _from = widget.pose;
  late final _now = ValueNotifier(widget.pose);
  double _zoomStart = 0;

  @override
  void initState() {
    super.initState();
    _way = AnimationController(vsync: this, duration: const Duration(milliseconds: 420))
      ..addListener(() {
        _now.value = OrbitPose.lerp(_from, widget.pose, Curves.easeOutCubic.transform(_way.value));
      });
  }

  @override
  void didUpdateWidget(OrbitView old) {
    super.didUpdateWidget(old);
    if (old.pose != widget.pose) {
      _from = _now.value;
      if (MediaQuery.disableAnimationsOf(context)) {
        _now.value = widget.pose;
      } else {
        _way.forward(from: 0);
      }
    }
    _frames.requestFrame();
  }

  @override
  void dispose() {
    _way.dispose();
    _now.dispose();
    super.dispose();
  }

  void _turn(ScaleUpdateDetails finger) {
    final pose = widget.pose;
    final now = _now.value;
    _now.value = now._moved(
      yaw: (now.yaw - finger.focalPointDelta.dx * .0085).clamp(
        pose.yaw - pose.turn,
        pose.yaw + pose.turn,
      ),
      pitch: (now.pitch + finger.focalPointDelta.dy * .0085).clamp(
        math.max(pose.pitch - pose.tilt, -1.5),
        math.min(pose.pitch + pose.tilt, 1.5),
      ),
      distance: finger.pointerCount < 2
          ? null
          : (_zoomStart / finger.scale).clamp(pose.distance * .55, pose.distance * 1.3),
    );
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return Semantics(
          label: widget.label,
          child: GestureDetector(
            onScaleStart: (_) {
              _way.stop();
              _zoomStart = _now.value.distance;
            },
            onScaleUpdate: _turn,
            onTapUp: widget.onTap == null
                ? null
                : (tap) => widget.onTap!(
                    _now.value
                        .camera(size)
                        .screenPointToRay(
                          vm.Vector2(tap.localPosition.dx, tap.localPosition.dy),
                          Size2D(size.width, size.height),
                        ),
                  ),
            child: ClipRect(
              child: ColoredBox(
                color: AppColors.surface,
                child: ValueListenableBuilder(
                  valueListenable: _now,
                  builder: (context, pose, _) {
                    final camera = pose.camera(size);
                    lightFrom(widget.scene, camera);
                    return SceneView(
                      widget.scene,
                      camera: camera,
                      controller: _frames,
                      // Sharper than this costs a phone more than an eye can see.
                      pixelRatio: math.min(MediaQuery.devicePixelRatioOf(context), 2),
                      renderMode: SceneRenderMode.onDemand,
                      settleFrames: 2,
                      warmUp: true,
                      loadingBuilder: (_, _) => const Center(child: CircularProgressIndicator()),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
