import 'dart:math' as math;

import 'package:flutter/painting.dart' show Offset, Size;
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

import '../fdi.dart';
import 'tooth_camera.dart';
import 'tooth_look.dart';
import 'tooth_points.dart';

const _toothSource = FmatSource<FmatFeature>('assets/materials/tooth.fmat');
final _toothDefinition = FmatMaterial.define(_toothSource);

/// The 32 permanent teeth and both gums as a 3D scene.
///
/// Teeth: University of Dundee, School of Dentistry (CC BY 4.0), simplified. See
/// `assets/models/README.md`.
class ToothModel {
  ToothModel._(this.scene);

  final Scene scene;
  final Map<int, _Tooth> _teeth = {};
  late final Map<bool, Node> _jaws;
  late final List<Node> _gums;
  late final PhysicallyBasedMaterial _solidGum;
  late final PhysicallyBasedMaterial _clearGum;

  /// Loads the model. Throws on a phone or browser that cannot draw it.
  static Future<ToothModel> load() async {
    await Scene.initializeStaticResources();
    final source = await loadScene('assets/models/teeth.glb');
    final model = ToothModel._(Scene());
    await model._build(source);
    return model;
  }

  Future<void> _build(Node source) async {
    scene
      ..environmentIntensity = .8
      ..renderQuality.adaptive = true;
    _solidGum = PhysicallyBasedMaterial()
      ..metallicFactor = 0
      ..roughnessFactor = .36;
    _clearGum = PhysicallyBasedMaterial()
      ..metallicFactor = 0
      ..roughnessFactor = .36
      ..alphaMode = AlphaMode.blend
      ..baseColorFactor = vm.Vector4(1, 1, 1, .3);
    _jaws = {
      true: Node(name: 'upper')..position = vm.Vector3(0, .3, 0),
      false: Node(name: 'lower')..position = vm.Vector3(0, -.55, 0),
    };
    _gums = [
      for (final upper in [true, false])
        Node(
          name: 'gum',
          mesh: Mesh(_geometry(source, upper ? 'gumU' : 'gumL'), _solidGum),
        ),
    ];
    _jaws[true]!.add(_gums[0]);
    _jaws[false]!.add(_gums[1]);

    final screw = _implantScrew();
    final metal = PhysicallyBasedMaterial()
      ..setBaseColor(const Rgba(.67, .7, .73, 1))
      ..metallicFactor = .9
      ..roughnessFactor = .32;
    for (final tooth in Fdi.quadrants(Dentition.permanent).expand((q) => q)) {
      final material = await FmatMaterial.load(_toothDefinition);
      final drawn = _Tooth(
        tooth,
        _geometry(source, 't${ToothPoints.meshKey(tooth)}'),
        material,
        Mesh(screw, metal),
      );
      _teeth[tooth] = drawn;
      _jaws[ToothPoints.isUpper(tooth)]!.add(drawn.root);
    }
    _jaws.values.forEach(scene.add);
  }

  static Geometry _geometry(Node source, String name) =>
      source.getChildByName(name)!.mesh!.primitives.first.geometry;

  static Geometry _implantScrew() {
    final profile = [vm.Vector2(0, -1.25), vm.Vector2(.07, -1.22)];
    for (var i = 0; i < 13; i++) {
      final y = -1.18 + i * .085;
      final width = .1 + .075 * math.min(1, i / 7);
      profile.addAll([
        vm.Vector2(width, y),
        vm.Vector2(width + .035, y + .03),
        vm.Vector2(width, y + .06),
      ]);
    }
    profile.addAll([
      vm.Vector2(.2, 0),
      vm.Vector2(.2, .07),
      vm.Vector2(0, .07),
    ]);
    return LatheGeometry(profile, segments: 20);
  }

  /// Draws [tooth] as [look], outlined when [selected].
  void setTooth(int tooth, ToothLook look, {required bool selected}) =>
      _teeth[tooth]?.show(look, selected: selected);

  /// Shows the jaws of [side]; with [roots] the gums are see-through.
  void showSide(ToothSide side, {required bool roots}) {
    _jaws[true]!.visible = side != ToothSide.lower;
    _jaws[false]!.visible = side != ToothSide.upper;
    for (final gum in _gums) {
      gum.mesh!.primitives.first.material = roots ? _clearGum : _solidGum;
    }
  }

  /// Keeps the light over the viewer's left shoulder.
  void lightFrom(PerspectiveCamera camera) {
    final back = (camera.position - camera.target).normalized();
    final right = camera.up.cross(back).normalized();
    final from = back * 13 - right * 4 + camera.up * 5;
    scene.directionalLight = (scene.directionalLight ?? DirectionalLight())
      ..intensity = 1.5
      ..direction = -from.normalized();
  }

