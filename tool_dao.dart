import 'package:sqflite/sqflite.dart';

import 'gherza_database.dart';

/// Reads and writes the `tools` table (hooks, needles, markers...).
/// AppState keeps tools as a list of names, so a tool here is just its name.
class ToolDao {
  ToolDao([GherzaDatabase? database])
      : _database = database ?? GherzaDatabase.instance;
  final GherzaDatabase _database;

  static const _table = 'tools';

  /// All tool names, in the order they were added.
  Future<List<String>> getTools() async {
    final db = await _database.database;
    final rows = await db.query(_table, orderBy: 'rowid ASC');
    return rows.map((r) => r['name'] as String).toList();
  }

  /// Add a tool (does nothing if a tool with this name already exists).
  Future<void> saveTool(String name) async {
    final db = await _database.database;
    await db.insert(_table, {'name': name},
        conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> deleteTool(String name) async {
    final db = await _database.database;
    await db.delete(_table, where: 'name = ?', whereArgs: [name]);
  }
}
