import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/routing/app_router.dart';
import '../core/theme/readen_theme.dart';

class ReadenApp extends ConsumerWidget {
  const ReadenApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'READEN',
      debugShowCheckedModeBanner: false,
      theme: ReadenTheme.light(),
      darkTheme: ReadenTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
