import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The 3D engine is about a quarter of the app's own code. One plain import of it anywhere
/// puts it back in front of the login of the web app.
void main() {
  const engine = {
    'tooth_scene.dart',
    'tooth_model.dart',
    'tooth_model_view.dart',
    'tooth_camera.dart',
    'exam_model_views.dart',
    'exam_scene.dart',
    'gum_model.dart',
    'mouth_model.dart',
    'orbit_view.dart',
  };

  test('test_nfr01_the_3d_engine_is_only_reached_by_a_deferred_import', () {
    final import = RegExp(r'''^(?:import|export)\s+['"]([^'"]+)['"]([^;]*);''', multiLine: true);
    final deferred = <String>[];
    final plain = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = file.path.replaceAll(r'\', '/');
      if (!path.endsWith('.dart') || path == 'lib/main_teeth_preview.dart') continue;
      if (engine.contains(path.split('/').last)) continue;
      for (final match in import.allMatches(file.readAsStringSync())) {
        final target = match[1]!;
        if (!target.startsWith('package:flutter_scene/') &&
            !engine.contains(target.split('/').last)) {
          continue;
        }
        (match[2]!.contains('deferred as') ? deferred : plain).add('$path: $target');
      }
    }
    expect(plain, isEmpty);
    expect(deferred, ['lib/shared/clinical/tooth3d/tooth_model_provider.dart: tooth_scene.dart']);
  });
}
