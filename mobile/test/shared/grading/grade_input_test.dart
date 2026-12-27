import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/grading/grading.dart';

import '../widgets/harness.dart';
import 'grading_fixtures.dart';

/// Holds the grade the way a ViewModel would, so the input is rebuilt on change.
class _Host extends StatefulWidget {
  const _Host({required this.scheme, this.initial, this.readOnly = false});

  final GradingScheme scheme;
  final Grade? initial;
  final bool readOnly;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late Grade? grade = widget.initial;
  int changes = 0;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: GradeInput(
      scheme: widget.scheme,
      grade: grade,
      onChanged: widget.readOnly
          ? null
          : (g) => setState(() {
              grade = g;
              changes++;
            }),
    ),
  );
}

_HostState _host(WidgetTester tester) =>
    tester.state<_HostState>(find.byType(_Host));

Future<void> _type(WidgetTester tester, String keys) async {
  for (final key in keys.split('')) {
    final name = switch (key) {
      '.' => 'dot',
      '<' => 'backspace',
      _ => key,
    };
    await tester.tap(find.byKey(ValueKey('grade-key-$name')));
    await tester.pump();
  }
}

String _shown(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('grade-value'))).data!;

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(GradeInput)));

void main() {
  group('numeric scheme: number pad', () {
    testWidgets('a grade inside the range is given to the caller', (
      tester,
    ) async {
      await tester.pumpWidget(harness(const _Host(scheme: numeric0to10)));
      final l10n = _l10n(tester);
      expect(find.text(l10n.gradingRange('0', '10')), findsOneWidget);

      await _type(tester, '7.5');
      expect(_shown(tester), '7.5');
      expect(_host(tester).grade, const Grade.numeric('7.5'));
      expect(find.text(l10n.gradingOutOfRange), findsNothing);
    });

    testWidgets('a number outside the range is shown with an error and '
        'gives no grade', (tester) async {
      await tester.pumpWidget(harness(const _Host(scheme: numeric0to10)));
      final l10n = _l10n(tester);

      await _type(tester, '12');
      expect(_shown(tester), '12');
      expect(_host(tester).grade, isNull);
      expect(find.text(l10n.gradingOutOfRange), findsOneWidget);

      await _type(tester, '<');
      expect(_shown(tester), '1');
      expect(_host(tester).grade, const Grade.numeric('1'));
      expect(find.text(l10n.gradingOutOfRange), findsNothing);
    });

    testWidgets('the pad keeps four digits and two decimals', (tester) async {
      const wide = GradingScheme(id: 5, type: GradingType.numeric);
      await tester.pumpWidget(harness(const _Host(scheme: wide)));
      await _type(tester, '12345');
      expect(_shown(tester), '1234');
      await _type(tester, '.999');
      expect(_shown(tester), '1234.99');
      expect(_host(tester).grade, const Grade.numeric('1234.99'));
    });

    testWidgets('test_nfr08_a_common_grade_takes_one_tap', (tester) async {
      await tester.pumpWidget(harness(const _Host(scheme: numeric0to100)));

      final quick = find.byKey(const ValueKey('grade-quick-85'));
      await tester.ensureVisible(quick);
      expect(tester.getSize(quick).height, greaterThanOrEqualTo(48));
      await tester.tap(quick);
      await tester.pumpAndSettle();

      expect(_host(tester).grade, const Grade.numeric('85'));
      expect(tester.widget<ChoiceChip>(quick).selected, isTrue);

      // The pad still changes it.
      await tester.tap(find.byKey(const ValueKey('grade-key-backspace')));
      await tester.pumpAndSettle();
      expect(_host(tester).grade, const Grade.numeric('8'));
      expect(tester.widget<ChoiceChip>(quick).selected, isFalse);
    });

    testWidgets('clear empties the grade', (tester) async {
      await tester.pumpWidget(
        harness(const _Host(scheme: numeric0to10, initial: Grade.numeric('8'))),
      );
      expect(_shown(tester), '8');
      await tester.tap(find.byKey(const ValueKey('grade-key-clear')));
      await tester.pump();
      expect(_host(tester).grade, isNull);
    });

    testWidgets('the keys keep phone order in Arabic and are big enough', (
      tester,
    ) async {
      await tester.pumpWidget(harness(const _Host(scheme: numeric0to10)));
      final one = tester.getCenter(find.byKey(const ValueKey('grade-key-1')));
      final three = tester.getCenter(find.byKey(const ValueKey('grade-key-3')));
      expect(one.dx, lessThan(three.dx));
      final size = tester.getSize(find.byKey(const ValueKey('grade-key-5')));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, greaterThanOrEqualTo(48));
    });
  });

  group('code scheme: chips', () {
    testWidgets('one code is chosen at a time', (tester) async {
      await tester.pumpWidget(harness(const _Host(scheme: letterCodes)));
      for (final code in letterCodes.codes) {
        expect(find.byKey(ValueKey('grade-code-$code')), findsOneWidget);
      }

      await tester.tap(find.byKey(const ValueKey('grade-code-B')));
      await tester.pump();
      expect(_host(tester).grade, const Grade.code('B'));

      await tester.tap(find.byKey(const ValueKey('grade-code-D')));
      await tester.pump();
      expect(_host(tester).grade, const Grade.code('D'));
      final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip));
      expect(chips.where((c) => c.selected).length, 1);
    });

    testWidgets('tapping the chosen code clears it', (tester) async {
      await tester.pumpWidget(
        harness(const _Host(scheme: letterCodes, initial: Grade.code('a'))),
      );
      final chip = tester.widget<ChoiceChip>(
        find.byKey(const ValueKey('grade-code-A')),
      );
      expect(chip.selected, isTrue);
      await tester.tap(find.byKey(const ValueKey('grade-code-A')));
      await tester.pump();
      expect(_host(tester).grade, isNull);
    });

    testWidgets('a scheme with no codes says so', (tester) async {
      const empty = GradingScheme(id: 6, type: GradingType.code);
      await tester.pumpWidget(harness(const _Host(scheme: empty)));
      expect(find.text(_l10n(tester).gradingNoCodes), findsOneWidget);
    });
  });

  group('pass / fail scheme: toggle', () {
    testWidgets('pass and fail are chosen and switched', (tester) async {
      await tester.pumpWidget(harness(const _Host(scheme: passFail)));
      final l10n = _l10n(tester);

      await tester.tap(find.text(l10n.gradingPass));
      await tester.pump();
      expect(_host(tester).grade, Grade.pass);

      await tester.tap(find.text(l10n.gradingFail));
      await tester.pump();
      expect(_host(tester).grade, Grade.fail);
    });

    testWidgets('the labels are in English too', (tester) async {
      await tester.pumpWidget(
        harness(const _Host(scheme: passFail), locale: const Locale('en')),
      );
      expect(find.text('Pass'), findsOneWidget);
      expect(find.text('Fail'), findsOneWidget);
    });
  });

  testWidgets('without onChanged a code is shown and cannot change', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        const _Host(
          scheme: letterCodes,
          initial: Grade.code('C'),
          readOnly: true,
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('grade-code-A')));
    await tester.pump();
    expect(_host(tester).changes, 0);
    expect(_host(tester).grade, const Grade.code('C'));
  });

  testWidgets('without onChanged a number is shown with no pad', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        const _Host(
          scheme: numeric0to10,
          initial: Grade.numeric('6'),
          readOnly: true,
        ),
      ),
    );
    expect(_shown(tester), '6');
    expect(find.byKey(const ValueKey('grade-key-1')), findsNothing);
    expect(find.byKey(const ValueKey('grade-key-clear')), findsNothing);
  });

  testWidgets('a scheme of an unknown type shows a message, no input', (
    tester,
  ) async {
    const unknown = GradingScheme(id: 7, type: GradingType.unknown);
    await tester.pumpWidget(harness(const _Host(scheme: unknown)));
    expect(find.text(_l10n(tester).gradingUnknownScheme), findsOneWidget);
    expect(find.byKey(const ValueKey('grade-key-1')), findsNothing);
  });

  for (final (locale, direction) in locales) {
    testWidgets('renders in ${locale.languageCode} ($direction)', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(const _Host(scheme: numeric0to10), locale: locale),
      );
      expect(
        Directionality.of(tester.element(find.byType(GradeInput))),
        direction,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
