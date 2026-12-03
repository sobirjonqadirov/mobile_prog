import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab12/cubit/people_cubit.dart';
import 'package:lab12/data/people_api.dart';

void main() {
  blocTest<PeopleCubit, PeopleState>(
    'load emits loading, then the three people from the fixture',
    build: () {
      final fixture = File('test/fixtures/people.json').readAsStringSync();
      final client = MockClient((request) async {
        return http.Response(
          fixture,
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final api = PeopleApi(client: client);
      addTearDown(api.close);
      return PeopleCubit(api);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<PeopleLoading>(),
      isA<PeopleLoaded>()
          .having((s) => s.people.length, 'people count', 3)
          .having((s) => s.seed, 'seed', 'lab12')
          .having((s) => s.page, 'page', 1),
    ],
  );
}
