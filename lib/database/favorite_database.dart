import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class FavoriteDatabase {
  FavoriteDatabase._();

  static final FavoriteDatabase instance = FavoriteDatabase._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();

    _database = await openDatabase(
      join(dbPath, "favorites.db"),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE favorites(
            id TEXT PRIMARY KEY
          )
        ''');
      },
    );

    return _database!;
  }

  Future<void> addFavorite(String id) async {
    final db = await database;

    await db.insert(
      'favorites',
      {'id': id},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeFavorite(String id) async {
    final db = await database;

    await db.delete(
      'favorites',
      where: 'id=?',
      whereArgs: [id],
    );
  }

  Future<bool> isFavorite(String id) async {
    final db = await database;

    final result = await db.query(
      'favorites',
      where: 'id=?',
      whereArgs: [id],
    );

    return result.isNotEmpty;
  }

  Future<List<String>> getFavorites() async {
    final db = await database;

    final result = await db.query('favorites');

    return result.map((e) => e['id'] as String).toList();
  }
}