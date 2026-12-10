import 'package:sqflite/sqflite.dart';

import '../../models.dart';
import 'gherza_database.dart';

/// Reads and writes the `projects` table.
class ProjectDao {
  ProjectDao([GherzaDatabase? database])
      : _database = database ?? GherzaDatabase.instance;
  final GherzaDatabase _database;

  static const _table = 'projects';

  /// All projects, newest first (same order AppState uses).
  Future<List<Project>> getProjects() async {
    final db = await _database.database;
    final rows = await db.query(_table, orderBy: 'started_at DESC');
    return rows.map(_fromMap).toList();
  }

  Future<Project?> getProject(String id) async {
    final db = await _database.database;
    final rows = await db.query(_table, where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : _fromMap(rows.first);
  }

  /// Insert a new project or update it if the id already exists.
  Future<void> saveProject(Project project) async {
    final db = await _database.database;
    await db.insert(_table, _toMap(project),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteProject(String id) async {
    final db = await _database.database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Map<String, Object?> _toMap(Project p) => {
        'id': p.id,
        'pattern_id': p.patternId,
        'started_at': p.startedAt.toIso8601String(),
        'current_row': p.currentRow,
        'total_rows': p.totalRows,
        'seconds': p.seconds,
        'completed': p.completed ? 1 : 0,
        'step_index': p.stepIndex,
        'note': p.note,
      };

  Project _fromMap(Map<String, Object?> m) => Project(
        id: m['id'] as String,
        patternId: m['pattern_id'] as String,
        startedAt: DateTime.parse(m['started_at'] as String),
        currentRow: m['current_row'] as int,
        totalRows: m['total_rows'] as int,
        seconds: m['seconds'] as int,
        completed: (m['completed'] as int) == 1,
        stepIndex: m['step_index'] as int,
        note: m['note'] as String,
      );
}
