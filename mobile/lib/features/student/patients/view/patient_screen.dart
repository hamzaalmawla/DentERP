import 'package:material_ui/material_ui.dart';

import '../../../../shared/models/patients.dart';
import '../../../../shared/widgets/widgets.dart';

/// The frame of every patient screen (US-12): the app bar, then the red alert banner
/// pinned above the [body], so it stays on screen while the body scrolls.
class PatientScreen extends StatelessWidget {
  const PatientScreen({
    super.key,
    required this.title,
    this.subtitle,
    this.main = false,
    required this.alerts,
    required this.body,
    this.action,
  });

  final String title;
  final String? subtitle;

  /// The patient's own page has the blue header of a main page.
  final bool main;
  final List<MedicalAlert> alerts;
  final Widget body;

  /// The main button, at the bottom.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    final name = subtitle == null ? Text(title) : AppBarTitle(title: title, subtitle: subtitle);
    return Scaffold(
      appBar: main ? mainAppBar(title: name) : AppBar(title: name),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PatientAlertBanner(alerts: alerts),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: action == null ? null : BottomActionBar(children: [action!]),
    );
  }
}
