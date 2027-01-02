import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/features/student/diagnosis/model/wizard_step.dart';
import 'package:spu_dental/features/student/diagnosis/view/diagnosis_wizard_view.dart';
import 'package:spu_dental/features/student/diagnosis/viewmodel/diagnosis_wizard_view_model.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/clinical/clinical.dart';

import '../../../shared/widgets/harness.dart';
import 'diagnosis_fixtures.dart';

const wizardTarget = DiagnosisTarget.ofPatient(patientId);

final ar = lookupAppLocalizations(const Locale('ar'));
final en = lookupAppLocalizations(const Locale('en'));

Finder byKey(String key) => find.byKey(ValueKey(key));

/// Drives the wizard on a tall phone screen (432 px wide), opened from a page under it.
class WizardDriver {
  WizardDriver(
    this.tester,
    this.repository,
    this.xrays, {
    this.database,
    this.syncDelay = const Duration(hours: 1),
    this.overrides = const [],
    this.mouthModel,
    this.gumModel,
    this.toothModel = const AsyncData(null),
  });

  final WidgetTester tester;
  final FakeDiagnosisRepository repository;
  final FakeDiagnosisXrays xrays;
  final AppDatabase? database;
  final Duration syncDelay;
  final List<Override> overrides;

  /// Stand in for the 3D models; without them the pages show no model.
  final MouthModelBuilder? mouthModel;
  final GumModelBuilder? gumModel;
  final AsyncValue<ToothModelBuilder?> toothModel;

  Future<void> show({
    Locale locale = const Locale('ar'),
    WizardStep? step,
    Size size = const Size(1080, 3600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...diagnosisOverrides(
            repository,
            xrays,
            database: database,
            syncDelay: syncDelay,
            mouthModel: mouthModel,
            gumModel: gumModel,
            toothModel: toothModel,
          ),
          ...overrides,
        ],
        child: harness(
          Builder(
            builder: (context) => TextButton(
              key: const ValueKey('open'),
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const DiagnosisWizardView(target: wizardTarget)),
              ),
              child: const Text('open'),
            ),
          ),
          locale: locale,
        ),
      ),
    );
    await tap('open');
    if (step != null) await goTo(step);
  }

  Future<void> tap(String key) async {
    await tester.ensureVisible(byKey(key));
    await tester.pumpAndSettle();
    await tester.tap(byKey(key));
    await settle();
  }

  /// Opens [step] while something on it keeps moving, which [goTo] would wait for.
  Future<void> goToLoading(WizardStep step) async {
    await tester.tap(byKey('diagnosis.review.${step.name}'));
    await tester.pump(const Duration(seconds: 1));
  }

  /// Also waits for a page that moves on by itself after an answer.
  Future<void> settle() async {
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
  }

  /// Taps [text] inside the widget with [key].
  Future<void> tapIn(String key, String text) async {
    final finder = find.descendant(of: byKey(key), matching: find.text(text));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle();
  }

  Future<void> enter(String key, String text) async {
    await tester.ensureVisible(byKey(key));
    await tester.enterText(byKey(key), text);
    await tester.pumpAndSettle();
  }

  /// Opens [step] from the checklist.
  Future<void> goTo(WizardStep step) async {
    if (state.step != WizardStep.review) await tap('diagnosis.back');
    if (step != WizardStep.review) await tap('diagnosis.review.${step.name}');
  }

  DiagnosisWizardState get state => ProviderScope.containerOf(
    tester.element(find.byType(DiagnosisWizardView)),
    listen: false,
  ).read(diagnosisWizardViewModelProvider(wizardTarget)).requireValue;
}
