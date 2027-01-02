import 'dart:math' as math;

import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

import '../../models/enums.dart';
import '../fdi.dart';
import 'exam_scene.dart';
import 'mouth_regions.dart';
import 'orbit_view.dart';
import 'tooth_points.dart';

const _mouthSource = FmatSource<FmatFeature>('assets/materials/mouth.fmat');
final _mouthDefinition = FmatMaterial.define(_mouthSource);

/// The open mouth in 3D: lips, cheeks, gums, palate, tongue, its floor and the throat. Made
/// for this project; its teeth are those of the tooth chart.
class MouthModel {
  MouthModel._(this.scene, this._material);

  final Scene scene;
  final FmatMaterial _material;

  /// The tongue at rest, and lifted to show the floor of the mouth.
  final List<Node> _rest = [];
  final List<Node> _raised = [];

  /// Loads the model. Throws on a phone or browser that cannot draw it.
  static Future<MouthModel> load() async {
    await Scene.initializeStaticResources();
    final source = await loadScene('assets/models/mouth.glb');
    final teeth = await loadScene('assets/models/teeth.glb');
    final model = MouthModel._(newExamScene(), await FmatMaterial.load(_mouthDefinition));
    for (final name in MouthRegions.nodes) {
      final geometry = geometryOf(source, name);
      final node = Node(name: name, mesh: Mesh(geometry, model._material));
      if (name.startsWith('rest')) model._rest.add(node);
      if (name.startsWith('raised')) model._raised.add(node);
      model.scene.add(node);
    }
    await model._addTeeth(teeth);
    model.show(area: null, findings: const {});
    return model;
  }

  Future<void> _addTeeth(Node source) async {
    final material = await loadToothMaterial();
    // The lower jaw hangs open, 20 degrees round its joint.
    final closed = Node()..position = vm.Vector3(0, -.9, 7.5);
    final jaw = Node()
      ..position = vm.Vector3(0, .9, -7.5)
      ..rotation = vm.Quaternion.axisAngle(vm.Vector3(1, 0, 0), math.pi / 9)
      ..add(closed);
    scene.add(jaw);
    for (final tooth in Fdi.quadrants(Dentition.permanent).expand((q) => q)) {
      final node = Node(
        name: 'tooth',
        mesh: Mesh(geometryOf(source, 't${ToothPoints.meshKey(tooth)}'), material),
      )..scale = vm.Vector3(ToothPoints.isMirrored(tooth) ? -1 : 1, 1, 1);
      if (ToothPoints.isUpper(tooth)) {
        scene.add(node);
      } else {
        closed.add(node);
      }
    }
  }

  /// Colours [area], the one on the page, and the areas with [findings].
  void show({required MouthArea? area, required Set<MouthArea> findings}) {
    final lifted = area == MouthArea.floor;
    for (final node in _rest) {
      node.visible = !lifted;
      // The tongue is pressed down to see the throat, as in an examination.
      if (!node.name.endsWith('-16')) {
        final pressed = area == MouthArea.throat;
        node
          ..position = vm.Vector3(0, 0, pressed ? -.4 : 0)
          ..rotation = vm.Quaternion.axisAngle(vm.Vector3(1, 0, 0), pressed ? -.2 : 0);
      }
    }
    for (final node in _raised) {
      node.visible = lifted;
    }
    final states = MouthRegions.states(area: area, findings: findings);
    for (var first = 1; first < 17; first += 4) {
      _material.parameters.setVec4(
        'state_$first',
        vm.Vector4(states[first - 1], states[first], states[first + 1], states[first + 2]),
      );
    }
  }

  /// The area that [ray] touches. Teeth are in front of nothing: a finger goes through them.
  MouthArea? areaAt(vm.Ray ray) {
    final hit = scene.raycast(ray, where: (node) => node.name.contains('-'));
    return hit == null ? null : MouthRegions.areaOf(hit.node.name);
  }
}

/// How each area is best seen.
OrbitPose mouthPose(MouthArea? area) {
  OrbitPose at(double yaw, double pitch, double distance, (double, double, double) middle) =>
      OrbitPose(
        yaw: yaw * vm.degrees2Radians,
        pitch: pitch * vm.degrees2Radians,
        distance: distance,
        // A quarter of the way to the area, so that the mouth around it stays in view.
        target: (middle.$1 * .25, -1.75 + (middle.$2 + 1.75) * .25, middle.$3 * .25),
      );
  return switch (area) {
    MouthArea.lips => at(0, 0, 17.5, (0, -1.6, 2.9)),
    MouthArea.cheeks => at(34, 0, 17, (-2.8, -1.6, -1)),
    MouthArea.gums => at(0, 0, 16.5, (0, -1.6, 1)),
    MouthArea.hardPalate => at(0, -36, 16.5, (0, .9, -.3)),
    MouthArea.softPalate => at(0, -8, 15, (0, -.2, -3.9)),
    MouthArea.tongue => at(0, 14, 15.5, (0, -2, -3)),
    MouthArea.floor => at(0, 36, 15.5, (0, -3.4, -2.8)),
    MouthArea.throat => at(0, 5, 13, (0, -1.3, -6)),
    MouthArea.other || MouthArea.unknown || null => at(0, 0, 19, (0, -1.75, 0)),
  };
}
