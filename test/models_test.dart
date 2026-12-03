
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:class_12/models/person.dart';
import 'package:class_12/models/people_page.dart';

void main() {
  final fixture = jsonDecode(
    File('test/fixtures/people.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  test('fixture parses three people', () {
    final page = PeoplePage.fromJson(fixture);

    expect(page.people.length, 3);

    for (final person in page.people) {
      expect(person.postcode, isA<String>());
      expect(person.latitude, isA<double>());
      expect(person.longitude, isA<double>());
    }
  });

  test('numeric postcode and null id do not crash', () {
    final json = Map<String, dynamic>.from(
      fixture['results'][0] as Map<String, dynamic>,
    );

    final location = Map<String, dynamic>.from(
      json['location'] as Map<String, dynamic>,
    );

    location['postcode'] = 12345;
    json['location'] = location;

    final id = Map<String, dynamic>.from(
      json['id'] as Map<String, dynamic>,
    );

    id['value'] = null;
    json['id'] = id;

    final person = Person.fromJson(json);

    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
  });
}
