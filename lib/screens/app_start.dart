import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/settings_cubit.dart';
import '../theme.dart';
import 'auth/welcome_page.dart';
import 'main_shell.dart';

/// What the app shows when it opens:
/// 1. the pink splash for 1 second,
/// 2. the Welcome page the first time (language, skill level, account),
/// 3. the app (MainShell) after that, even without an account.
class AppStart extends StatefulWidget {
  const AppStart({super.key});

  @override
  State<AppStart> createState() => _AppStartState();
}

class _AppStartState extends State<AppStart> {
  bool _splash = true;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(
      const Duration(seconds: 1),
      () => setState(() => _splash = false),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onboarded = context.select((SettingsCubit c) => c.state.onboarded);
    final Widget page = _splash
        ? const SplashScreen()
        : (onboarded ? const MainShell() : const WelcomePage());
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: page,
    );
  }
}

/// Pink screen with the white G.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dustyPink,
      body: Center(
        child: Image.asset(
          'assets/images/logo_g.png',
          height: 120,
          color: Colors.white,
          colorBlendMode: BlendMode.srcIn,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}
