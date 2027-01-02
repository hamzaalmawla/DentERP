import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'shared/clinical/clinical.dart';
import 'shared/clinical/tooth3d/tooth_camera.dart';
import 'shared/clinical/tooth3d/tooth_model.dart';
import 'shared/clinical/tooth3d/tooth_points.dart';
import 'shared/clinical/tooth3d/tooth_scene.dart';
import 'shared/models/diagnoses.dart';
import 'shared/models/lookups.dart';

/// Development only: the 3D teeth on their own, without a login or a server, to try
/// them and measure their speed on a phone. `lib/main.dart` does not use it, so it is
/// not in the app. Run with `flutter run --profile -t lib/main_teeth_preview.dart`.
void main() => runApp(const ProviderScope(child: _Preview()));

const _codes = [
  ToothCode(id: 1, letter: 'D', meaning: 'نخر', color: '#C62828'),
  ToothCode(id: 2, letter: 'F', meaning: 'ترميم', color: '#1565C0'),
  ToothCode(id: 3, letter: 'C', meaning: 'تاج', color: '#8A6100'),
  ToothCode(id: 4, letter: 'E', meaning: 'معالج لبياً', color: '#B23C17'),
  ToothCode(id: 5, letter: 'M', meaning: 'مفقود', color: '#4A5568'),
  ToothCode(id: 6, letter: 'N', meaning: 'متموت', color: '#5D4037'),
  ToothCode(id: 7, letter: 'R', meaning: 'جذر متبقٍ', color: '#A05A00'),
  ToothCode(id: 8, letter: 'I', meaning: 'زرعة', color: '#00796B'),
  ToothCode(id: 9, letter: 'U', meaning: 'منطمر', color: '#6A1B9A'),
  ToothCode(id: 10, letter: 'P', meaning: 'لبني', color: '#2E7D32'),
];

final _modelProvider = FutureProvider<ToothModel>((_) => ToothModel.load());

class _Preview extends ConsumerStatefulWidget {
  const _Preview();

  @override
  ConsumerState<_Preview> createState() => _PreviewState();
}

/// Taps the middle of every tooth on each side, turned towards it from the front.
String _checkTaps(ToothModel model) {
  const size = Size(358, 340);
  final wrong = <String>[];
  for (final side in ToothSide.values) {
    model.showSide(side, roots: false);
    for (final tooth in Fdi.quadrants(Dentition.permanent).expand((q) => q)) {
      if (!side.shows(tooth)) continue;
      final centre = ToothPoints.of(tooth).centre;
      final yaw = side != ToothSide.front
          ? 0.0
          : math.atan2(centre[0], math.max(0, centre[2])) *
                (ToothPoints.isMirrored(tooth) ? -.85 : .85);
      final camera = toothCamera(side, yaw, size);
      final at = model.screenPoint(tooth, camera, size);
      final got = at == null ? null : model.toothAt(at, camera, size, side);
      if (got != tooth) wrong.add('${side.name} $tooth got $got');
    }
  }
  model.showSide(ToothSide.front, roots: false);
  return wrong.isEmpty ? 'taps: all correct' : 'taps wrong: $wrong';
}

class _PreviewState extends ConsumerState<_Preview> {
  List<ToothFinding> _findings = const [
    ToothFinding(tooth: 46, codeId: 1),
    ToothFinding(tooth: 36, codeId: 3),
    ToothFinding(tooth: 14, codeId: 5),
    ToothFinding(tooth: 24, codeId: 8),
    ToothFinding(tooth: 21, codeId: 2),
  ];
  final _gaps = <int>[];
  Duration? _last;
  final _speed = ValueNotifier('');

  @override
  void initState() {
    super.initState();
    // Counts while the teeth are turned; nothing is drawn while they are still.
    SchedulerBinding.instance.addPersistentFrameCallback((now) {
      final gap = _last == null ? 0 : (now - _last!).inMicroseconds;
      _last = now;
      if (gap <= 0 || gap > 200000) return;
      _gaps.add(gap);
      if (_gaps.length < 90) return;
      _gaps.sort();
      final mean = _gaps.reduce((a, b) => a + b) / _gaps.length;
      final slow = _gaps[_gaps.length * 95 ~/ 100] / 1000;
      final text = '${(1e6 / mean).round()} fps, p95 ${slow.toStringAsFixed(1)} ms';
      _gaps.clear();
      debugPrint('teeth $text');
      SchedulerBinding.instance.addPostFrameCallback((_) => _speed.value = text);
    });
  }

  @override
  Widget build(BuildContext context) {
    final model = ref.watch(_modelProvider);
    ref.listen(_modelProvider, (_, next) {
      if (next.value case final loaded?) debugPrint(_checkTaps(loaded));
    });
    return MaterialApp(
      locale: const Locale('ar'),
      theme: AppTheme.light(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SafeArea(
          child: model.isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Expanded(
                      child: ToothExam(
                        codes: _codes,
                        findings: _findings,
                        model: toothModelBuilder(model.requireValue),
                        onChanged: (findings) => setState(() => _findings = findings),
                        onSquares: () {},
                        action: FilledButton(onPressed: () {}, child: const Text('التالي')),
                      ),
                    ),
                    ValueListenableBuilder(
                      valueListenable: _speed,
                      builder: (_, speed, _) => Text(speed, textDirection: TextDirection.ltr),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
