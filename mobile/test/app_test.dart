import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spu_dental/app.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/core/db/database_provider.dart';
import 'package:spu_dental/features/auth/login/view/login_view.dart';

void main() {
  testWidgets('the app starts in Arabic, right to left, on the login screen', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SpuDentalApp(),
      ),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(LoginView));
    expect(Localizations.localeOf(context), const Locale('ar'));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(container.read(apiLanguageProvider), 'ar');
    // One kind of digits, as in the file and chair numbers (gap G18).
    expect(DateFormat.Hm('ar').format(DateTime(2026, 1, 1, 14, 15)), '14:15');
  });

  testWidgets(
    'a saved English choice opens left to right and is sent to the API',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({
        'core.locale.languageCode': 'en',
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SpuDentalApp(),
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(LoginView));
      expect(Directionality.of(context), TextDirection.ltr);
      expect(find.text('Log in'), findsOneWidget);
      expect(container.read(apiLanguageProvider), 'en');
    },
  );

  testWidgets('a lost database key is said once, and the app works', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SpuDentalApp()),
    );
    await tester.pumpAndSettle();
    final notice = find.byKey(const ValueKey('app.localDataProblem'));
    expect(notice, findsNothing);

    for (final problem in LocalDataProblem.values) {
      container.read(localDataProblemProvider.notifier).report(problem);
      await tester.pumpAndSettle();
      expect(notice, findsOneWidget);
      expect(find.byType(LoginView), findsOneWidget);
      await tester.tap(find.descendant(of: notice, matching: find.byType(TextButton)));
      await tester.pumpAndSettle();
      expect(notice, findsNothing);
    }
  });
}
