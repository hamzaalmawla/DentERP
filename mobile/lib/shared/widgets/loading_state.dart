import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// A centred progress indicator for a screen or a section that is loading.
class LoadingState extends StatelessWidget {
  const LoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: AppLocalizations.of(context).widgetsLoading,
        child: const CircularProgressIndicator(),
      ),
    );
  }
}
