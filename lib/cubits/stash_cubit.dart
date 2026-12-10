import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repositories/stash_repository.dart';
import '../screens/stash/stash_models.dart';

/// The user's yarns and tools, newest first.
class StashState {
  const StashState({this.yarns = const [], this.tools = const []});

  final List<YarnItem> yarns;
  final List<ToolItem> tools;

  /// Yarn weights the user owns ("Medium (4)" -> 4), for Explore's
  /// "Only patterns I can make with my stash" filter.
  Set<int> get weights =>
      yarns.map((y) => y.weightNumber).whereType<int>().toSet();
}

class StashCubit extends Cubit<StashState> {
  StashCubit(this._repo) : super(const StashState());

  final StashRepository _repo;

  Future<void> load() async {
    try {
      emit(
        StashState(
          yarns: await _repo.loadYarns(),
          tools: await _repo.loadTools(),
        ),
      );
    } catch (e, st) {
      addError(e, st); // start with an empty stash instead of crashing
    }
  }

  // ---------- yarns ----------

  /// Add a new yarn, or put a removed one back (Undo) at its old place.
  Future<void> saveYarn(YarnItem yarn) async {
    final yarns = [...state.yarns.where((y) => y.id != yarn.id), yarn]
      ..sort((a, b) => b.addedAt.compareTo(a.addedAt));
    emit(StashState(yarns: yarns, tools: state.tools));
    await _repo.saveYarn(yarn);
  }

  Future<void> removeYarn(String id) async {
    emit(
      StashState(
        yarns: state.yarns.where((y) => y.id != id).toList(),
        tools: state.tools,
      ),
    );
    await _repo.deleteYarn(id);
  }

  // ---------- tools ----------

  /// Add a new tool, or put a removed one back (Undo) at its old place.
  Future<void> saveTool(ToolItem tool) async {
    final tools = [...state.tools.where((t) => t.id != tool.id), tool]
      ..sort((a, b) => b.addedAt.compareTo(a.addedAt));
    emit(StashState(yarns: state.yarns, tools: tools));
    await _repo.saveTool(tool);
  }

  Future<void> removeTool(String id) async {
    emit(
      StashState(
        yarns: state.yarns,
        tools: state.tools.where((t) => t.id != id).toList(),
      ),
    );
    await _repo.deleteTool(id);
  }
}
