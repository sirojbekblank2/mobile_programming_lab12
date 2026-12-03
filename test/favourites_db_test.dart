
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:class_12/data/favourites_db.dart';
import 'package:class_12/models/person.dart';

void main() {
  late FavouritesDb db;
  late List<Person> people;

  setUpAll(() {
    sqfliteFfiInit();

    final fixture = File('test/fixtures/people.json');
    final json = jsonDecode(fixture.readAsStringSync())
        as Map<String, dynamic>;

    people = (json['results'] as List)
        .map(
          (item) => Person.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  });

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('add, all, newest first, and duplicate UUID', () async {
    final older = DateTime(2026, 1, 1);
    final newer = DateTime(2026, 2, 1);

    await db.add(people[0], savedAt: older);
    await db.add(people[1], savedAt: newer);

    final results = await db.all();

    expect(results.length, 2);
    expect(results[0].uuid, people[1].uuid);
    expect(results[1].uuid, people[0].uuid);

    await db.add(people[0], savedAt: older);

    expect(await db.count(), 2);
  });

  test('remove deletes a favourite', () async {
    await db.add(people[0]);

    expect(await db.isFavourite(people[0].uuid), isTrue);

    await db.remove(people[0].uuid);

    expect(await db.isFavourite(people[0].uuid), isFalse);
    expect(await db.count(), 0);
  });
}
