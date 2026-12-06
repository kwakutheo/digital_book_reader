import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/database_provider.dart';
import 'reading_history_repository.dart';

final readingHistoryRepositoryProvider = Provider<ReadingHistoryRepository>((
  ref,
) {
  return ReadingHistoryRepository(ref.watch(readerDatabaseProvider));
});

final readingHistoryProvider = StreamProvider<List<ReadingHistoryEntry>>((ref) {
  return ref.watch(readingHistoryRepositoryProvider).watchRecent();
});
