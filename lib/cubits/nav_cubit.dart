import 'package:flutter_bloc/flutter_bloc.dart';

/// The selected bottom tab in MainShell.
class NavCubit extends Cubit<int> {
  NavCubit() : super(home);

  static const home = 0;
  static const explore = 1;
  static const projects = 2;
  static const stash = 3;
  static const profile = 4;

  void select(int tab) => emit(tab);
}
