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
        'alert banner names the alerts on one line and opens them in full',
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
          final sep = direction == TextDirection.rtl ? '، ' : ', ';
          final line = find.text('Diabetes${sep}Allergy: Penicillin');
          expect(line, findsOneWidget);
          expectDirection(tester, find.byType(PatientAlertBanner));
          expect(tester.getSize(find.byType(PatientAlertBanner)).height, 48);
          final icon = tester.getRect(find.byIcon(Icons.warning_amber_rounded));
          if (direction == TextDirection.rtl) {
            expect(tester.getRect(line).right, lessThan(icon.left));
          } else {
            expect(tester.getRect(line).left, greaterThan(icon.right));
          }

          await tester.tap(line);
          await tester.pumpAndSettle();
          expect(find.text(l10n.widgetsPatientAlertsTitle), findsOneWidget);
          expect(find.text('Diabetes'), findsOneWidget);
          expect(find.text('Allergy: Penicillin'), findsOneWidget);
        },
      );

      testWidgets('alert banner draws nothing without alerts', (tester) async {
        await pump(tester, const PatientAlertBanner(alerts: []));
        expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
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

      testWidgets('item row has an arrow only when it opens something', (
        tester,
      ) async {
        var opened = 0;
        await pump(
          tester,
          GroupedCard(
            children: [
              ItemRow(
                title: 'A',
                lines: const [Text('details')],
                value: const Text('3'),
                onTap: () => opened++,
              ),
              const ItemRow(title: 'B'),
            ],
          ),
        );
        expect(find.byIcon(Icons.chevron_right), findsOneWidget);
        expect(find.text('details'), findsOneWidget);
        expect(find.text('3'), findsOneWidget);
        expect(
          tester.getSize(find.byType(ItemRow).last).height,
          greaterThanOrEqualTo(48),
        );
        await tester.tap(find.text('A'));
        expect(opened, 1);
      });

      testWidgets('decision buttons answer, and wait while busy', (
        tester,
      ) async {
        final answers = <String>[];
        Widget buttons({bool busy = false}) => DecisionButtons(
          returnKey: const ValueKey('return'),
          returnLabel: 'Return',
          onReturn: busy ? null : () => answers.add('return'),
          approveKey: const ValueKey('approve'),
          approveLabel: 'Approve',
          onApprove: busy ? null : () => answers.add('approve'),
          busy: busy,
        );
        await pump(tester, buttons());
        for (final key in ['return', 'approve']) {
          final button = find.byKey(ValueKey(key));
          expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
          await tester.tap(button);
        }
        expect(answers, ['return', 'approve']);

        await pump(tester, buttons(busy: true));
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('approve')));
        await tester.tap(find.byKey(const ValueKey('return')));
        expect(answers, hasLength(2));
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
