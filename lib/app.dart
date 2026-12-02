import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/storage/prefs.dart';
import 'core/theme/app_theme.dart';
import 'shell/splash_screen.dart';

class PausaAtivaRoot extends StatelessWidget {
  const PausaAtivaRoot({
    required this.prefs,
    this.overrides = const [],
    super.key,
  });

  final SharedPreferences prefs;

  /// Firebase e notificações entram aqui no `main`; os testes trocam por
  /// versões que não saem do processo.
  final List<Override> overrides;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs), ...overrides],
      child: const PausaAtivaApp(),
    );
  }
}

class PausaAtivaApp extends StatelessWidget {
  const PausaAtivaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PausaAtiva',
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      home: const SplashScreen(),
    );
  }
}
