import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/clinical/clinical.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';

import '../widgets/harness.dart';
import 'clinical_fixtures.dart';

class _Host extends StatefulWidget {
  const _Host({this.initial = const [], this.readOnly = false});

  final List<IndexScore> initial;
  final bool readOnly;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late List<IndexScore> scores = widget.initial;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: PeriodontalIndices(
      definitions: defaultIndexDefinitions,
      scores: scores,
      onChanged: widget.readOnly ? null : (s) => setState(() => scores = s),
    ),
  );
}

List<IndexScore> _scores(WidgetTester tester) =>
    tester.state<_HostState>(find.byType(_Host)).scores;

Finder _site(int id) => find.byKey(ValueKey('index-site-$id'));

Finder _segment(int id, String label) =>
    find.descendant(of: _site(id), matching: find.text(label));

void main() {
  for (final (locale, direction) in locales) {
    group('${locale.languageCode} (${direction.name})', () {
      late AppLocalizations l10n;
      setUp(() => l10n = lookupAppLocalizations(locale));

      Future<void> pump(WidgetTester tester, Widget child) async {
        tester.view.physicalSize = const Size(400, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(harness(child, locale: locale));
        await tester.pump();
      }

      testWidgets('shows the six sites of each index with their labels', (
        tester,
      ) async {
        await pump(tester, const _Host());
        expect(
          Directionality.of(tester.element(find.byType(PeriodontalIndices))),
          direction,
        );
        for (final def in defaultIndexDefinitions) {
          expect(_site(def.id), findsOneWidget);
        }
        expect(
          find.text(l10n.clinicalIndexSite(16, l10n.clinicalSurfaceBuccal)),
          findsNWidgets(2),
        );
        expect(
          find.text(l10n.clinicalIndexSite(46, l10n.clinicalSurfaceLingual)),
          findsNWidgets(2),
        );
        expect(
          find.text(l10n.clinicalIndexNotScored(l10n.clinicalIndexCalculus)),
          findsOneWidget,
        );
        expect(
          find.text(l10n.clinicalIndexNotScored(l10n.clinicalIndexPlaque)),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('each site offers only the scores 0–3', (tester) async {
        await pump(tester, const _Host());
        for (final def in defaultIndexDefinitions) {
          for (final label in ['0', '1', '2', '3']) {
            expect(_segment(def.id, label), findsOneWidget);
          }
          expect(_segment(def.id, '4'), findsNothing);
          expect(_segment(def.id, '-1'), findsNothing);
        }
        final buttons = tester.widgetList<SegmentedButton<int>>(
          find.byType(SegmentedButton<int>),
        );
        for (final button in buttons) {
          expect(button.segments.map((s) => s.value), [0, 1, 2, 3]);
          expect(button.multiSelectionEnabled, isFalse);
        }
      });

      testWidgets('the index is computed live as scores are entered', (
        tester,
      ) async {
        await pump(tester, const _Host());
        await tester.tap(_segment(1, '1'));
        await tester.pump();
        expect(_scores(tester), [const IndexScore(definitionId: 1, score: 1)]);
        expect(
          find.text(
            l10n.clinicalIndexValue(l10n.clinicalIndexCalculus, '1.00'),
          ),
          findsOneWidget,
        );

        await tester.tap(_segment(2, '2'));
        await tester.pump();
        expect(
          find.text(
            l10n.clinicalIndexValue(l10n.clinicalIndexCalculus, '1.50'),
          ),
          findsOneWidget,
        );

        // Changing a score replaces it.
        await tester.tap(_segment(2, '3'));
        await tester.pump();
        expect(_scores(tester), [
          const IndexScore(definitionId: 1, score: 1),
          const IndexScore(definitionId: 2, score: 3),
        ]);
        expect(
          find.text(
            l10n.clinicalIndexValue(l10n.clinicalIndexCalculus, '2.00'),
          ),
          findsOneWidget,
        );

        // Plaque is separate.
        await tester.tap(_segment(7, '0'));
        await tester.pump();
        expect(
          find.text(l10n.clinicalIndexValue(l10n.clinicalIndexPlaque, '0.00')),
          findsOneWidget,
        );

        // Tapping the chosen score clears it.
        await tester.tap(_segment(7, '0'));
        await tester.pump();
        expect(
          find.text(l10n.clinicalIndexNotScored(l10n.clinicalIndexPlaque)),
          findsOneWidget,
        );
      });

      testWidgets('read-only mode shows the scores and index, no editing', (
        tester,
      ) async {
        await pump(
          tester,
          const _Host(
            readOnly: true,
            initial: [
              IndexScore(definitionId: 1, score: 3),
              IndexScore(definitionId: 2, score: 0),
            ],
          ),
        );
        expect(
          find.text(
            l10n.clinicalIndexValue(l10n.clinicalIndexCalculus, '1.50'),
          ),
          findsOneWidget,
        );
        final button = tester.widget<SegmentedButton<int>>(
          find.descendant(
            of: _site(1),
            matching: find.byType(SegmentedButton<int>),
          ),
        );
        expect(button.selected, {3});
        expect(button.onSelectionChanged, isNull);
        await tester.tap(_segment(1, '1'));
        await tester.pump();
        expect(_scores(tester), hasLength(2));
      });
    });
  }
}
