import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/features/student/diagnosis/model/wizard_step.dart';
import 'package:spu_dental/shared/models/enums.dart';

import '../../../shared/clinical/clinical_fixtures.dart';
import 'diagnosis_fixtures.dart';
import 'wizard_harness.dart';

/// The pages of the mouth and the gums with their 3D models, which a test machine cannot draw:
/// stand-ins show what the pages ask of them.
void main() {
  late FakeDiagnosisRepository repository;
  late FakeDiagnosisXrays xrays;

  setUp(() {
    repository = FakeDiagnosisRepository();
    xrays = FakeDiagnosisXrays();
  });

  WizardDriver mouth(WidgetTester tester) => WizardDriver(
    tester,
    repository,
    xrays,
    mouthModel: ({required area, required findings, onArea}) => Column(
      children: [
        Text('area ${area?.name} findings ${findings.map((a) => a.name).join(',')}'),
        for (final part in [MouthArea.tongue, MouthArea.gums, MouthArea.throat])
          TextButton(
            key: ValueKey('touch-${part.name}'),
            onPressed: () => onArea!(part),
            child: Text(part.name),
          ),
      ],
    ),
  );

  WizardDriver gums(WidgetTester tester) => WizardDriver(
    tester,
    repository,
    xrays,
    gumModel: ({required tooth, required lingual, required plaque, required calculus}) =>
        Text('tooth $tooth lingual $lingual plaque $plaque calculus $calculus'),
  );

  testWidgets('test_us11_the_mouth_turns_to_the_area_and_marks_the_findings', (tester) async {
    final wizard = mouth(tester);
    await wizard.show(step: WizardStep.softTissue);
    expect(find.text('area tongue findings '), findsOneWidget);

    await wizard.tap('diagnosis.finding');
    expect(find.text('area tongue findings tongue'), findsOneWidget);

    await wizard.tap('diagnosis.site.next');
    expect(find.text('area gums findings tongue'), findsOneWidget);
  });

  testWidgets('test_us11_touching_an_area_opens_it', (tester) async {
    final wizard = mouth(tester);
    await wizard.show(step: WizardStep.softTissue);

    await wizard.tap('touch-gums');
    expect(find.text('area gums findings '), findsOneWidget);

    // The list of this clinic has no throat: nothing to open.
    await wizard.tap('touch-throat');
    expect(find.text('area gums findings '), findsOneWidget);
  });

  testWidgets('test_us11_a_score_covers_its_part_of_the_tooth', (tester) async {
    final wizard = gums(tester);
    await wizard.show(step: WizardStep.indices);
    final first = defaultIndexDefinitions.first;
    final lingual = defaultIndexDefinitions
        .where((d) => d.tooth == first.tooth)
        .every((d) => d.surface == Surface.lingual);
    expect(
      find.text('tooth ${first.tooth} lingual $lingual plaque 0.0 calculus 0.0'),
      findsOneWidget,
    );

    // This one goes from 0 to 2: 1 is half of the crown.
    await wizard.tapIn('index-site-${first.id}', '1');
    final (plaque, calculus) = first.kind == IndexKind.plaque ? (0.5, 0.0) : (0.0, 0.5);
    expect(
      find.text('tooth ${first.tooth} lingual $lingual plaque $plaque calculus $calculus'),
      findsOneWidget,
    );
  });

  testWidgets('a slow 3D load does not hold the student up: the squares are one tap away', (
    tester,
  ) async {
    final wizard = WizardDriver(tester, repository, xrays, toothModel: const AsyncLoading());
    await wizard.show();
    await tester.ensureVisible(byKey('diagnosis.review.chart'));
    await wizard.goToLoading(WizardStep.chart);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(byKey('diagnosis.chart'), findsNothing);

    await tester.tap(byKey('tooth-view-squares'));
    await tester.pumpAndSettle();
    expect(byKey('diagnosis.chart'), findsOneWidget);
  });

  for (final locale in const [Locale('ar'), Locale('en')]) {
    testWidgets('the model pages fit a small phone in ${locale.languageCode}', (tester) async {
      const small = Size(900, 1600);
      final wizard = mouth(tester);
      await wizard.show(step: WizardStep.softTissue, locale: locale, size: small);
      await wizard.tap('diagnosis.finding');
      expect(tester.takeException(), isNull);
    });
  }
}
