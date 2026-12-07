import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab12/data/favourites_db.dart';
import 'package:lab12/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late FavouritesDb db;
  late Person first;
  late Person second;

  setUpAll(() {
    sqfliteFfiInit();
    final json = jsonDecode(
      File('test/fixtures/people.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final row = (json['results'] as List).first as Map<String, dynamic>;
    final sample = Person.fromJson(row).toMap();
    first = Person.fromMap({
      ...sample,
      'uuid': 'first',
      'last_name': "O'Brien",
      'id_value': null,
    });
    second = Person.fromMap({...sample, 'uuid': 'second', 'last_name': 'Park'});
  });

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });
  tearDown(() => db.close());

  test(
    'orders by save time, updates a duplicate and searches an apostrophe',
    () async {
      await db.add(first, savedAt: 10);
      await db.add(second, savedAt: 20);
      expect((await db.all()).map((p) => p.uuid), ['second', 'first']);
      await db.add(first, savedAt: 30);
      expect(await db.count(), 2);
      final found = (await db.search("O'Brien")).single;
      expect(found.toMap(), first.toMap());
      expect((await db.all()).first.uuid, 'first');
    },
  );

  test('removing a favourite clears membership', () async {
    await db.add(first);
    expect(await db.isFavourite(first.uuid), isTrue);
    await db.remove(first.uuid);
    expect(await db.isFavourite(first.uuid), isFalse);
    expect(await db.count(), 0);
  });
}
