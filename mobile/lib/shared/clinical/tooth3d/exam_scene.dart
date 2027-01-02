import 'package:flutter_scene/scene.dart';

/// What the 3D models of the examination share: the light, and the teeth of
/// `assets/models/teeth.glb` with their material.

const _toothSource = FmatSource<FmatFeature>('assets/materials/tooth.fmat');
final _toothDefinition = FmatMaterial.define(_toothSource);

Future<FmatMaterial> loadToothMaterial() => FmatMaterial.load(_toothDefinition);

Scene newExamScene() => Scene()
  ..environmentIntensity = .8
  ..renderQuality.adaptive = true;

/// The mesh [name] of a loaded model.
Geometry geometryOf(Node source, String name) =>
    source.getChildByName(name)!.mesh!.primitives.first.geometry;

PhysicallyBasedMaterial newGumMaterial() => PhysicallyBasedMaterial()
  ..metallicFactor = 0
  ..roughnessFactor = .36;

/// Keeps the light of [scene] over the viewer's left shoulder.
void lightFrom(Scene scene, PerspectiveCamera camera) {
  final back = (camera.position - camera.target).normalized();
  final right = camera.up.cross(back).normalized();
  final from = back * 13 - right * 4 + camera.up * 5;
  scene.directionalLight = (scene.directionalLight ?? DirectionalLight())
    ..intensity = 1.5
    ..direction = -from.normalized();
}
