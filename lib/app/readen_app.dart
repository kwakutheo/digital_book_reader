import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/routing/app_router.dart';
import '../core/theme/readen_theme.dart';
import '../features/settings/data/app_preferences_providers.dart';

class ReadenApp extends ConsumerWidget {
  const ReadenApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    final themeMode = ref
        .watch(appThemeModeProvider)
        .when(
          data: (mode) => mode,
          loading: () => ThemeMode.system,
          error: (error, stackTrace) => ThemeMode.system,
        );
    return MaterialApp.router(
      title: 'READEN',
      debugShowCheckedModeBanner: false,
      theme: ReadenTheme.light(),
      darkTheme: ReadenTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
