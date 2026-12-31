import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter_scene/scene.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../models/diagnoses.dart';
import '../../models/lookups.dart';
import '../fdi.dart';
import '../tooth_code_chips.dart';
import 'tooth_camera.dart';
import 'tooth_look.dart';
import 'tooth_model.dart';
import 'tooth_points.dart';

/// The permanent teeth in 3D: drag to the side to turn them, tap a tooth to choose
/// it. The page still scrolls with a finger that moves up or down.
class ToothModelView extends StatefulWidget {
  const ToothModelView({
    super.key,
    required this.model,
    required this.codes,
    required this.findings,
    this.selected,
    this.onTooth,
  });

  static const double height = 340;

  final ToothModel model;
  final List<ToothCode> codes;
  final List<ToothFinding> findings;
  final int? selected;
  final ValueChanged<int>? onTooth;

  @override
  State<ToothModelView> createState() => _ToothModelViewState();
}

class _ToothModelViewState extends State<ToothModelView> {
  final _frames = SceneViewController();
  ToothSide _side = ToothSide.front;

  /// How far the model is turned. Only the model listens: turning it never
  /// rebuilds or repaints the rest of the page.
  final _yaw = ValueNotifier<double>(0);
  bool _roots = false;

  /// The model is on the screen: the badges wait for it.
  bool _drawn = false;

  @override
  void initState() {
    super.initState();
    _apply();
  }

  @override
  void dispose() {
    _yaw.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ToothModelView old) {
    super.didUpdateWidget(old);
    _apply();
  }

  /// Puts the findings on the model and draws it once.
  void _apply() {
    widget.model.showSide(_side, roots: _roots);
    for (final tooth in Fdi.quadrants(Dentition.permanent).expand((q) => q)) {
      widget.model.setTooth(
        tooth,
        ToothLook.of(_codesOf(tooth).map((code) => code.letter)),
        selected: tooth == widget.selected,
      );
    }
    _frames.requestFrame();
  }

  List<ToothCode> _codesOf(int tooth) {
    final chosen = codesOfTooth(widget.findings, tooth);
    return [
      for (final code in widget.codes)
        if (chosen.contains(code.id)) code,
    ];
  }

  void _show(ToothSide side) => setState(() {
    _side = side;
    _yaw.value = side.yaw;
    _apply();
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: ToothModelView.height,
          child: RepaintBoundary(child: _model(context)),
        ),
        const SizedBox(height: AppSpacing.sm),
        Center(
          child: SegmentedButton<ToothSide>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ToothSide.front,
                label: Text(l10n.clinicalToothSideFront),
              ),
              ButtonSegment(
                value: ToothSide.upper,
                label: Text(l10n.clinicalToothSideUpper),
              ),
              ButtonSegment(
                value: ToothSide.lower,
                label: Text(l10n.clinicalToothSideLower),
              ),
            ],
            selected: {_side},
            onSelectionChanged: (s) => _show(s.first),
          ),
        ),
        Center(
          child: FilterChip(
            key: const ValueKey('tooth-roots'),
            label: Text(l10n.clinicalToothRoots),
            selected: _roots,
            onSelected: (on) => setState(() {
              _roots = on;
              _apply();
            }),
          ),
        ),
        Text(
          l10n.clinicalToothCredit,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _model(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      return Semantics(
        label: AppLocalizations.of(context).clinicalToothModelLabel,
        child: GestureDetector(
          dragStartBehavior: DragStartBehavior.down,
          onHorizontalDragUpdate: (drag) =>
              _yaw.value = (_yaw.value - drag.delta.dx * .0085).clamp(
                -_side.turn,
                _side.turn,
              ),
          onTapUp: widget.onTooth == null
              ? null
              : (tap) {
                  final tooth = widget.model.toothAt(
                    tap.localPosition,
                    toothCamera(_side, _yaw.value, size),
                    size,
                    _side,
                  );
                  if (tooth != null) widget.onTooth!(tooth);
                },
          // Clinical layout, not reading order: the patient's right stays on the left.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.md),
              child: ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                child: ValueListenableBuilder(
                  valueListenable: _yaw,
                  builder: (context, yaw, _) {
                    final camera = toothCamera(_side, yaw, size);
                    widget.model.lightFrom(camera);
                    return Stack(
                      children: [
                        Positioned.fill(
                          child: SceneView(
                            widget.model.scene,
                            camera: camera,
                            controller: _frames,
                            // Sharper than this costs a phone more than an eye can see.
                            pixelRatio: math.min(
                              MediaQuery.devicePixelRatioOf(context),
                              2,
                            ),
                            renderMode: SceneRenderMode.onDemand,
                            settleFrames: 2,
                            warmUp: true,
                            loadingBuilder: (_, _) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            onTick: (_, _) {
                              if (_drawn) return;
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) setState(() => _drawn = true);
                              });
                            },
                          ),
                        ),
                        if (_drawn) ..._badges(camera, size),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  /// The letters of each tooth with findings, beside its biting edge.
  Iterable<Widget> _badges(PerspectiveCamera camera, Size size) sync* {
    for (final tooth in Fdi.quadrants(Dentition.permanent).expand((q) => q)) {
      final codes = _codesOf(tooth);
      if (codes.isEmpty || !_side.shows(tooth)) continue;
      final at = widget.model.screenPoint(tooth, camera, size);
      if (at == null) continue;
      yield Positioned(
        left: at.dx,
        top: _side != ToothSide.front
            ? at.dy
            : ToothPoints.isUpper(tooth)
            ? at.dy + 18
            : at.dy - 18,
        child: FractionalTranslation(
          translation: const Offset(-.5, -.5),
          child: IgnorePointer(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final code in codes) ToothCodeBadge(code: code, size: 16),
              ],
            ),
          ),
        ),
      );
    }
  }
}
