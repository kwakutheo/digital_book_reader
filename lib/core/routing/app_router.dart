import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/library/presentation/book_detail_screen.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/reader/presentation/readen_reader_screen.dart';
import '../../features/reader/presentation/continue_reading_screen.dart';
import '../../features/reader/presentation/bookmarks_screen.dart';
import '../../features/reader/presentation/reading_history_screen.dart';
import '../../features/reader/domain/reader_session.dart';
import '../../features/settings/presentation/settings_screen.dart';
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
            path: '/books/:bookId',
            builder: (context, state) =>
                BookDetailScreen(bookId: state.pathParameters['bookId']!),
          ),
          GoRoute(
            path: AppDestination.continueReading.path,
            builder: (context, state) => const ContinueReadingScreen(),
          ),
          GoRoute(
            path: AppDestination.bookmarks.path,
            builder: (context, state) => const BookmarksScreen(),
          ),
          GoRoute(
            path: AppDestination.history.path,
            builder: (context, state) => const ReadingHistoryScreen(),
          ),
          GoRoute(
            path: AppDestination.settings.path,
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/books/:bookId/read',
        builder: (context, state) => ReadenReaderScreen(
          bookId: state.pathParameters['bookId']!,
          requestedEdition: _readerEditionFromQuery(
            state.uri.queryParameters['edition'],
          ),
          initialLocator: state.uri.queryParameters['locator'],
        ),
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

ReaderEdition? _readerEditionFromQuery(String? value) {
  for (final edition in ReaderEdition.values) {
    if (edition.name == value) {
      return edition;
    }
  }
  return null;
}
