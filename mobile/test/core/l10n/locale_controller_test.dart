import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spu_dental/core/l10n/language_names.dart';
import 'package:spu_dental/core/l10n/locale_controller.dart';
import 'package:spu_dental/core/l10n/locale_store.dart';
import 'package:spu_dental/l10n/app_localizations.dart';

/// In-memory [LocaleStore].
class FakeLocaleStore implements LocaleStore {
  FakeLocaleStore([this.code]);

  String? code;
  int writes = 0;

  @override
  Future<String?> readLanguageCode() async => code;

  @override
  Future<void> writeLanguageCode(String languageCode) async {
    code = languageCode;
    writes++;
  }
}

void main() {
  group('LocaleController with shared_preferences', () {
    test('defaults to Arabic when nothing was chosen', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final container = ProviderContainer.test();

      expect(await container.read(localeControllerProvider.future), const Locale('ar'));
      expect(container.read(appLocaleProvider), const Locale('ar'));
    });

    test('the chosen language survives a restart', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final first = ProviderContainer.test();
      await first.read(localeControllerProvider.future);
      await first.read(localeControllerProvider.notifier).setLocale(const Locale('en'));
      expect(first.read(appLocaleProvider), const Locale('en'));
      first.dispose();

      // A new container is a new app launch: it reads the saved choice.
      final second = ProviderContainer.test();
      expect(await second.read(localeControllerProvider.future), const Locale('en'));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(SharedPreferencesLocaleStore.key), 'en');
    });

    test('a saved choice from an earlier launch is restored', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        SharedPreferencesLocaleStore.key: 'en',
      });
      final container = ProviderContainer.test();

      expect(await container.read(localeControllerProvider.future), const Locale('en'));
    });

    test('an unknown saved language falls back to Arabic', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        SharedPreferencesLocaleStore.key: 'fr',
      });
      final container = ProviderContainer.test();

      expect(await container.read(localeControllerProvider.future), const Locale('ar'));
    });
  });

  group('LocaleController with a fake store', () {
    test('an unsupported language is ignored and not saved', () async {
      final store = FakeLocaleStore();
      final container = ProviderContainer.test(
        overrides: [localeStoreProvider.overrideWithValue(store)],
      );
      await container.read(localeControllerProvider.future);

      await container.read(localeControllerProvider.notifier).setLocale(const Locale('fr'));

      expect(container.read(appLocaleProvider), const Locale('ar'));
      expect(store.writes, 0);
    });

    test('switching back to Arabic is saved', () async {
      final store = FakeLocaleStore('en');
      final container = ProviderContainer.test(
        overrides: [localeStoreProvider.overrideWithValue(store)],
      );
      expect(await container.read(localeControllerProvider.future), const Locale('en'));

      await container.read(localeControllerProvider.notifier).setLocale(const Locale('ar'));

      expect(container.read(appLocaleProvider), const Locale('ar'));
      expect(store.code, 'ar');
    });
  });

  testWidgets('switching language flips the direction without rebuilding the app', (tester) async {
    final store = FakeLocaleStore();
    final container = ProviderContainer.test(
      overrides: [localeStoreProvider.overrideWithValue(store)],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const _TestApp()),
    );
    await tester.pumpAndSettle();

    final probe = find.byType(_Probe);
    final stateBefore = tester.state<_ProbeState>(probe);
    expect(Directionality.of(tester.element(probe)), TextDirection.rtl);
    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);

    await container.read(localeControllerProvider.notifier).setLocale(const Locale('en'));
    await tester.pumpAndSettle();

    expect(Directionality.of(tester.element(probe)), TextDirection.ltr);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    // The same State object: the screen was updated, not created again.
    expect(identical(tester.state<_ProbeState>(probe), stateBefore), isTrue);
    expect(store.code, 'en');
  });
}

/// Wired the way `app.dart` wires the real app.
class _TestApp extends ConsumerWidget {
  const _TestApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      locale: ref.watch(appLocaleProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: const _Probe(),
    );
  }
}

class _Probe extends StatefulWidget {
  const _Probe();

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          Text(l10n.languageSettingLabel),
          Text(languageName(l10n, Localizations.localeOf(context))),
        ],
      ),
    );
  }
}
