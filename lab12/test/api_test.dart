import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab12/data/people_api.dart';

void main() {
  test('HTTP 200 with an error body throws ApiException', () async {
    final client = MockClient((request) async {
      return http.Response('{"error":"down"}', 200);
    });

    final api = PeopleApi(client: client);
    addTearDown(api.close);

    await expectLater(
      api.getPeople(seed: 'lab12'),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', 'down')),
    );
  });
}
