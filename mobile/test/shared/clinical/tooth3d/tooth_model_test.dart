import 'dart:io';
import 'dart:ui';

import 'package:flutter_scene/scene.dart' show Size2D;
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/shared/clinical/clinical.dart';
import 'package:spu_dental/shared/clinical/tooth3d/tooth_camera.dart';
import 'package:spu_dental/shared/clinical/tooth3d/tooth_look.dart';
import 'package:spu_dental/shared/clinical/tooth3d/tooth_model.dart';
import 'package:spu_dental/shared/clinical/tooth3d/tooth_points.dart';
import 'package:vector_math/vector_math.dart' as vm;

void main() {
  final teeth = Fdi.quadrants(Dentition.permanent).expand((q) => q).toList();

  group('ToothPoints', () {
    test(
      'all 32 permanent teeth have their points and a mesh in the model',
      () {
        final model = File('assets/models/teeth.glb').readAsBytesSync();
        final names = String.fromCharCodes(model.take(40000));
        expect(teeth, hasLength(32));
        for (final tooth in teeth) {
          expect(ToothPoints.of(tooth).centre, hasLength(3));
          expect(names, contains('"t${ToothPoints.meshKey(tooth)}"'));
        }
        expect(names, allOf(contains('"gumU"'), contains('"gumL"')));
      },
    );

    test('the right side is the left side mirrored', () {
      expect(ToothPoints.meshKey(16), ToothPoints.meshKey(26));
      expect(ToothPoints.meshKey(46), ToothPoints.meshKey(36));
      expect([16, 26, 36, 46].map(ToothPoints.isMirrored), [
        true,
        false,
        false,
        true,
      ]);
    });
  });

  group('ToothLook', () {
    test('several codes add up on one tooth', () {
      final look = ToothLook.of(['D', 'E']);
      expect(
        (look.decayed, look.rootTreated, look.filled),
        (true, true, false),
      );
    });

    test('each letter has the meaning of the paper form F1', () {
      expect(ToothLook.of(['E']).rootTreated, isTrue);
      expect(ToothLook.of(['P']).primary, isTrue);
      expect(ToothLook.of(['U']).impacted, isTrue);
      expect(ToothLook.of(['N']).necrotic, isTrue);
    });

    test('a missing tooth has no implant', () {
      expect(ToothLook.of(['M', 'I']).implant, isFalse);
      expect(ToothLook.of(['I']).implant, isTrue);
    });

    test('an unknown letter leaves the tooth as it is', () {
      final look = ToothLook.of(['X']);
      expect([
        look.decayed,
        look.filled,
        look.crowned,
        look.missing,
        look.primary,
      ], everyElement(isFalse));
    });
  });

  group('nearestTooth', () {
    const places = {16: Offset(10, 10), 17: Offset(50, 10)};

    test('takes the closest tooth within a fingertip', () {
      expect(nearestTooth(const Offset(20, 10), places), 16);
      expect(nearestTooth(const Offset(40, 10), places), 17);
    });

    test('takes none when the tap is far from every tooth', () {
      expect(nearestTooth(const Offset(200, 200), places), isNull);
    });
  });

  group('toothCamera', () {
    Offset? place(ToothSide side, int tooth, Size size, [double yaw = 0]) {
      final points = ToothPoints.of(tooth);
      final x = points.centre[0] * (ToothPoints.isMirrored(tooth) ? -1 : 1);
      final at = toothCamera(side, yaw, size).worldToScreen(
        vm.Vector3(x, points.margin, points.centre[2]),
        Size2D(size.width, size.height),
      );
      return at == null ? null : Offset(at.x, at.y);
    }

    for (final size in const [Size(328, 340), Size(382, 340), Size(700, 340)]) {
      test('every tooth of each side is in a view of $size', () {
        for (final side in ToothSide.values) {
          for (final tooth in teeth.where(side.shows)) {
            final at = place(side, tooth, size);
            expect(at, isNotNull);
            expect(
              size.contains(at!),
              isTrue,
              reason: '$side, tooth $tooth: $at',
            );
          }
        }
      });
    }

    test('turning to the side keeps every tooth in the view', () {
      const size = Size(328, 340);
      for (final yaw in [-2.6, -1.57, -.8, .8, 1.57, 2.6]) {
        for (final tooth in teeth) {
          final at = place(ToothSide.front, tooth, size, yaw);
          expect(
            at != null && at.dx > 8 && at.dx < size.width - 8,
            isTrue,
            reason: 'yaw $yaw, tooth $tooth: $at',
          );
        }
      }
    });

    test("the patient's right is on the viewer's left on every side", () {
      const size = Size(382, 340);
      expect(
        place(ToothSide.front, 16, size)!.dx,
        lessThan(place(ToothSide.front, 26, size)!.dx),
      );
      expect(
        place(ToothSide.upper, 16, size)!.dx,
        lessThan(place(ToothSide.upper, 26, size)!.dx),
      );
      expect(
        place(ToothSide.lower, 46, size)!.dx,
        lessThan(place(ToothSide.lower, 36, size)!.dx),
      );
    });
  });
}
