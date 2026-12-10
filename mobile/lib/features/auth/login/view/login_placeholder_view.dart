import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Empty login screen shown until P2.2 builds the login form.
class LoginPlaceholderView extends StatelessWidget {
  const LoginPlaceholderView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.loginPlaceholderTitle)),
      body: const SizedBox.expand(),
    );
  }
}
