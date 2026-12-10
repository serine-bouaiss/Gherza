import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repositories/settings_repository.dart';

/// Theme, language, skill level, notification choices, and whether the
/// Welcome page was already shown.
class SettingsState {
  const SettingsState({
    this.isDark = false,
    this.lang = 'en',
    this.onboarded = false,
    this.level = 0,
    this.rowReminders = true,
    this.newPatterns = false,
  });

  final bool isDark;
  final String lang; // 'en' or 'ar'
  final bool onboarded; // Welcome page done
  final int level; // 0 beginner, 1 intermediate, 2 advanced
  final bool rowReminders; // Settings > Notifications
  final bool newPatterns;

  bool get isArabic => lang == 'ar';

  SettingsState copyWith({
    bool? isDark,
    String? lang,
    bool? onboarded,
    int? level,
    bool? rowReminders,
    bool? newPatterns,
  }) => SettingsState(
    isDark: isDark ?? this.isDark,
    lang: lang ?? this.lang,
    onboarded: onboarded ?? this.onboarded,
    level: level ?? this.level,
    rowReminders: rowReminders ?? this.rowReminders,
    newPatterns: newPatterns ?? this.newPatterns,
  );
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repo)
    : super(
        SettingsState(
          isDark: _repo.isDark,
          lang: _repo.lang,
          onboarded: _repo.onboarded,
          level: _repo.level,
          rowReminders: _repo.rowReminders,
          newPatterns: _repo.newPatterns,
        ),
      );

  final SettingsRepository _repo;

  void setDark(bool v) {
    emit(state.copyWith(isDark: v));
    _repo.setDark(v);
  }

  void setLang(String lang) {
    emit(state.copyWith(lang: lang));
    _repo.setLang(lang);
  }

  void setLevel(int level) {
    emit(state.copyWith(level: level));
    _repo.setLevel(level);
  }

  void setRowReminders(bool v) {
    emit(state.copyWith(rowReminders: v));
    _repo.setRowReminders(v);
  }

  void setNewPatterns(bool v) {
    emit(state.copyWith(newPatterns: v));
    _repo.setNewPatterns(v);
  }

  /// The Welcome page is shown only until this is called.
  void finishOnboarding() {
    emit(state.copyWith(onboarded: true));
    _repo.setOnboarded(true);
  }
}
