import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:lab11/cubit/products_cubit.dart';
import 'package:lab11/data/product_api.dart';

void main() {
  final fixture = jsonDecode(
    File('test/fixtures/product.json').readAsStringSync(),
  );

  blocTest<ProductsCubit, ProductsState>(
    'emits loading and loaded when the request succeeds',
    build: () {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'products': [fixture],
            'total': 1,
            'skip': 0,
            'limit': 20,
          }),
          200,
        );
      });

      return ProductsCubit(ProductApi(client: client));
    },
    act: (cubit) => cubit.load(),
    expect: () => [isA<ProductsLoading>(), isA<ProductsLoaded>()],
  );

  blocTest<ProductsCubit, ProductsState>(
    'emits loading and error when the request fails',
    build: () {
      final client = MockClient((request) async {
        return http.Response('Server error', 500);
      });

      return ProductsCubit(ProductApi(client: client));
    },
    act: (cubit) => cubit.load(),
    expect: () => [isA<ProductsLoading>(), isA<ProductsError>()],
  );
}
