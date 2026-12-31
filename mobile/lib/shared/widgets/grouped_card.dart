import 'package:material_ui/material_ui.dart';

/// The rows of one list, straight on the page. [divided] draws a thin line between them,
/// for rows that are read rather than tapped.
class GroupedCard extends StatelessWidget {
  const GroupedCard({super.key, required this.children, this.divided = false});

  final List<Widget> children;
  final bool divided;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (divided && index > 0) const Divider(height: 1, thickness: 1),
          child,
        ],
      ],
    ),
  );
}
