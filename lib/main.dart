import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'state/app_state.dart';
import 'theme.dart';
import 'screens/app_start.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Connect to our Firebase project (gherza-615a7) before anything uses it.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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

      // Right-to-left when Arabic is chosen on the Welcome page.
      builder: (context, child) => Directionality(
        textDirection: s.isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),

      // Splash (1 s) -> Welcome the first time -> the app (no account needed).
      home: const AppStart(),
    );
  }
}