  /// Where [tooth] is in a view of [size], or null when it is not in it.
  Offset? screenPoint(int tooth, PerspectiveCamera camera, Size size) {
    final jaw = _jaws[ToothPoints.isUpper(tooth)]!;
    final at = camera.worldToScreen(
      _teeth[tooth]!.crown + jaw.position,
      Size2D(size.width, size.height),
    );
    return at == null ? null : Offset(at.x, at.y);
  }

  /// The tooth at [point]: the one touched, or else the closest within a fingertip.
  int? toothAt(
    Offset point,
    PerspectiveCamera camera,
    Size size,
    ToothSide side,
  ) {
    final hit = scene.raycast(
      camera.screenPointToRay(
        vm.Vector2(point.dx, point.dy),
        Size2D(size.width, size.height),
      ),
      where: (node) => !(node.name == 'gum' && _gumIsClear),
    );
    final touched = hit == null ? null : int.tryParse(hit.node.name);
    if (touched != null) return touched;
    return nearestTooth(point, {
      for (final tooth in _teeth.keys)
        if (side.shows(tooth)) tooth: ?screenPoint(tooth, camera, size),
    });
  }

  bool get _gumIsClear =>
      identical(_gums.first.mesh!.primitives.first.material, _clearGum);
}

/// The tooth of [places] closest to [point], within a fingertip of it.
int? nearestTooth(Offset point, Map<int, Offset> places) {
  int? nearest;
  var best = 24.0;
  for (final MapEntry(key: tooth, value: place) in places.entries) {
    final distance = (place - point).distance;
    if (distance < best) {
      best = distance;
      nearest = tooth;
    }
  }
  return nearest;
}

class _Tooth {
  _Tooth(int tooth, Geometry geometry, this._material, Mesh screw)
    : _points = ToothPoints.of(tooth),
      _upper = ToothPoints.isUpper(tooth),
      _side = ToothPoints.isMirrored(tooth) ? -1 : 1 {
    final position = tooth % 10;
    _body = Node(name: '$tooth', mesh: Mesh(geometry, _material));
    _implant = Node(name: '$tooth', mesh: screw)
      ..position = vm.Vector3(
        _points.centre[0],
        _points.margin,
        _points.centre[2],
      )
      ..visible = false;
    if (_upper) {
      _implant.rotation = vm.Quaternion.axisAngle(vm.Vector3(1, 0, 0), math.pi);
    }
    root = Node(name: 'tooth')
      ..scale = vm.Vector3(_side.toDouble(), 1, 1)
      ..add(_body)
      ..add(_implant);
    final size = position > 5
        ? 1.15
        : position > 3
        ? .95
        : .85;
    _material.parameters
      ..setVec4('front_spot', _vec4(_points.frontSpot, size))
      ..setVec4('top_spot', _vec4(_points.topSpot, 0))
      ..setVec4('axis', _vec4(_points.centre, 0));
  }

  final ToothPoints _points;
  final bool _upper;
  final int _side;
  final FmatMaterial _material;
  late final Node root;
  late final Node _body;
  late final Node _implant;

  static vm.Vector4 _vec4(List<double> v, double w) =>
      vm.Vector4(v[0], v[1], v[2], w);

  /// The middle of the crown, in the jaw.
  vm.Vector3 get crown => vm.Vector3(
    _side * _points.centre[0],
    _points.margin + (_upper ? -.55 : .55),
    _points.centre[2],
  );

  void show(ToothLook look, {required bool selected}) {
    double on(bool value) => value ? 1 : 0;
    _material.parameters
      ..setVec4(
        'surface_state',
        vm.Vector4(
          on(look.decayed),
          on(look.filled),
          on(look.necrotic),
          on(look.crowned),
        ),
      )
      ..setVec4(
        'root_state',
        vm.Vector4(
          on(look.rootOnly),
          on(look.rootTreated),
          on(look.implant),
          on(selected),
        ),
      )
      ..setVec4('extra_state', vm.Vector4(on(look.primary), 0, 0, 0));
    _body.visible = !look.missing;
    _implant.visible = look.implant;

    // A baby tooth is smaller; an impacted one lies on its side inside the jaw.
    final size = look.primary ? .82 : 1.0;
    final centre = vm.Vector3(
      _points.centre[0],
      _points.margin,
      _points.centre[2],
    );
    final turn = look.impacted
        ? vm.Quaternion.axisAngle(vm.Vector3(0, 0, 1), .95)
        : vm.Quaternion.identity();
    _body
      ..scale = vm.Vector3.all(size)
      ..rotation = turn
      ..position =
          centre -
          turn.rotated(centre * size) +
          vm.Vector3(0, look.impacted ? (_upper ? .8 : -.8) : 0, 0);
  }
}
