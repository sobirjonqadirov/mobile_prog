import 'package:flutter_test/flutter_test.dart';
import 'package:lab12/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'an empty store supplies defaults and remembers the first seed',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final store = SettingsStore(prefs);
      expect(store.darkMode, isFalse);
      expect(store.pageSize, 20);
      expect(store.nationalities, isEmpty);

      final firstSeed = await store.getOrCreateSeed();
      expect(firstSeed, isNotEmpty);
      expect(await SettingsStore(prefs).getOrCreateSeed(), firstSeed);
    },
  );

  test('a second store reads the saved page size and nationalities', () async {
    final first = SettingsStore(await SharedPreferences.getInstance());
    await first.setPageSize(50);
    await first.setNationalities(['us', 'gb']);

    final second = SettingsStore(await SharedPreferences.getInstance());
    expect(second.pageSize, 50);
    expect(second.nationalities, ['us', 'gb']);
  });
}
