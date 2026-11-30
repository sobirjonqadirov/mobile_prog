import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:lab11/bloc/search_bloc.dart';
import 'package:lab11/data/product_api.dart';

void main() {
  final fixture = jsonDecode(
    File('test/fixtures/product.json').readAsStringSync(),
  );

  blocTest<SearchBloc, SearchState>(
    'phone search emits loading and results',
    build: () {
      final client = MockClient((request) async {
        expect(request.url.queryParameters['q'], 'phone');

        return http.Response(
          jsonEncode({
            'products': [
              {...fixture as Map<String, dynamic>, 'title': 'Test Phone'},
            ],
            'total': 1,
            'skip': 0,
            'limit': 20,
          }),
          200,
        );
      });

      return SearchBloc(ProductApi(client: client));
    },
    act: (bloc) => bloc.add(const SearchSubmitted('phone')),
    expect: () => [isA<SearchLoading>(), isA<SearchResults>()],
  );

  blocTest<SearchBloc, SearchState>(
    'blank search emits only idle',
    build: () {
      final client = MockClient((request) async {
        fail('Blank searches must not call the API.');
      });

      return SearchBloc(ProductApi(client: client));
    },
    act: (bloc) => bloc.add(const SearchSubmitted(' ')),
    expect: () => [isA<SearchIdle>()],
  );
}
