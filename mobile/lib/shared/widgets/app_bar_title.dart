import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// A header that says whose screen this is: a [title], such as the patient's name, over a
/// line of [subtitle].
class AppBarTitle extends StatelessWidget {
  const AppBarTitle({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      // Over the pages at the bottom of the bar.
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm + AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodyMedium?.copyWith(color: AppColors.onPrimary, height: 1.3),
          ),
        ],
      ),
    );
  }
}
