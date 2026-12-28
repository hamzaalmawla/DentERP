import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// Why a supervisor returned something, in the seal's crimson, with an optional [title].
class SupervisorNote extends StatelessWidget {
  const SupervisorNote({super.key, this.title, required this.text});

  final String? title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.sm + AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.errorTint,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title case final title?)
            Text(title, style: theme.titleSmall?.copyWith(color: AppColors.crimson)),
          Text(text, style: theme.bodyLarge?.copyWith(color: AppColors.crimson)),
        ],
      ),
    );
  }
}
