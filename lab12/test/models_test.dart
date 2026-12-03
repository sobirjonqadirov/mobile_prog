import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab12/models/people_page.dart';
import 'package:lab12/models/person.dart';

void main() {
  test('fixture parses three people with text postcodes and coordinates', () {
    final text = File('test/fixtures/people.json').readAsStringSync();
    final json = jsonDecode(text) as Map<String, dynamic>;
    final rows = json['results'] as List<dynamic>;

    final page = PeoplePage.fromJson(json);

    expect(page.people, hasLength(3));
    expect(page.seed, 'lab12');
    expect(page.page, 1);

    for (var i = 0; i < page.people.length; i++) {
      final location = rows[i]['location'] as Map<String, dynamic>;
      final coords = location['coordinates'] as Map<String, dynamic>;
      final person = page.people[i];

      expect(person.postcode, location['postcode'].toString());
      expect(person.latitude, double.parse(coords['latitude'] as String));
      expect(person.longitude, double.parse(coords['longitude'] as String));
    }
  });

  test('numeric postcode becomes text and a null ID is preserved', () {
    final person = Person.fromJson({
      'login': {'uuid': 'person-1'},
      'name': {'first': 'Ali', 'last': 'Karimov'},
      'email': 'ali@example.com',
      'phone': '555-0100',
      'location': {
        'city': 'Tashkent',
        'country': 'Uzbekistan',
        'postcode': 12345,
        'coordinates': {'latitude': '41.31', 'longitude': '69.28'},
      },
      'dob': {'date': '2000-01-15T00:00:00Z', 'age': 26},
      'id': {'value': null},
      'picture': {'thumbnail': 'small.jpg', 'large': 'large.jpg'},
      'nat': 'UZ',
    });

    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.uuid, 'person-1');
  });
}
