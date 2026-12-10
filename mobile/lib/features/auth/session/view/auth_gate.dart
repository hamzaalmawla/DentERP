import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/widgets.dart';
import '../../login/view/login_view.dart';
import '../../password/view/change_password_view.dart';
import '../model/auth_session.dart';
import '../viewmodel/auth_session_controller.dart';
import 'signed_in_view.dart';

/// Shows the screen of the login state. The role router (P2.2b) replaces it.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(authSessionProvider)) {
      AuthRestoring() => const Scaffold(body: LoadingState()),
      AuthLoggedOut() => const LoginView(),
      AuthPasswordChangeRequired() => const ChangePasswordView(),
      AuthLoggedIn(:final roles) => SignedInView(roles: roles),
    };
  }
}
