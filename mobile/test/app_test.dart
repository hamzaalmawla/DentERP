import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/app.dart';
import 'package:spu_dental/features/auth/login/view/login_placeholder_view.dart';

void main() {
  testWidgets('the app starts in Arabic, right to left, on the login placeholder', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SpuDentalApp()));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(LoginPlaceholderView));
    expect(Localizations.localeOf(context), const Locale('ar'));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });

  testWidgets('English is left to right', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SpuDentalApp(locale: Locale('en'))));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(LoginPlaceholderView));
    expect(Directionality.of(context), TextDirection.ltr);
    expect(find.text('Log in'), findsOneWidget);
  });
}
