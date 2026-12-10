import 'package:flutter/painting.dart' show Color;
import 'package:sqflite/sqflite.dart';

import '../../screens/stash/stash_models.dart';
import 'gherza_database.dart';

/// Reads and writes the `yarns` table (the Stash page's yarns).
class YarnDao {
  YarnDao([GherzaDatabase? database])
    : _database = database ?? GherzaDatabase.instance;
  final GherzaDatabase _database;

  static const _table = 'yarns';

  /// All yarns, most recently added first (same order as the Stash page).
  Future<List<YarnItem>> getYarns() async {
    final db = await _database.database;
    final rows = await db.query(_table, orderBy: 'added_at DESC');
    return rows.map(_fromMap).toList();
  }

  /// Insert a new yarn or update it if the id already exists.
  /// Saving a deleted yarn again (Undo) brings it back at its old place,
  /// because the list is ordered by `added_at`.
  Future<void> saveYarn(YarnItem yarn) async {
    final db = await _database.database;
    await db.insert(
      _table,
      _toMap(yarn),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteYarn(String id) async {
    final db = await _database.database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Map<String, Object?> _toMap(YarnItem y) => {
    'id': y.id,
    'name': y.name,
    'color_name': y.colorName,
    'color': y.color.toARGB32(),
    'weight': y.weight,
    'quantity': y.quantity,
    'unit': y.unit,
    'added_at': y.addedAt.microsecondsSinceEpoch,
  };

  YarnItem _fromMap(Map<String, Object?> m) => YarnItem(
    id: m['id'] as String,
    name: m['name'] as String,
    colorName: m['color_name'] as String,
    color: Color(m['color'] as int),
    weight: m['weight'] as String,
    quantity: (m['quantity'] as num).toDouble(),
    unit: m['unit'] as String,
    addedAt: DateTime.fromMicrosecondsSinceEpoch(m['added_at'] as int),
  );
}
