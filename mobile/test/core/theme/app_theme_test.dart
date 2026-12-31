import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/theme/app_theme.dart';
import 'package:spu_dental/core/theme/app_tokens.dart';
import 'package:spu_dental/shared/widgets/widgets.dart';

void main() {
  final theme = AppTheme.light();
  const minSize = AppSpacing.minTouchTarget;

  test('the minimum touch target is 48 logical pixels', () {
    expect(minSize, greaterThanOrEqualTo(48));
    expect(theme.materialTapTargetSize, MaterialTapTargetSize.padded);
  });

  test('every button theme has a minimum size of at least 48 x 48', () {
    final styles = <String, ButtonStyle?>{
      'filled': theme.filledButtonTheme.style,
      'elevated': theme.elevatedButtonTheme.style,
      'outlined': theme.outlinedButtonTheme.style,
      'text': theme.textButtonTheme.style,
      'icon': theme.iconButtonTheme.style,
    };
    for (final entry in styles.entries) {
      final size = entry.value?.minimumSize?.resolve(<WidgetState>{});
      expect(size, isNotNull, reason: '${entry.key} button has no minimum size');
      expect(size!.width, greaterThanOrEqualTo(minSize), reason: entry.key);
      expect(size.height, greaterThanOrEqualTo(minSize), reason: entry.key);
    }
  });

  test('the theme uses the colour and font tokens', () {
    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.colorScheme.error, AppColors.error);
    expect(theme.textTheme.bodyLarge?.fontSize, AppTypography.bodySize);
    expect(theme.textTheme.bodyLarge?.fontFamily, AppTypography.fontFamily);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
  });

  test('text is readable on every colour of the design', () {
    double contrast(Color a, Color b) {
      final light = [a.computeLuminance(), b.computeLuminance()]..sort();
      return (light[1] + .05) / (light[0] + .05);
    }

    const pairs = <(String, Color, Color)>[
      ('header', AppColors.onPrimary, AppColors.primary),
      ('strong blue', AppColors.onSecondary, AppColors.secondary),
      ('error', AppColors.onError, AppColors.error),
      ('text', AppColors.onSurface, AppColors.background),
      ('secondary text', AppColors.outline, AppColors.background),
      ('text on a fill', AppColors.onSurface, AppColors.fill),
      ('secondary text on a fill', AppColors.outline, AppColors.fill),
      ('quiet button', AppColors.secondary, AppColors.fill),
      ('selection', AppColors.secondary, AppColors.tint),
      ('returned', AppColors.crimson, AppColors.errorTint),
      ('error on its tint', AppColors.error, AppColors.errorTint),
      ('success', AppColors.onSuccessTint, AppColors.successTint),
      ('warning', AppColors.onWarningTint, AppColors.warningTint),
      ('neutral', AppColors.onNeutralTint, AppColors.neutralTint),
    ];
    for (final (name, text, background) in pairs) {
      expect(contrast(text, background), greaterThanOrEqualTo(4.5), reason: name);
    }
  });

  testWidgets('a page has a quiet header, a main page the blue one', (tester) async {
    for (final (bar, back, title) in [
      (AppBar(title: const Text('T')), AppColors.surface, AppColors.onSurface),
      (mainAppBar(title: const Text('T')), AppColors.primary, AppColors.onPrimary),
    ]) {
      await tester.pumpWidget(MaterialApp(theme: theme, home: Scaffold(appBar: bar)));
      final material = tester.widget<Material>(
        find.descendant(of: find.byType(AppBar), matching: find.byType(Material)).first,
      );
      expect(material.color, back);
      expect(DefaultTextStyle.of(tester.element(find.text('T'))).style.color, title);
    }
  });

  testWidgets('small buttons are still laid out at 48 x 48 or more', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Column(
            children: [
              TextButton(onPressed: () {}, child: const Text('a')),
              OutlinedButton(onPressed: () {}, child: const Text('b')),
              FilledButton(onPressed: () {}, child: const Text('c')),
              IconButton(onPressed: () {}, icon: const Icon(Icons.close, size: 12)),
            ],
          ),
        ),
      ),
    );

    for (final type in [TextButton, OutlinedButton, FilledButton, IconButton]) {
      final size = tester.getSize(find.byType(type));
      expect(size.width, greaterThanOrEqualTo(minSize), reason: '$type');
      expect(size.height, greaterThanOrEqualTo(minSize), reason: '$type');
    }
  });
}
