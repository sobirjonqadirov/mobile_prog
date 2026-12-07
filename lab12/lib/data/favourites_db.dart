import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/person.dart';

class FavouritesDb {
  FavouritesDb._(this._db);
  final Database _db;
  static const _table = 'favourites';
  static const _order = 'saved_at DESC, uuid ASC';

  static Future<FavouritesDb> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final f = factory ?? databaseFactory;
    final database = await f.openDatabase(
      path ?? p.join(await f.getDatabasesPath(), 'people_book.db'),
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, _) => db.execute('''
          CREATE TABLE favourites (
            uuid TEXT PRIMARY KEY NOT NULL,
            first_name TEXT NOT NULL,
            last_name TEXT NOT NULL,
            email TEXT NOT NULL,
            phone TEXT NOT NULL,
            city TEXT NOT NULL,
            country TEXT NOT NULL,
            postcode TEXT NOT NULL,
            nat TEXT NOT NULL,
            age INTEGER NOT NULL,
            birthday TEXT NOT NULL,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            id_value TEXT,
            thumbnail TEXT NOT NULL,
            picture TEXT NOT NULL,
            saved_at INTEGER NOT NULL,
            note TEXT
          )
        '''),
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('ALTER TABLE favourites ADD COLUMN note TEXT');
          }
        },
      ),
    );
    return FavouritesDb._(database);
  }

  Future<void> add(Person person, {int? savedAt}) async {
    final row = {
      ...person.toMap(),
      'saved_at': savedAt ?? DateTime.now().millisecondsSinceEpoch,
    };
    await _db.transaction((tx) async {
      final changed = await tx.update(
        _table,
        row,
        where: 'uuid = ?',
        whereArgs: [person.uuid],
      );
      if (changed == 0) {
        await tx.insert(_table, row);
      }
    });
  }

  Future<List<Person>> all() async {
    final rows = await _db.query(_table, orderBy: _order);
    return rows.map(Person.fromMap).toList();
  }

  Future<List<Person>> search(String text) async {
    final literal = text
        .trim()
        .replaceAll('!', '!!')
        .replaceAll('%', '!%')
        .replaceAll('_', '!_');
    final rows = await _db.query(
      _table,
      where: "first_name LIKE ? ESCAPE '!' OR last_name LIKE ? ESCAPE '!'",
      whereArgs: ['%$literal%', '%$literal%'],
      orderBy: _order,
    );
    return rows.map(Person.fromMap).toList();
  }

  Future<int> count() async =>
      Sqflite.firstIntValue(
        await _db.rawQuery('SELECT COUNT(*) FROM favourites'),
      ) ??
      0;

  Future<bool> isFavourite(String uuid) async {
    final rows = await _db.query(
      _table,
      columns: ['uuid'],
      where: 'uuid = ?',
      whereArgs: [uuid],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> remove(String uuid) async {
    await _db.delete(_table, where: 'uuid = ?', whereArgs: [uuid]);
  }

  Future<Map<String, String>> notes() async {
    final rows = await _db.query(
      _table,
      columns: ['uuid', 'note'],
      where: 'note IS NOT NULL',
    );
    return {
      for (final row in rows) (row['uuid'] as String): row['note'] as String,
    };
  }

  Future<void> updateNote(String uuid, String note) async {
    final text = note.trim();
    await _db.update(
      _table,
      {'note': text.isEmpty ? null : text},
      where: 'uuid = ?',
      whereArgs: [uuid],
    );
  }

  Future<void> close() => _db.close();
}
