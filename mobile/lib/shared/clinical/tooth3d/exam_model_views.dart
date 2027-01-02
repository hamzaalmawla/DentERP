import 'package:flutter/widgets.dart';

import '../../../l10n/app_localizations.dart';
import '../../models/enums.dart';
import 'gum_model.dart';
import 'mouth_model.dart';
import 'orbit_view.dart';

/// The open mouth, turned to [area]. A tap on another area chooses it.
class MouthModelView extends StatelessWidget {
  const MouthModelView({
    super.key,
    required this.model,
    required this.area,
    required this.findings,
    this.onArea,
  });

  final MouthModel model;
  final MouthArea? area;
  final Set<MouthArea> findings;
  final ValueChanged<MouthArea>? onArea;

  @override
  Widget build(BuildContext context) {
    model.show(area: area, findings: findings);
    return OrbitView(
      scene: model.scene,
      pose: mouthPose(area),
      label: AppLocalizations.of(context).clinicalMouthModelLabel,
      onTap: (ray) {
        if (model.areaAt(ray) case final touched?) onArea?.call(touched);
      },
    );
  }
}

/// One tooth in its gum, with its scores drawn on it.
class GumModelView extends StatelessWidget {
  const GumModelView({
    super.key,
    required this.model,
    required this.tooth,
    required this.lingual,
    required this.plaque,
    required this.calculus,
  });

  final GumModel model;
  final int tooth;
  final bool lingual;
  final double plaque;
  final double calculus;

  @override
  Widget build(BuildContext context) {
    model.show(tooth, plaque: plaque, calculus: calculus);
    return OrbitView(
      // Another tooth is another place: no flight from one to the other.
      key: ValueKey(tooth),
      scene: model.scene,
      pose: gumPose(tooth, lingual: lingual),
      label: AppLocalizations.of(context).clinicalGumModelLabel,
    );
  }
}
