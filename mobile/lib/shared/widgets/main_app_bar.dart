import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// The header of a main page (a home, a patient, a case, the login) in the faculty blue.
/// Every other page has the quiet white header of the theme.
AppBar mainAppBar({
  Key? key,
  Widget? title,
  double? toolbarHeight,
  double? titleSpacing,
  List<Widget>? actions,
}) => AppBar(
  key: key,
  title: title,
  toolbarHeight: toolbarHeight,
  titleSpacing: titleSpacing,
  actions: actions,
  backgroundColor: AppColors.primary,
  foregroundColor: AppColors.onPrimary,
  systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
);
