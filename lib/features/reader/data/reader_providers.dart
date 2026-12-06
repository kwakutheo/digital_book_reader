import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/reader_engine.dart';
import 'annotations_providers.dart';
import 'bookmarks_providers.dart';
import 'reader_activity_coordinator.dart';
import 'reading_history_providers.dart';
import 'reading_progress_providers.dart';

final readerEngineProvider = Provider<ReaderEngine>((ref) {
  return const EpubJsReaderEngine();
});

final readerActivityCoordinatorProvider = Provider<ReaderActivityCoordinator>((
  ref,
) {
  return ReaderActivityCoordinator(
    progressRepository: ref.watch(readingProgressRepositoryProvider),
    bookmarksRepository: ref.watch(bookmarksRepositoryProvider),
    annotationsRepository: ref.watch(annotationsRepositoryProvider),
    historyRepository: ref.watch(readingHistoryRepositoryProvider),
  );
});
