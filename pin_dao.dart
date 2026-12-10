import 'package:sqflite/sqflite.dart';

import 'gherza_database.dart';

/// Reads and writes the `pins` table (saved patterns, by pattern id).
class PinDao {
  PinDao([GherzaDatabase? database])
      : _database = database ?? GherzaDatabase.instance;
  final GherzaDatabase _database;

  static const _table = 'pins';

  /// Ids of all pinned patterns.
  Future<Set<String>> getPins() async {
    final db = await _database.database;
    final rows = await db.query(_table, orderBy: 'pinned_at DESC');
    return rows.map((r) => r['pattern_id'] as String).toSet();
  }

  Future<bool> isPinned(String patternId) async {
    final db = await _database.database;
    final rows = await db.query(_table,
        where: 'pattern_id = ?', whereArgs: [patternId], limit: 1);
    return rows.isNotEmpty;
  }

  /// Pin a pattern (does nothing if it is already pinned).
  Future<void> savePin(String patternId) async {
    final db = await _database.database;
    await db.insert(
      _table,
      {'pattern_id': patternId, 'pinned_at': DateTime.now().toIso8601String()},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> deletePin(String patternId) async {
    final db = await _database.database;
    await db.delete(_table, where: 'pattern_id = ?', whereArgs: [patternId]);
  }
}
