import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repositories/pins_repository.dart';

/// The ids of the patterns the user pinned (saved).
class PinsCubit extends Cubit<Set<String>> {
  PinsCubit(this._repo) : super(const {});

  final PinsRepository _repo;

  Future<void> load() async {
    try {
      emit(await _repo.load());
    } catch (e, st) {
      addError(e, st); // start with no pins instead of crashing
    }
  }

  bool isPinned(String patternId) => state.contains(patternId);

  Future<void> toggle(String patternId) async {
    if (isPinned(patternId)) {
      emit({...state}..remove(patternId));
      await _repo.unpin(patternId);
    } else {
      emit({...state, patternId});
      await _repo.pin(patternId);
    }
  }
}
