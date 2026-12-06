import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/database_provider.dart';
import 'reading_progress_repository.dart';

final readingProgressRepositoryProvider = Provider<ReadingProgressRepository>((
  ref,
) {
  return ReadingProgressRepository(ref.watch(readerDatabaseProvider));
});

final continueReadingProvider = StreamProvider<List<SavedReadingProgress>>((
  ref,
) {
  return ref.watch(readingProgressRepositoryProvider).watchContinueReading();
});

final readingProgressProvider = StreamProvider<List<SavedReadingProgress>>((
  ref,
) {
  return ref.watch(readingProgressRepositoryProvider).watchAll();
});
