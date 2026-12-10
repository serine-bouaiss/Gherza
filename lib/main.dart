import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubits/auth_cubit.dart';
import 'cubits/nav_cubit.dart';
import 'cubits/pins_cubit.dart';
import 'cubits/projects_cubit.dart';
import 'cubits/settings_cubit.dart';
import 'cubits/stash_cubit.dart';
import 'data/repositories/pins_repository.dart';
import 'data/repositories/projects_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/stash_repository.dart';
import 'firebase_options.dart';
import 'l10n.dart';
import 'screens/app_start.dart';
import 'screens/auth/auth_service.dart';
import 'theme.dart';

/// How the app is organised:
///   screens  ->  cubits (state)  ->  repositories  ->  local database
///                                                     (lib/data/local)
/// Screens read a Cubit's state and call its methods; they never save
/// anything themselves.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Connect to our Firebase project (gherza-615a7) before anything uses it.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final prefs = await SharedPreferences.getInstance();

  final settings = SettingsCubit(SettingsRepository(prefs));
  final pins = PinsCubit(PinsRepository(prefs: prefs));
  final projects = ProjectsCubit(ProjectsRepository(prefs: prefs));
  final stash = StashCubit(StashRepository());
  // Read the saved data before the first screen.
  await Future.wait([pins.load(), projects.load(), stash.load()]);

  // Accounts (Firebase). The profile keeps the level and language up to date.
  final auth = AuthCubit(AuthService.instance);
  void useSettings(SettingsState s) =>
      auth.useSettings(level: s.level, lang: s.lang);
  useSettings(settings.state);
  settings.stream
      .distinct((a, b) => a.level == b.level && a.lang == b.lang)
      .listen(useSettings);

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: settings),
        BlocProvider(create: (_) => NavCubit()),
        BlocProvider.value(value: pins),
        BlocProvider.value(value: projects),
        BlocProvider.value(value: stash),
        BlocProvider.value(value: auth),
      ],
      child: const GherzaApp(),
    ),
  );
}

class GherzaApp extends StatelessWidget {
  const GherzaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final (isDark, lang) = context.select(
      (SettingsCubit c) => (c.state.isDark, c.state.lang),
    );
    return MaterialApp(
      title: 'Gherza',
      debugShowCheckedModeBanner: false,

      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,

      // The language for every page, and right-to-left when it is Arabic.
      builder: (context, child) => LangScope(
        lang: lang,
        child: Directionality(
          textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
      ),

      // Splash (1 s) -> Welcome the first time -> the app (no account needed).
      home: const AppStart(),
    );
  }
}
