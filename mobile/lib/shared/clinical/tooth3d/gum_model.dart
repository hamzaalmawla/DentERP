import 'dart:math' as math;

import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

import 'exam_scene.dart';
import 'orbit_view.dart';
import 'tooth_points.dart';

/// One tooth in its gum, covered by as much plaque and calculus as its scores say.
class GumModel {
  GumModel._(this.scene, this._source, this._material);

  final Scene scene;
  final Node _source;
  final FmatMaterial _material;
  final _gum = newGumMaterial();
  final Map<int, Node> _teeth = {};

  /// Loads the model. Throws on a phone or browser that cannot draw it.
  static Future<GumModel> load() async {
    await Scene.initializeStaticResources();
    final source = await loadScene('assets/models/teeth.glb');
    return GumModel._(newExamScene(), source, await loadToothMaterial());
  }

  /// Shows [tooth]. [plaque] and [calculus] go from 0, none, to 1, the whole crown.
  void show(int tooth, {required double plaque, required double calculus}) {
    _teeth.putIfAbsent(tooth, () {
      final node = _build(tooth);
      scene.add(node);
      return node;
    });
    for (final MapEntry(key: other, value: node) in _teeth.entries) {
      node.visible = other == tooth;
    }
    _material.parameters.setVec4('extra_state', vm.Vector4(0, plaque, calculus, 0));
  }

  Node _build(int tooth) {
    final key = ToothPoints.meshKey(tooth);
    final root = Node(name: '$tooth')
      ..scale = vm.Vector3(ToothPoints.isMirrored(tooth) ? -1 : 1, 1, 1)
      ..add(Node(name: 'crown', mesh: Mesh(geometryOf(_source, 't$key'), _material)));
    // The model has the gum of the six teeth of the form; another tooth shows without it.
    if (_source.getChildByName('b$key') != null) {
      root.add(Node(name: 'gum', mesh: Mesh(geometryOf(_source, 'b$key'), _gum)));
    }
    return root;
  }
}

/// [tooth] from the surface that is scored: the cheek's side, or the tongue's.
OrbitPose gumPose(int tooth, {required bool lingual}) {
  final points = ToothPoints.of(tooth);
  final upper = ToothPoints.isUpper(tooth);
  final side = ToothPoints.isMirrored(tooth) ? -1 : 1;
  final x = side * points.centre[0];
  final z = points.centre[2];
  return OrbitPose(
    yaw: math.atan2(x, math.max(0, z - .2) * .9) + (lingual ? math.pi : 0),
    pitch: upper ? -.12 : .28,
    distance: tooth % 10 > 1 ? 3.7 : 3.4,
    target: (x, points.margin + (upper ? -.25 : .25), z),
    narrow: .6,
    turn: math.pi,
    tilt: 1,
  );
}
