
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:class_12/data/settings_store.dart';

void main() {
  test('empty store returns default settings', () async {
    SharedPreferences.setMockInitialValues({});

    final prefs = await SharedPreferences.getInstance();
    final store = SettingsStore(prefs);

    expect(store.darkMode, false);
    expect(store.pageSize, 20);
    expect(store.nationalities, isEmpty);

    final seed = await store.getOrCreateSeed();
    expect(seed, isNotEmpty);
  });

  test('settings persist when a second store is created', () async {
    SharedPreferences.setMockInitialValues({});

    final prefs = await SharedPreferences.getInstance();
    final firstStore = SettingsStore(prefs);

    await firstStore.setPageSize(50);
    await firstStore.setNationalities(['US', 'GB', 'UZ']);

    final secondPrefs = await SharedPreferences.getInstance();
    final secondStore = SettingsStore(secondPrefs);

    expect(secondStore.pageSize, 50);
    expect(secondStore.nationalities, ['US', 'GB', 'UZ']);
  });
}
