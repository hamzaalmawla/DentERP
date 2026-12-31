import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/clinical/clinical.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';

import '../widgets/harness.dart';
import 'clinical_fixtures.dart';

/// Holds the findings the way a ViewModel would, so the chart is rebuilt on change.
class _Host extends StatefulWidget {
  const _Host({this.initial = const [], this.readOnly = false});

  final List<ToothFinding> initial;
  final bool readOnly;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late List<ToothFinding> findings = widget.initial;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: DentalChart(
      codes: toothCodes,
      findings: findings,
      onChanged: widget.readOnly ? null : (f) => setState(() => findings = f),
    ),
  );
}

List<ToothFinding> _findings(WidgetTester tester) =>
    tester.state<_HostState>(find.byType(_Host)).findings;

Finder _tooth(int n) => find.byKey(ValueKey('tooth-$n'));

Finder _code(int id) => find.byKey(ValueKey('tooth-code-$id'));

/// The teeth on screen in reading order: top to bottom, then left to right.
List<int> _visualOrder(WidgetTester tester, Iterable<int> teeth) {
  final centers = {for (final t in teeth) t: tester.getCenter(_tooth(t))};
  final sorted = teeth.toList()
    ..sort((a, b) {
      final dy = centers[a]!.dy.round().compareTo(centers[b]!.dy.round());
      return dy != 0 ? dy : centers[a]!.dx.compareTo(centers[b]!.dx);
    });
  return sorted;
}

void main() {
  const sizes = <(String, Size)>[
    ('phone', Size(360, 800)),
    ('tablet', Size(900, 800)),
  ];

  for (final (locale, direction) in locales) {
    group('${locale.languageCode} (${direction.name})', () {
      late AppLocalizations l10n;
      setUp(() => l10n = lookupAppLocalizations(locale));

      Future<void> pump(
        WidgetTester tester,
        Widget child, {
        Size size = const Size(360, 800),
      }) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(harness(child, locale: locale));
        await tester.pump();
      }

      for (final (name, size) in sizes) {
        testWidgets('permanent teeth are in FDI order on a $name', (
          tester,
        ) async {
          await pump(tester, const _Host(), size: size);
          expect(
            Directionality.of(tester.element(find.byType(DentalChart))),
            direction,
          );
          final expected = Fdi.quadrants(Dentition.permanent)
              .expand((q) => q)
              .toList();
          expect(_visualOrder(tester, expected), expected);
          // Upper right (18) sits on the viewer's left, as on the paper chart,
          // in both reading directions.
          expect(
            tester.getCenter(_tooth(18)).dx,
            lessThan(tester.getCenter(_tooth(11)).dx),
          );
          expect(
            tester.getCenter(_tooth(21)).dx,
            lessThan(tester.getCenter(_tooth(28)).dx),
          );
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('primary teeth are shown in FDI order after the toggle', (
        tester,
      ) async {
        await pump(tester, const _Host());
        expect(_tooth(55), findsNothing);
        await tester.tap(find.text(l10n.clinicalDentitionPrimary));
        await tester.pumpAndSettle();
        expect(_tooth(18), findsNothing);
        final expected = Fdi.quadrants(Dentition.primary)
            .expand((q) => q)
            .toList();
        expect(_visualOrder(tester, expected), expected);
      });

      testWidgets('tapping a tooth opens its codes; several codes per tooth', (
        tester,
      ) async {
        await pump(tester, const _Host());
        await tester.tap(_tooth(16));
        await tester.pumpAndSettle();
        expect(find.text(l10n.toothName(16)), findsOneWidget);
        for (final code in toothCodes) {
          expect(
            find.descendant(
              of: find.byType(ToothCodeGrid),
              matching: find.text(code.meaning),
            ),
            findsOneWidget,
          );
        }

        await tester.tap(_code(1));
        await tester.pumpAndSettle();
        await tester.tap(_code(2));
        await tester.pumpAndSettle();
        expect(_findings(tester), [
          const ToothFinding(tooth: 16, codeId: 1),
          const ToothFinding(tooth: 16, codeId: 2),
        ]);
        final grid = tester.widget<ToothCodeGrid>(find.byType(ToothCodeGrid));
        expect(grid.selected, {1, 2});

        // Tapping a chosen code again removes only that code.
        await tester.tap(_code(1));
        await tester.pumpAndSettle();
        expect(_findings(tester), [const ToothFinding(tooth: 16, codeId: 2)]);

        await tester.tap(find.text(l10n.clinicalDone));
        await tester.pumpAndSettle();
        expect(find.byType(ToothCodeGrid), findsNothing);
        // The tooth now shows the letter of its code.
        expect(
          find.descendant(of: _tooth(16), matching: find.text('F')),
          findsOneWidget,
        );
      });

      testWidgets('primary teeth take codes too', (tester) async {
        await pump(tester, const _Host());
        await tester.tap(find.text(l10n.clinicalDentitionPrimary));
        await tester.pumpAndSettle();
        await tester.tap(_tooth(54));
        await tester.pumpAndSettle();
        await tester.tap(_code(3));
        await tester.pumpAndSettle();
        expect(_findings(tester), [const ToothFinding(tooth: 54, codeId: 3)]);
      });

      testWidgets('opens on primary teeth when only primary teeth have codes', (
        tester,
      ) async {
        await pump(
          tester,
          const _Host(initial: [ToothFinding(tooth: 75, codeId: 1)]),
        );
        expect(_tooth(75), findsOneWidget);
        expect(
          find.descendant(of: _tooth(75), matching: find.text('C')),
          findsOneWidget,
        );
      });

      testWidgets('read-only mode shows codes and opens no sheet', (
        tester,
      ) async {
        await pump(
          tester,
          const _Host(
            readOnly: true,
            initial: [
              ToothFinding(tooth: 36, codeId: 1),
              ToothFinding(tooth: 36, codeId: 3),
            ],
          ),
        );
        expect(
          find.descendant(of: _tooth(36), matching: find.text('C')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: _tooth(36), matching: find.text('M')),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(l10n.clinicalToothCodesLabel(36, 'C, M')),
          findsOneWidget,
        );
        await tester.tap(_tooth(36));
        await tester.pumpAndSettle();
        expect(find.byType(ToothCodeGrid), findsNothing);
        expect(_findings(tester), hasLength(2));
        // The legend explains every letter.
        expect(find.text(l10n.clinicalCodesLegend), findsOneWidget);
        expect(find.text('نخر'), findsOneWidget);
      });
    });
  }

  test('a tooth is named in words, in the gender Arabic needs', () {
    final ar = lookupAppLocalizations(const Locale('ar'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(ar.toothName(46), 'الرحى الأولى السفلية اليمنى');
    expect(ar.toothName(23), 'الناب العلوي الأيسر');
    expect(ar.toothName(34), 'الضاحك الأول السفلي الأيسر');
    expect(ar.toothName(54), 'الرحى الأولى اللبنية العلوية اليمنى');
    expect(en.toothName(46), 'Lower right first molar');
    expect(en.toothName(71), 'Lower left primary central incisor');
  });

  test('tooth code colours come from the lookup hex value', () {
    expect(toothCodeColor('#D32F2F'), const Color(0xFFD32F2F));
    expect(toothCodeColor('1976d2'), const Color(0xFF1976D2));
    expect(toothCodeColor('#80D32F2F'), const Color(0x80D32F2F));
    expect(toothCodeColor('not a colour'), toothCodeFallbackColor);
  });
}
