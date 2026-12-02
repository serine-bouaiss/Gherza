import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'state/app_state.dart';
import 'theme.dart';
import 'screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  runApp(ChangeNotifierProvider.value(value: state, child: const GherzaApp()));
}

class GherzaApp extends StatelessWidget {
  const GherzaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return MaterialApp(
      title: 'Gherza',
      debugShowCheckedModeBanner: false,

      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: s.isDark ? ThemeMode.dark : ThemeMode.light,

      // English Only (LTR)
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.ltr, child: child!),

      // MainShell holds the bottom bar; it opens on the Home tab.
      home: const MainShell(),
    );
  }
}
