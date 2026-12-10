import 'package:flutter/foundation.dart' show kIsWeb;

import '../../screens/stash/stash_models.dart';
import '../local/tool_dao.dart';
import '../local/yarn_dao.dart';

/// Where the stash (yarns and tools) is saved: the local SQLite database.
/// On web nothing is saved (sqflite has no web version).
class StashRepository {
  StashRepository({YarnDao? yarns, ToolDao? tools})
    : _yarns = yarns ?? YarnDao(),
      _tools = tools ?? ToolDao();
  final YarnDao _yarns;
  final ToolDao _tools;

  Future<List<YarnItem>> loadYarns() async =>
      kIsWeb ? <YarnItem>[] : _yarns.getYarns();

  Future<List<ToolItem>> loadTools() async =>
      kIsWeb ? <ToolItem>[] : _tools.getTools();

  Future<void> saveYarn(YarnItem yarn) async {
    if (!kIsWeb) await _yarns.saveYarn(yarn);
  }

  Future<void> deleteYarn(String id) async {
    if (!kIsWeb) await _yarns.deleteYarn(id);
  }

  Future<void> saveTool(ToolItem tool) async {
    if (!kIsWeb) await _tools.saveTool(tool);
  }

  Future<void> deleteTool(String id) async {
    if (!kIsWeb) await _tools.deleteTool(id);
  }
}
