import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/library/presentation/library_screen.dart';
import '../../features/shared/presentation/empty_destination_screen.dart';
import '../../features/shared/presentation/readen_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppDestination.library.path,
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            ReadenShell(currentPath: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: AppDestination.library.path,
            builder: (context, state) => const LibraryScreen(),
          ),
          GoRoute(
            path: AppDestination.continueReading.path,
            builder: (context, state) => const EmptyDestinationScreen(
              destination: AppDestination.continueReading,
              message: 'Your in-progress books will appear here.',
            ),
          ),
          GoRoute(
            path: AppDestination.bookmarks.path,
            builder: (context, state) => const EmptyDestinationScreen(
              destination: AppDestination.bookmarks,
              message: 'Bookmarks saved while reading will appear here.',
            ),
          ),
          GoRoute(
            path: AppDestination.history.path,
            builder: (context, state) => const EmptyDestinationScreen(
              destination: AppDestination.history,
              message: 'Recently opened books will appear here.',
            ),
          ),
          GoRoute(
            path: AppDestination.settings.path,
            builder: (context, state) => const EmptyDestinationScreen(
              destination: AppDestination.settings,
              message: 'Reading and application preferences will appear here.',
            ),
          ),
        ],
      ),
    ],
  );
});

enum AppDestination {
  library('/', 'My Library', Icons.local_library_outlined),
  continueReading(
    '/continue-reading',
    'Continue Reading',
    Icons.menu_book_outlined,
  ),
  bookmarks('/bookmarks', 'Bookmarks', Icons.bookmark_outline),
  history('/history', 'Reading History', Icons.history_outlined),
  settings('/settings', 'Settings', Icons.tune_outlined);

  const AppDestination(this.path, this.label, this.icon);

  final String path;
  final String label;
  final IconData icon;

  static AppDestination fromPath(String path) {
    return AppDestination.values.firstWhere(
      (destination) => destination.path == path,
      orElse: () => AppDestination.library,
    );
  }
}
