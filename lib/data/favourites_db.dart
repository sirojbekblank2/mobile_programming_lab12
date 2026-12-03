import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/person.dart';

class FavouritesDb {
  FavouritesDb._(this._db);

  final Database _db;

  static Future<FavouritesDb> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final dbFactory = factory ?? databaseFactory;
    final dbPath = path ?? join(await getDatabasesPath(), 'favourites.db');

    final db = await dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE favourites (
              uuid TEXT PRIMARY KEY,
              first_name TEXT NOT NULL,
              last_name TEXT NOT NULL,
              email TEXT NOT NULL,
              phone TEXT NOT NULL,
              city TEXT NOT NULL,
              country TEXT NOT NULL,
              postcode TEXT NOT NULL,
              nat TEXT NOT NULL,
              age INTEGER NOT NULL,
              thumbnail TEXT NOT NULL,
              picture TEXT NOT NULL,
              birthday TEXT NOT NULL,
              latitude REAL NOT NULL,
              longitude REAL NOT NULL,
              id_value TEXT,
              saved_at INTEGER NOT NULL,
              note TEXT
            )
          ''');
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('ALTER TABLE favourites ADD COLUMN note TEXT');
          }
        },
      ),
    );

    return FavouritesDb._(db);
  }

  Future<void> add(Person person, {DateTime? savedAt}) async {
    await _db.insert('favourites', {
      ...person.toMap(),
      'saved_at': (savedAt ?? DateTime.now()).millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Person>> all() async {
    final rows = await _db.query('favourites', orderBy: 'saved_at DESC');

    return rows.map(Person.fromMap).toList();
  }

  Future<void> remove(String uuid) async {
    await _db.delete('favourites', where: 'uuid = ?', whereArgs: [uuid]);
  }

  Future<bool> isFavourite(String uuid) async {
    final result = await _db.query(
      'favourites',
      columns: ['uuid'],
      where: 'uuid = ?',
      whereArgs: [uuid],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  Future<int> count() async {
    final result = await _db.rawQuery('SELECT COUNT(*) FROM favourites');

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<Person>> search(String text) async {
    final rows = await _db.query(
      'favourites',
      where: 'first_name LIKE ? OR last_name LIKE ?',
      whereArgs: ['%$text%', '%$text%'],
      orderBy: 'saved_at DESC',
    );

    return rows.map(Person.fromMap).toList();
  }

  Future<void> updateNote(String uuid, String note) async {
    await _db.update(
      'favourites',
      {'note': note},
      where: 'uuid = ?',
      whereArgs: [uuid],
    );
  }

  Future<Map<String, String>> getNotes() async {
    final rows = await _db.query('favourites', columns: ['uuid', 'note']);

    final result = <String, String>{};

    for (final row in rows) {
      final note = row['note'] as String?;

      if (note != null && note.isNotEmpty) {
        result[row['uuid'] as String] = note;
      }
    }

    return result;
  }

  Future<void> close() => _db.close();
}
