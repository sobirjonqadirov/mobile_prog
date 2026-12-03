// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

Future<void> main() async {
  final uri = Uri.https('randomuser.me', '/api/1.4/', {
    'results': '3',
    'seed': 'lab12',
  });

  final response = await http.get(uri);
  print('HTTP ${response.statusCode}');
  if (response.statusCode != 200) return;

  final body = utf8.decode(response.bodyBytes);
  final json = jsonDecode(body) as Map<String, dynamic>;
  final people = json['results'] as List;
  print('${people.length} people');

  for (final person in people) {
    final name = person['name']['first'];
    final postcode = person['location']['postcode'];
    print('$name | postcode: $postcode (${postcode.runtimeType})');
  }

  print(json['info']);
  await File('test/fixtures/people.json').writeAsString(body);
}