import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/shared/lookups/lookups_providers.dart';
import 'package:spu_dental/shared/lookups/lookups_repository.dart';
import 'package:spu_dental/shared/models/lookups.dart';

import 'lookups_fixtures.dart';

/// Answers with the department named after the language it was asked in.
class _FakeLookupsRepository implements LookupsRepository {
  _FakeLookupsRepository(this.language);

  final String Function() language;
  int loads = 0;

  @override
  Future<Lookups> load() async {
    loads++;
    return Lookups.fromJson(lookupsBody(1, department: 'dept-${language()}'));
  }

  @override
  Future<Lookups> refresh() => load();
}

void main() {
  test('lookupsProvider loads once and again when the language changes', () async {
    late _FakeLookupsRepository fake;
    final container = ProviderContainer(
      overrides: [
        lookupsRepositoryProvider.overrideWith((ref) {
          return fake = _FakeLookupsRepository(() => ref.read(apiLanguageProvider));
        }),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(lookupsProvider, (_, _) {});
    addTearDown(subscription.close);

    expect((await container.read(lookupsProvider.future)).departments.single.name, 'dept-ar');
    await container.read(lookupsProvider.future);
    expect(fake.loads, 1);

    container.read(apiLanguageProvider.notifier).select('en');
    expect((await container.read(lookupsProvider.future)).departments.single.name, 'dept-en');
    expect(fake.loads, 2);
  });
}
