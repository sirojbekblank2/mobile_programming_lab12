
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:class_12/cubit/people_cubit.dart';
import 'package:class_12/cubit/people_state.dart';
import 'package:class_12/data/people_api.dart';

void main() {
  final fixture = File('test/fixtures/people.json').readAsStringSync();

  blocTest<PeopleCubit, PeopleState>(
    'load emits loading and loaded',
    build: () {
      final client = MockClient((request) async {
        return http.Response(fixture, 200);
      });

      return PeopleCubit(PeopleApi(client: client));
    },
    act: (cubit) => cubit.load(seed: 'lab12'),
    expect: () => [
      isA<PeopleLoading>(),
      isA<PeopleLoaded>(),
    ],
  );
}
