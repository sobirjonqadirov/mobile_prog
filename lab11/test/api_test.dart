import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab11/data/product_api.dart';

void main() {
  test('getProducts returns a product page', () async {
    final fixture = jsonDecode(
      File('test/fixtures/product.json').readAsStringSync(),
    );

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

    final api = ProductApi(client: client);
    final page = await api.getProducts();

    expect(page.products.length, 1);
    expect(page.total, 1);
    expect(page.products.first.title, 'Essence Mascara Lash Princess');
  });

  test('getProduct throws ApiException on 404', () async {
    final client = MockClient((request) async {
      return http.Response('Not found', 404);
    });

    final api = ProductApi(client: client);

    await expectLater(api.getProduct(0), throwsA(isA<ApiException>()));
  });
}
