import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

import '../local/pin_dao.dart';

/// Where pinned patterns are saved: the local SQLite database (PinDao).
/// On web nothing is saved (sqflite has no web version).
class PinsRepository {
  PinsRepository({PinDao? dao, SharedPreferences? prefs})
    : _dao = dao ?? PinDao(),
      _prefs = prefs;
  final PinDao _dao;
  final SharedPreferences? _prefs;

  /// Ids of the pinned patterns.
  Future<Set<String>> load() async {
    if (kIsWeb) return {};
    await _importOldData();
    return _dao.getPins();
  }

  Future<void> pin(String patternId) async {
    if (kIsWeb) return;
    await _dao.savePin(patternId);
  }

  Future<void> unpin(String patternId) async {
    if (kIsWeb) return;
    await _dao.deletePin(patternId);
  }

  /// Older versions of the app saved pins in SharedPreferences.
  /// Copy them into the database once, then remove the old copy.
  Future<void> _importOldData() async {
    final prefs = _prefs;
    final old = prefs?.getStringList('pins');
    if (prefs == null || old == null) return;
    for (final id in old) {
      await _dao.savePin(id);
    }
    await prefs.remove('pins');
  }
}
