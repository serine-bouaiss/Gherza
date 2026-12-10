import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

import '../../models.dart';
import '../local/project_dao.dart';

/// Where projects are saved: the local SQLite database (Hind's ProjectDao).
///
/// sqflite has no web version: on web the app still runs, but projects
/// are only kept until the page is closed.
class ProjectsRepository {
  ProjectsRepository({ProjectDao? dao, SharedPreferences? prefs})
    : _dao = dao ?? ProjectDao(),
      _prefs = prefs;
  final ProjectDao _dao;
  final SharedPreferences? _prefs;

  /// All projects, newest first.
  Future<List<Project>> load() async {
    if (kIsWeb) return [];
    await _importOldData();
    return _dao.getProjects();
  }

  /// Insert or update.
  Future<void> save(Project project) async {
    if (kIsWeb) return;
    await _dao.saveProject(project);
  }

  Future<void> delete(String id) async {
    if (kIsWeb) return;
    await _dao.deleteProject(id);
  }

  /// Older versions of the app saved projects in SharedPreferences.
  /// Copy them into the database once, then remove the old copy.
  Future<void> _importOldData() async {
    final prefs = _prefs;
    final old = prefs?.getString('projects');
    if (prefs == null || old == null) return;
    for (final e in jsonDecode(old) as List) {
      await _dao.saveProject(Project.fromJson(e as Map<String, dynamic>));
    }
    await prefs.remove('projects');
  }
}
