import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/patients.dart';
import 'package:spu_dental/shared/widgets/widgets.dart';

import 'harness.dart';

void main() {
  for (final (locale, direction) in locales) {
    group('${locale.languageCode} (${direction.name})', () {
      late AppLocalizations l10n;
      setUp(() => l10n = lookupAppLocalizations(locale));

      Future<void> pump(WidgetTester tester, Widget child) async {
        await tester.pumpWidget(harness(child, locale: locale));
        await tester.pump();
      }

      void expectDirection(WidgetTester tester, Finder finder) {
        expect(Directionality.of(tester.element(finder)), direction);
      }

      testWidgets('loading state shows a progress indicator', (tester) async {
        await pump(tester, const LoadingState());
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.bySemanticsLabel(l10n.widgetsLoading), findsOneWidget);
        expectDirection(tester, find.byType(LoadingState));
      });

      testWidgets('error state shows the localized code message and retries', (
        tester,
      ) async {
        var retries = 0;
        await pump(
          tester,
          ErrorState.fromError(
            const ApiError(code: 'network_error'),
            onRetry: () => retries++,
          ),
        );
        expect(find.text(l10n.apiErrorNetworkError), findsOneWidget);
        await tester.tap(find.text(l10n.widgetsRetry));
        expect(retries, 1);
        expectDirection(tester, find.byType(ErrorState));
      });

      testWidgets('error state without onRetry has no button', (tester) async {
        await pump(tester, const ErrorState(message: 'x'));
        expect(find.text(l10n.widgetsRetry), findsNothing);
      });

      testWidgets('empty state shows the default or given message', (
        tester,
      ) async {
        await pump(tester, const EmptyState());
        expect(find.text(l10n.widgetsEmpty), findsOneWidget);
        await pump(tester, const EmptyState(message: 'none'));
        expect(find.text('none'), findsOneWidget);
        expectDirection(tester, find.byType(EmptyState));
      });

      testWidgets(
        'alert banner lists each alert, starting at the reading side',
        (tester) async {
          await pump(
            tester,
            const PatientAlertBanner(
              alerts: [
                MedicalAlert(itemId: 1, question: 'Diabetes', details: ''),
                MedicalAlert(
                  itemId: 2,
                  question: 'Allergy',
                  details: 'Penicillin',
                ),
              ],
            ),
          );
          expect(find.text(l10n.widgetsPatientAlertsTitle), findsOneWidget);
          expect(find.text('Diabetes'), findsOneWidget);
          expect(find.text('Allergy: Penicillin'), findsOneWidget);
          expectDirection(tester, find.byType(PatientAlertBanner));
          // 16 around the banner and 16 inside it.
          final banner = tester.getRect(find.byType(PatientAlertBanner));
          final title = tester.getRect(
            find.text(l10n.widgetsPatientAlertsTitle),
          );
          final icon = tester.getRect(find.byIcon(Icons.warning_amber_rounded));
          if (direction == TextDirection.rtl) {
            expect(icon.right, closeTo(banner.right - 32, 0.1));
            expect(title.right, lessThan(icon.left));
          } else {
            expect(icon.left, closeTo(banner.left + 32, 0.1));
            expect(title.left, greaterThan(icon.right));
          }
        },
      );

      testWidgets('alert banner draws nothing without alerts', (tester) async {
        await pump(tester, const PatientAlertBanner(alerts: []));
        expect(find.text(l10n.widgetsPatientAlertsTitle), findsNothing);
      });

      testWidgets('status chip shows its label in its tone', (tester) async {
        await pump(
          tester,
          const StatusChip(label: 'ok', tone: StatusTone.success),
        );
        expect(find.text('ok'), findsOneWidget);
        final scheme = Theme.of(tester.element(find.byType(StatusChip)))
            .colorScheme;
        final box = tester.widget<Container>(
          find.descendant(
            of: find.byType(StatusChip),
            matching: find.byType(Container),
          ),
        );
        expect(
          (box.decoration! as BoxDecoration).color,
          StatusChip.colorsFor(StatusTone.success, scheme).$1,
        );
        expectDirection(tester, find.byType(StatusChip));
      });

      testWidgets('confirm dialog returns true on confirm, false on cancel', (
        tester,
      ) async {
        final results = <bool>[];
        await pump(
          tester,
          Builder(
            builder: (context) => TextButton(
              onPressed: () async => results.add(
                await showConfirmDialog(context, title: 'T', message: 'M'),
              ),
              child: const Text('open'),
            ),
          ),
        );
        for (final button in [l10n.widgetsConfirm, l10n.widgetsCancel]) {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();
          expectDirection(tester, find.byType(ConfirmDialog));
          await tester.tap(find.text(button));
          await tester.pumpAndSettle();
        }
        expect(results, [true, false]);
      });
    });
  }
}
