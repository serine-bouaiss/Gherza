import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repositories/projects_repository.dart';
import '../models.dart';

/// All projects, and which one's timer is running (at most one).
class ProjectsState {
  const ProjectsState({this.projects = const [], this.runningId});

  final List<Project> projects; // newest first
  final String? runningId;

  List<Project> get inProgress => projects.where((p) => !p.completed).toList();
  List<Project> get done => projects.where((p) => p.completed).toList();

  /// The project shown on Home (the newest one in progress).
  Project? get current {
    for (final p in projects) {
      if (!p.completed) return p;
    }
    return null;
  }

  Project? byId(String id) {
    for (final p in projects) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Time spent on all projects, for the Profile page.
  int get totalSeconds => projects.fold(0, (sum, p) => sum + p.seconds);
}

/// Projects: start, row counter, steps, notes, timer, complete, delete.
/// Every change is saved in the local database.
class ProjectsCubit extends Cubit<ProjectsState> {
  ProjectsCubit(this._repo) : super(const ProjectsState());

  final ProjectsRepository _repo;
  Timer? _ticker;
  int _ticks = 0;

  Future<void> load() async {
    try {
      emit(ProjectsState(projects: await _repo.load()));
    } catch (e, st) {
      addError(e, st); // start with no projects instead of crashing
    }
  }

  /// Returns false if this pattern is already in progress.
  Future<bool> start(CrochetPattern pattern) async {
    if (state.inProgress.any((p) => p.patternId == pattern.id)) return false;
    final now = DateTime.now();
    final project = Project(
      id: now.microsecondsSinceEpoch.toString(),
      patternId: pattern.id,
      startedAt: now,
      totalRows: pattern.rows,
    );
    emit(
      ProjectsState(
        projects: [project, ...state.projects],
        runningId: state.runningId,
      ),
    );
    await _repo.save(project);
    return true;
  }

  Future<void> incRow(String id) => _update(id, (p) {
    return p.currentRow < p.totalRows
        ? p.copyWith(currentRow: p.currentRow + 1)
        : p;
  });

  Future<void> decRow(String id) => _update(id, (p) {
    return p.currentRow > 0 ? p.copyWith(currentRow: p.currentRow - 1) : p;
  });

  Future<void> resetRow(String id) =>
      _update(id, (p) => p.copyWith(currentRow: 0));

  /// Moves to step [index] (kept between 0 and [stepCount] - 1).
  Future<void> setStep(String id, int index, int stepCount) =>
      _update(id, (p) => p.copyWith(stepIndex: index.clamp(0, stepCount - 1)));

  Future<void> setNote(String id, String note) =>
      _update(id, (p) => p.copyWith(note: note));

  /// Start or pause a project's timer. Starting one pauses any other.
  Future<void> toggleTimer(String id) async {
    final wasRunning = state.runningId;
    await _stopTimer();
    if (wasRunning == id) return; // it was running: now paused

    emit(ProjectsState(projects: state.projects, runningId: id));
    _ticks = 0;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _ticks++;
      // Save every 10 seconds; the screen updates every second.
      _update(
        id,
        (p) => p.copyWith(seconds: p.seconds + 1),
        save: _ticks % 10 == 0,
      );
    });
  }

  Future<void> complete(String id) async {
    if (state.runningId == id) await _stopTimer();
    await _update(id, (p) => p.copyWith(completed: true));
  }

  Future<void> delete(String id) async {
    if (state.runningId == id) await _stopTimer();
    emit(
      ProjectsState(
        projects: state.projects.where((p) => p.id != id).toList(),
        runningId: state.runningId,
      ),
    );
    await _repo.delete(id);
  }

  /// Stops the running timer and saves that project's time.
  Future<void> _stopTimer() async {
    final id = state.runningId;
    _ticker?.cancel();
    _ticker = null;
    if (id == null) return;
    if (!isClosed) emit(ProjectsState(projects: state.projects));
    final p = state.byId(id);
    if (p != null) await _repo.save(p);
  }

  /// Replaces one project with [change](project), shows it, and saves it.
  Future<void> _update(
    String id,
    Project Function(Project) change, {
    bool save = true,
  }) async {
    if (isClosed) return;
    final i = state.projects.indexWhere((p) => p.id == id);
    if (i < 0) return;
    final updated = change(state.projects[i]);
    if (identical(updated, state.projects[i])) return; // nothing changed
    final list = [...state.projects]..[i] = updated;
    emit(ProjectsState(projects: list, runningId: state.runningId));
    if (save) await _repo.save(updated);
  }

  @override
  Future<void> close() async {
    await _stopTimer(); // keep the seconds counted so far
    return super.close();
  }
}
