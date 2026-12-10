import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/sample_data.dart';
import '../models.dart';
import '../screens/auth/auth_service.dart';
import '../screens/stash/stash_store.dart';

/// The single place that holds all the app data.
/// Screens listen to this state and update it through its methods.
/// its methods. Everything is saved on the phone (offline-first).
class AppState extends ChangeNotifier {
  late SharedPreferences _prefs;

  bool isDark = false;
  String lang = 'en'; // 'en' or 'ar'
  String userName = '';
  int tab = 0; // selected bottom tab
  bool onboarded = false;
  int userLevel = 0; // 0 beginner, 1 intermediate, 2 advanced
  bool rowReminders = true; // Settings > Notifications
  bool newPatterns = false;

  final Set<String> pins = {};
  final List<Project> projects = [];
  final List<Yarn> yarns = [];
  final List<String> tools = [];

  String? runningProjectId;
  Timer? _ticker;
  int _tickCount = 0;

  bool get isArabic => lang == 'ar';

  /// Logged in = signed in with Hind's AuthService (screens/auth).
  bool get isLoggedIn => AuthService.instance.isSignedIn;

  // ---------- load / save ----------
  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    isDark = _prefs.getBool('dark') ?? false;
    lang = _prefs.getString('lang') ?? 'en';
    userName = _prefs.getString('name') ?? '';
    onboarded = _prefs.getBool('onboarded') ?? false;
    userLevel = _prefs.getInt('level') ?? 0;
    rowReminders = _prefs.getBool('row_reminders') ?? true;
    newPatterns = _prefs.getBool('new_patterns') ?? false;
    pins.addAll(_prefs.getStringList('pins') ?? []);
    tools.addAll(_prefs.getStringList('tools') ?? []);

    final p = _prefs.getString('projects');
    if (p != null) {
      projects.addAll(
        (jsonDecode(p) as List).map(
          (e) => Project.fromJson(e as Map<String, dynamic>),
        ),
      );
    }
    final y = _prefs.getString('yarns');
    if (y != null) {
      yarns.addAll(
        (jsonDecode(y) as List).map(
          (e) => Yarn.fromJson(e as Map<String, dynamic>),
        ),
      );
    }
  }

  void _save() {
    _prefs.setStringList('pins', pins.toList());
    _prefs.setStringList('tools', tools);
    _prefs.setString(
      'projects',
      jsonEncode(projects.map((e) => e.toJson()).toList()),
    );
    _prefs.setString(
      'yarns',
      jsonEncode(yarns.map((e) => e.toJson()).toList()),
    );
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  // ---------- settings ----------

  void setTab(int i) {
    tab = i;
    notifyListeners();
  }

  void setDark(bool v) {
    isDark = v;
    _prefs.setBool('dark', v);
    notifyListeners();
  }

  void setLang(String l) {
    lang = l; // 'en' or 'ar'
    _prefs.setString('lang', l);
    notifyListeners();
  }

  void setName(String n) {
    userName = n;
    _prefs.setString('name', n);
    notifyListeners();
  }

  void setLevel(int l) {
    userLevel = l;
    _prefs.setInt('level', l);
    notifyListeners();
  }

  void setRowReminders(bool v) {
    rowReminders = v;
    _prefs.setBool('row_reminders', v);
    notifyListeners();
  }

  void setNewPatterns(bool v) {
    newPatterns = v;
    _prefs.setBool('new_patterns', v);
    notifyListeners();
  }

  void finishOnboarding() {
    onboarded = true;
    _prefs.setBool('onboarded', true);
    notifyListeners();
  }

  // ---------- pins (saved patterns) ----------

  bool isPinned(String id) => pins.contains(id);

  void togglePin(String id) {
    if (!pins.remove(id)) pins.add(id);
    _changed();
  }

  /// Patterns sorted so that categories the user pinned come first,
  /// then easier patterns first.
  List<CrochetPattern> forYou() {
    final cats = pins
        .map((id) => patternById(id)?.category)
        .whereType<String>()
        .toSet();
    final list = [...samplePatterns];
    list.sort((a, b) {
      final sa = cats.contains(a.category) ? 0 : 1;
      final sb = cats.contains(b.category) ? 0 : 1;
      if (sa != sb) return sa.compareTo(sb);
      return (a.level - userLevel).abs().compareTo((b.level - userLevel).abs());
    });
    return list;
  }

  // ---------- projects ----------

  List<Project> get inProgress => projects.where((p) => !p.completed).toList();
  List<Project> get done => projects.where((p) => p.completed).toList();
  Project? get currentProject {
    final l = inProgress;
    return l.isEmpty ? null : l.first;
  }

  /// Returns false if this pattern is already in progress.
  bool startProject(CrochetPattern pattern) {
    if (projects.any((p) => p.patternId == pattern.id && !p.completed)) {
      return false;
    }
    projects.insert(
      0,
      Project(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        patternId: pattern.id,
        startedAt: DateTime.now(),
        totalRows: pattern.rows,
      ),
    );
    _changed();
    return true;
  }

  void incRow(Project p) {
    if (p.currentRow < p.totalRows) {
      p.currentRow++;
      _changed();
    }
  }

  void decRow(Project p) {
    if (p.currentRow > 0) {
      p.currentRow--;
      _changed();
    }
  }

  void resetRow(Project p) {
    p.currentRow = 0;
    _changed();
  }

  void setStep(Project p, int i, int max) {
    p.stepIndex = i < 0 ? 0 : (i > max - 1 ? max - 1 : i);
    _changed();
  }

  void setNote(Project p, String v) {
    p.note = v;
    _save();
  }

  void toggleTimer(Project p) {
    if (runningProjectId == p.id) {
      _stopTimer();
    } else {
      _stopTimer();
      runningProjectId = p.id;
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        p.seconds++;
        _tickCount++;
        if (_tickCount % 10 == 0) _save(); // save every 10 seconds
        notifyListeners();
      });
    }
    _changed();
  }

  void _stopTimer() {
    _ticker?.cancel();
    _ticker = null;
    runningProjectId = null;
  }

  void completeProject(Project p) {
    if (runningProjectId == p.id) _stopTimer();
    p.completed = true;
    _changed();
  }

  void deleteProject(Project p) {
    if (runningProjectId == p.id) _stopTimer();
    projects.remove(p);
    _changed();
  }

  // ---------- stash ----------

  /// Yarn weights in the Stash page (Hind's StashStore), used by Explore's
  /// "Only patterns I can make with my stash" filter. "Medium (4)" -> 4.
  Set<int> get stashWeights => StashStore.instance.yarns
      .map((y) => RegExp(r'\((\d+)\)').firstMatch(y.weight)?.group(1))
      .whereType<String>()
      .map(int.parse)
      .toSet();

  void addYarn(String name, String colorKey, int weight, int grams) {
    yarns.insert(
      0,
      Yarn(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        colorKey: colorKey,
        weight: weight,
        grams: grams,
      ),
    );
    _changed();
  }

  void deleteYarn(Yarn y) {
    yarns.remove(y);
    _changed();
  }

  void addTool(String name) {
    tools.add(name);
    _changed();
  }

  void removeTool(String name) {
    tools.remove(name);
    _changed();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
