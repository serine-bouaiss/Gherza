import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Opens (and on first launch creates) the local SQLite database.
///
/// Tables: projects, pins, yarns, tools.
/// Use the DAO classes (ProjectDao, PinDao, YarnDao, ToolDao) instead of
/// talking to this class directly.
class GherzaDatabase {
  GherzaDatabase._();
  static final GherzaDatabase instance = GherzaDatabase._();

  static const _fileName = 'gherza.db';
  // 2: yarns / tools store what the Stash page uses (YarnItem / ToolItem).
  static const _version = 2;

  Database? _db;
  Future<Database>? _opening;

  /// The open database (opened lazily, only once).
  Future<Database> get database => _opening ??= _openOnce();

  Future<Database> _openOnce() async {
    try {
      return _db ??= await _open();
    } catch (_) {
      _opening = null; // let the next call try again
      rethrow;
    }
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      p.join(dir, _fileName),
      version: _version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE projects (
        id          TEXT PRIMARY KEY,
        pattern_id  TEXT NOT NULL,
        started_at  TEXT NOT NULL,
        current_row INTEGER NOT NULL DEFAULT 0,
        total_rows  INTEGER NOT NULL,
        seconds     INTEGER NOT NULL DEFAULT 0,
        completed   INTEGER NOT NULL DEFAULT 0,
        step_index  INTEGER NOT NULL DEFAULT 0,
        note        TEXT NOT NULL DEFAULT ''
      )
    ''');
    batch.execute('''
      CREATE TABLE pins (
        pattern_id TEXT PRIMARY KEY,
        pinned_at  TEXT NOT NULL
      )
    ''');
    _createStashTables(batch);
    await batch.commit(noResult: true);
  }

  /// Yarns and tools as the Stash page shows them (YarnItem / ToolItem).
  /// `added_at` = microseconds since 1970, newest first.
  void _createStashTables(Batch batch) {
    batch.execute('''
      CREATE TABLE yarns (
        id         TEXT PRIMARY KEY,
        name       TEXT NOT NULL,
        color_name TEXT NOT NULL,
        color      INTEGER NOT NULL,
        weight     TEXT NOT NULL,
        quantity   REAL NOT NULL,
        unit       TEXT NOT NULL,
        added_at   INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE tools (
        id       TEXT PRIMARY KEY,
        name     TEXT NOT NULL,
        detail   TEXT NOT NULL DEFAULT '',
        quantity INTEGER NOT NULL DEFAULT 1,
        added_at INTEGER NOT NULL
      )
    ''');
  }

  /// Add a `if (oldVersion < N) { ... }` block here whenever the schema
  /// changes, and raise [_version].
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Version 1 yarns / tools were never used by the app: replace them.
      final batch = db.batch();
      batch.execute('DROP TABLE IF EXISTS yarns');
      batch.execute('DROP TABLE IF EXISTS tools');
      _createStashTables(batch);
      await batch.commit(noResult: true);
    }
  }

  /// Deletes every row (for example on log out). Tables are kept.
  Future<void> clearAll() async {
    final db = await database;
    final batch = db.batch();
    for (final t in const ['projects', 'pins', 'yarns', 'tools']) {
      batch.delete(t);
    }
    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    final db = _db;
    _db = null;
    _opening = null;
    await db?.close();
  }
}
