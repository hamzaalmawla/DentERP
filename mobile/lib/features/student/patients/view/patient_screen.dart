import 'package:material_ui/material_ui.dart';

import '../../../../shared/models/patients.dart';
import '../../../../shared/widgets/widgets.dart';

/// The frame of every patient screen (US-12): the app bar, then the red alert banner
/// pinned above the [body], so it stays on screen while the body scrolls.
class PatientScreen extends StatelessWidget {
  const PatientScreen({super.key, required this.title, required this.alerts, required this.body});

  final String title;
  final List<MedicalAlert> alerts;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PatientAlertBanner(alerts: alerts),
          Expanded(child: body),
        ],
      ),
    );
  }
}
