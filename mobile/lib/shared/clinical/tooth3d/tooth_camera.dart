import 'dart:math' as math;

import 'package:flutter/painting.dart' show Size;
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

import 'tooth_points.dart';

/// The side the teeth are seen from.
enum ToothSide {
  front(yaw: 0, pitch: 0, distance: 13.4, target: [0, -.12, 0], turn: 2.6),
  upper(yaw: 0, pitch: -1.5, distance: 12, target: [0, .1, .3], turn: 1),
  lower(yaw: 0, pitch: 1.5, distance: 12.4, target: [0, -.5, -.15], turn: 1);

  const ToothSide({
    required this.yaw,
    required this.pitch,
    required this.distance,
    required this.target,
    required this.turn,
  });

  final double yaw;
  final double pitch;
  final double distance;
  final List<double> target;

  /// The furthest the model turns to each side, in radians.
  final double turn;

  bool shows(int tooth) => switch (this) {
    front => true,
    upper => ToothPoints.isUpper(tooth),
    lower => !ToothPoints.isUpper(tooth),
  };
}

double _middleOfJaw(vm.Vector3 right) {
  final places = [
    for (var tooth = 21; tooth <= 28; tooth++)
      for (final side in const [1, -1])
        side * ToothPoints.of(tooth).centre[0] * right.x +
            ToothPoints.of(tooth).centre[2] * right.z,
  ];
  return (places.reduce(math.min) + places.reduce(math.max)) / 2;
}

/// The camera on [side], turned by [yaw]. Its "up" turns with it, so the views from
/// above and below never flip over.
PerspectiveCamera toothCamera(ToothSide side, double yaw, Size size) {
  final pitch = side.pitch;
  // A low or narrow view moves the camera back, so that the whole jaw stays in it.
  final fit = [
    1.0,
    300 / math.max(size.height, 1),
    1.12 * size.height / math.max(size.width, 1),
  ].reduce(math.max);
  // The side of the jaw is closer than its front, so it needs more room.
  final room = side == ToothSide.front ? 1 + .12 * math.sin(yaw).abs() : 1;
  final distance = side.distance * fit * room;
  // Turned to the side, the jaw is no longer in the middle: follow it.
  final right = vm.Vector3(math.cos(yaw), 0, -math.sin(yaw));
  final target =
      vm.Vector3.array(side.target) +
      (side == ToothSide.front
          ? right * _middleOfJaw(right)
          : vm.Vector3.zero());
  return PerspectiveCamera(
    fovRadiansY: 28 * vm.degrees2Radians,
    fovNear: .5,
    fovFar: 80,
    position:
        target +
        vm.Vector3(
              math.sin(yaw) * math.cos(pitch),
              math.sin(pitch),
              math.cos(yaw) * math.cos(pitch),
            ) *
            distance,
    target: target,
    up: vm.Vector3(
      -math.sin(yaw) * math.sin(pitch),
      math.cos(pitch),
      -math.cos(yaw) * math.sin(pitch),
    ),
  );
}
