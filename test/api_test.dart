
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:class_12/data/people_api.dart';

void main() {
  test('API error response throws ApiException', () async {
    final client = MockClient((request) async {
      return http.Response(
        '{"error": "down"}',
        200,
      );
    });

    final api = PeopleApi(client: client);

    expect(
      () => api.getPeople(seed: 'lab12'),
      throwsA(isA<ApiException>()),
    );
  });
}
