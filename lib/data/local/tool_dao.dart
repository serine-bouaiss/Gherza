import 'package:sqflite/sqflite.dart';

import '../../screens/stash/stash_models.dart';
import 'gherza_database.dart';

/// Reads and writes the `tools` table (hooks, needles, markers...).
class ToolDao {
  ToolDao([GherzaDatabase? database])
    : _database = database ?? GherzaDatabase.instance;
  final GherzaDatabase _database;

  static const _table = 'tools';

  /// All tools, most recently added first (same order as the Stash page).
  Future<List<ToolItem>> getTools() async {
    final db = await _database.database;
    final rows = await db.query(_table, orderBy: 'added_at DESC');
    return rows.map(_fromMap).toList();
  }

  /// Insert a new tool or update it if the id already exists
  /// (Undo saves a deleted tool again, back at its old place).
  Future<void> saveTool(ToolItem tool) async {
    final db = await _database.database;
    await db.insert(
      _table,
      _toMap(tool),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteTool(String id) async {
    final db = await _database.database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Map<String, Object?> _toMap(ToolItem t) => {
    'id': t.id,
    'name': t.name,
    'detail': t.detail,
    'quantity': t.quantity,
    'added_at': t.addedAt.microsecondsSinceEpoch,
  };

  ToolItem _fromMap(Map<String, Object?> m) => ToolItem(
    id: m['id'] as String,
    name: m['name'] as String,
    detail: m['detail'] as String,
    quantity: m['quantity'] as int,
    addedAt: DateTime.fromMicrosecondsSinceEpoch(m['added_at'] as int),
  );
}
