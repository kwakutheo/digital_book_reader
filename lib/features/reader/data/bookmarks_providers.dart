import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/database_provider.dart';
import 'bookmarks_repository.dart';

final bookmarksRepositoryProvider = Provider<BookmarksRepository>((ref) {
  return BookmarksRepository(ref.watch(readerDatabaseProvider));
});

final bookmarksProvider = StreamProvider<List<SavedBookmark>>((ref) {
  return ref.watch(bookmarksRepositoryProvider).watchBookmarks();
});
