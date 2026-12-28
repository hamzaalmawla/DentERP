import 'package:material_ui/material_ui.dart';

/// One white card holding [children] as rows divided by lines, so a list reads as one
/// thing instead of many boxes.
class GroupedCard extends StatelessWidget {
  const GroupedCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsetsDirectional.zero,
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) const Divider(height: 1, thickness: 1),
          child,
        ],
      ],
    ),
  );
}
