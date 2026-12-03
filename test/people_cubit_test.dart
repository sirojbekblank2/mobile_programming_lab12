
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:class_12/cubit/people_cubit.dart';
import 'package:class_12/cubit/people_state.dart';
import 'package:class_12/data/people_api.dart';
import 'package:class_12/data/settings_store.dart';

void main() {
  final fixture = File('test/fixtures/people.json').readAsStringSync();

  late SettingsStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    store = SettingsStore(prefs);
  });

  blocTest<PeopleCubit, PeopleState>(
    'load emits loading and loaded',
    build: () {
      final client = MockClient((request) async {
        return http.Response(
  fixture,
  200,
  headers: {
    'content-type': 'application/json; charset=utf-8',
  },
);
      });

      return PeopleCubit(
        PeopleApi(client: client),
        store,
      );
    },
    act: (cubit) => cubit.load(seed: 'lab12'),
    expect: () => [
      isA<PeopleLoading>(),
      isA<PeopleLoaded>(),
    ],
  );
}
