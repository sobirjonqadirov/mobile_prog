import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab12/data/favourites_db.dart';
import 'package:lab12/models/person.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test(
    'upgrading a v1 file preserves its person and persists an editable note',
    () async {
      sqfliteFfiInit();
      final temp = await Directory.systemTemp.createTemp('lab12_migration_');
      addTearDown(() => temp.delete(recursive: true));
      final path = p.join(temp.path, 'people_book.db');
      final schema = File('test/fixtures/favourites_v1.sql').readAsStringSync();
      final data = jsonDecode(
        File('test/fixtures/people.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final person = Person.fromJson(
        (data['results'] as List).first as Map<String, dynamic>,
      );
      final v1 = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) => db.execute(schema),
        ),
      );
      try {
        await v1.insert('favourites', {...person.toMap(), 'saved_at': 100});
      } finally {
        await v1.close();
      }
      final v2 = await FavouritesDb.open(
        factory: databaseFactoryFfi,
        path: path,
      );
      try {
        expect((await v2.all()).single.toMap(), person.toMap());
        expect(await v2.notes(), isEmpty);
        await v2.updateNote(person.uuid, "O'Brien called");
        await v2.add(person, savedAt: 200);
      } finally {
        await v2.close();
      }
      final reopened = await FavouritesDb.open(
        factory: databaseFactoryFfi,
        path: path,
      );
      try {
        expect(await reopened.count(), 1);
        expect((await reopened.notes())[person.uuid], "O'Brien called");
      } finally {
        await reopened.close();
      }
    },
  );
}
