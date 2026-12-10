// Tests for the Cubits and the local database they save to.
// Run with: flutter test
//
// They use a real SQLite database on the computer (sqflite_common_ffi),
// so no phone or emulator is needed.
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_test/flutter_test.dart';
import 'package:gherza_mvp2/cubits/pins_cubit.dart';
import 'package:gherza_mvp2/cubits/projects_cubit.dart';
import 'package:gherza_mvp2/cubits/settings_cubit.dart';
import 'package:gherza_mvp2/cubits/stash_cubit.dart';
import 'package:gherza_mvp2/data/local/gherza_database.dart';
import 'package:gherza_mvp2/data/repositories/pins_repository.dart';
import 'package:gherza_mvp2/data/repositories/projects_repository.dart';
import 'package:gherza_mvp2/data/repositories/settings_repository.dart';
import 'package:gherza_mvp2/data/repositories/stash_repository.dart';
import 'package:gherza_mvp2/data/sample_data.dart';
import 'package:gherza_mvp2/screens/stash/stash_models.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

YarnItem yarn(String id, DateTime addedAt, {String weight = 'Medium (4)'}) =>
    YarnItem(
      id: id,
      name: 'Yarn $id',
      colorName: 'Pink',
      color: const Color(0xFFE8A7C0),
      weight: weight,
      quantity: 100,
      unit: 'g',
      addedAt: addedAt,
    );

ToolItem tool(String id, DateTime addedAt) =>
    ToolItem(id: id, name: 'Tool $id', addedAt: addedAt);

Future<String> dbPath() async => '${await getDatabasesPath()}/gherza.db';

