import 'package:sqflite/sqflite.dart';

import '../../models.dart';
import 'gherza_database.dart';

/// Reads and writes the `yarns` table.
class YarnDao {
  YarnDao([GherzaDatabase? database])
      : _database = database ?? GherzaDatabase.instance;
  final GherzaDatabase _database;

  static const _table = 'yarns';

  /// All yarns, most recently added first (same order AppState uses).
  Future<List<Yarn>> getYarns() async {
    final db = await _database.database;
    final rows = await db.query(_table, orderBy: 'rowid DESC');
    return rows.map(_fromMap).toList();
  }

  /// Insert a new yarn or update it if the id already exists.
  /// (Update-then-insert keeps an edited yarn in its place in the list.)
  Future<void> saveYarn(Yarn yarn) async {
    final db = await _database.database;
    await db.transaction((txn) async {
      final updated =
          await txn.update(_table, _toMap(yarn), where: 'id = ?', whereArgs: [yarn.id]);
      if (updated == 0) {
        await txn.insert(_table, _toMap(yarn),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  Future<void> deleteYarn(String id) async {
    final db = await _database.database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Map<String, Object?> _toMap(Yarn y) => {
        'id': y.id,
        'name': y.name,
        'color_key': y.colorKey,
        'weight': y.weight,
        'grams': y.grams,
      };

  Yarn _fromMap(Map<String, Object?> m) => Yarn(
        id: m['id'] as String,
        name: m['name'] as String,
        colorKey: m['color_key'] as String,
        weight: m['weight'] as int,
        grams: m['grams'] as int,
      );
}