void main() {
  late SharedPreferences prefs;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    await GherzaDatabase.instance.clearAll();
  });

  tearDownAll(() async {
    await GherzaDatabase.instance.close();
    await deleteDatabase(await dbPath());
  });

  group('SettingsCubit', () {
    test('reads saved settings and saves changes', () async {
      SharedPreferences.setMockInitialValues({'lang': 'ar', 'dark': true});
      prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(SettingsRepository(prefs));

      expect(cubit.state.isArabic, isTrue);
      expect(cubit.state.isDark, isTrue);
      expect(cubit.state.onboarded, isFalse);

      cubit
        ..setLang('en')
        ..setLevel(2)
        ..finishOnboarding();
      expect(cubit.state.lang, 'en');
      expect(prefs.getString('lang'), 'en');
      expect(prefs.getInt('level'), 2);
      expect(prefs.getBool('onboarded'), isTrue);
    });
  });

  group('PinsCubit', () {
    test('pins are saved and loaded again', () async {
      final cubit = PinsCubit(PinsRepository(prefs: prefs));
      await cubit.load();
      await cubit.toggle('bag');
      await cubit.toggle('toy');
      await cubit.toggle('bag'); // unpin
      expect(cubit.state, {'toy'});

      final reopened = PinsCubit(PinsRepository(prefs: prefs));
      await reopened.load();
      expect(reopened.state, {'toy'});
    });

    test(
      'pins from the old version are copied into the database once',
      () async {
        SharedPreferences.setMockInitialValues({
          'pins': ['bag', 'hat'],
        });
        prefs = await SharedPreferences.getInstance();
        final cubit = PinsCubit(PinsRepository(prefs: prefs));
        await cubit.load();
        expect(cubit.state, {'bag', 'hat'});
        expect(prefs.getStringList('pins'), isNull); // old copy removed
      },
    );
  });

  group('ProjectsCubit', () {
    final pattern = samplePatterns.first;

    test('start a project (only once while in progress)', () async {
      final cubit = ProjectsCubit(ProjectsRepository(prefs: prefs));
      await cubit.load();
      expect(await cubit.start(pattern), isTrue);
      expect(await cubit.start(pattern), isFalse);
      expect(cubit.state.inProgress, hasLength(1));
      expect(cubit.state.current!.patternId, pattern.id);
      await cubit.close();
    });

    test('row counter, steps and notes are kept in range and saved', () async {
      final cubit = ProjectsCubit(ProjectsRepository(prefs: prefs));
      await cubit.start(pattern);
      final id = cubit.state.current!.id;

      await cubit.decRow(id); // already 0: stays 0
      expect(cubit.state.byId(id)!.currentRow, 0);
      for (var i = 0; i < pattern.rows + 3; i++) {
        await cubit.incRow(id);
      }
      expect(cubit.state.byId(id)!.currentRow, pattern.rows); // not above
      await cubit.setStep(id, 99, 4);
      expect(cubit.state.byId(id)!.stepIndex, 3); // last step
      await cubit.setNote(id, 'blue yarn');
      await cubit.close();

      final reopened = ProjectsCubit(ProjectsRepository(prefs: prefs));
      await reopened.load();
      final p = reopened.state.byId(id)!;
      expect(
        [p.currentRow, p.stepIndex, p.note],
        [pattern.rows, 3, 'blue yarn'],
      );
      await reopened.close();
    });

    test('timer counts seconds and saves them when paused', () async {
      final cubit = ProjectsCubit(ProjectsRepository(prefs: prefs));
      await cubit.start(pattern);
      final id = cubit.state.current!.id;

      await cubit.toggleTimer(id);
      expect(cubit.state.runningId, id);
      await Future<void>.delayed(const Duration(milliseconds: 2300));
      await cubit.toggleTimer(id); // pause
      expect(cubit.state.runningId, isNull);
      final seconds = cubit.state.byId(id)!.seconds;
      expect(seconds, greaterThanOrEqualTo(2));
      await cubit.close();

      final reopened = ProjectsCubit(ProjectsRepository(prefs: prefs));
      await reopened.load();
      expect(reopened.state.byId(id)!.seconds, seconds);
      await reopened.close();
    });

    test('complete and delete', () async {
      final cubit = ProjectsCubit(ProjectsRepository(prefs: prefs));
      await cubit.start(pattern);
      final id = cubit.state.current!.id;
      await cubit.complete(id);
      expect(cubit.state.done, hasLength(1));
      expect(cubit.state.current, isNull);
      expect(await cubit.start(pattern), isTrue); // can start it again
      await cubit.delete(id);
      expect(cubit.state.byId(id), isNull);
      await cubit.close();
    });

    test(
      'projects from the old version are copied into the database once',
      () async {
        SharedPreferences.setMockInitialValues({
          'projects':
              '[{"id":"old1","patternId":"${pattern.id}",'
              '"startedAt":"2026-01-02T00:00:00.000","currentRow":5,'
              '"totalRows":40,"seconds":60,"completed":false}]',
        });
        prefs = await SharedPreferences.getInstance();
        final cubit = ProjectsCubit(ProjectsRepository(prefs: prefs));
        await cubit.load();
        expect(cubit.state.byId('old1')!.currentRow, 5);
        expect(prefs.getString('projects'), isNull);
        await cubit.close();
      },
    );
  });

  group('StashCubit', () {
    test('newest first, Undo puts an item back in place, saved', () async {
      final cubit = StashCubit(StashRepository());
      await cubit.load();
      final t0 = DateTime(2026, 1, 1);
      await cubit.saveYarn(yarn('a', t0));
      await cubit.saveYarn(yarn('b', t0.add(const Duration(days: 1))));
      await cubit.saveYarn(
        yarn('c', t0.add(const Duration(days: 2)), weight: 'Bulky (5)'),
      );
      expect(cubit.state.yarns.map((y) => y.id), ['c', 'b', 'a']);
      expect(cubit.state.weights, {4, 5});

      final removed = cubit.state.yarns[1];
      await cubit.removeYarn(removed.id);
      expect(cubit.state.yarns.map((y) => y.id), ['c', 'a']);
      await cubit.saveYarn(removed); // Undo
      expect(cubit.state.yarns.map((y) => y.id), ['c', 'b', 'a']);

      await cubit.saveTool(tool('hook', t0));
      await cubit.saveTool(tool('markers', t0.add(const Duration(hours: 1))));
      await cubit.removeTool('hook');

      final reopened = StashCubit(StashRepository());
      await reopened.load();
      expect(reopened.state.yarns.map((y) => y.id), ['c', 'b', 'a']);
      expect(reopened.state.yarns.first.color, const Color(0xFFE8A7C0));
      expect(reopened.state.tools.map((t) => t.id), ['markers']);
    });
  });

  test('database version 1 is upgraded without losing projects or pins', () async {
    await GherzaDatabase.instance.close();
    final path = await dbPath();
    await deleteDatabase(path);

    // Hind's first version of the database.
    final v1 = await openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE projects (id TEXT PRIMARY KEY, '
          'pattern_id TEXT NOT NULL, started_at TEXT NOT NULL, '
          'current_row INTEGER NOT NULL DEFAULT 0, total_rows INTEGER NOT NULL, '
          'seconds INTEGER NOT NULL DEFAULT 0, completed INTEGER NOT NULL DEFAULT 0, '
          "step_index INTEGER NOT NULL DEFAULT 0, note TEXT NOT NULL DEFAULT '')",
        );
        await db.execute(
          'CREATE TABLE pins (pattern_id TEXT PRIMARY KEY, '
          'pinned_at TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE yarns (id TEXT PRIMARY KEY, '
          'name TEXT NOT NULL, color_key TEXT NOT NULL, '
          'weight INTEGER NOT NULL, grams INTEGER NOT NULL)',
        );
        await db.execute('CREATE TABLE tools (name TEXT PRIMARY KEY)');
      },
    );
    await v1.insert('projects', {
      'id': 'p1',
      'pattern_id': samplePatterns.first.id,
      'started_at': '2026-01-01T00:00:00.000',
      'total_rows': 40,
    });
    await v1.insert('pins', {'pattern_id': 'bag', 'pinned_at': '2026'});
    await v1.close();

    final projects = ProjectsCubit(ProjectsRepository());
    await projects.load();
    expect(projects.state.byId('p1'), isNotNull);
    await projects.close();

    final pins = PinsCubit(PinsRepository());
    await pins.load();
    expect(pins.state, {'bag'});

    final stash = StashCubit(StashRepository());
    await stash.saveYarn(yarn('new', DateTime(2026)));
    await stash.load();
    expect(stash.state.yarns.single.id, 'new');
  });
}
