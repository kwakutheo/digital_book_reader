import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalogue/data/catalogue_providers.dart';
import '../../catalogue/domain/book_manifest.dart';
import '../domain/library_query.dart';

final librarySearchQueryProvider =
    NotifierProvider<LibrarySearchQueryController, String>(
      LibrarySearchQueryController.new,
    );

final libraryCategoryFilterProvider =
    NotifierProvider<LibraryCategoryFilterController, String?>(
      LibraryCategoryFilterController.new,
    );

final librarySortProvider =
    NotifierProvider<LibrarySortController, LibrarySort>(
      LibrarySortController.new,
    );

class LibrarySearchQueryController extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

class LibraryCategoryFilterController extends Notifier<String?> {
  @override
  String? build() => null;

  void setCategory(String? category) => state = category;
}

class LibrarySortController extends Notifier<LibrarySort> {
  @override
  LibrarySort build() => LibrarySort.title;

  void setSort(LibrarySort sort) => state = sort;
}

final libraryVisibleBooksProvider = Provider<AsyncValue<List<BookManifest>>>((
  ref,
) {
  final searchQuery = ref.watch(librarySearchQueryProvider);
  final category = ref.watch(libraryCategoryFilterProvider);
  final sort = ref.watch(librarySortProvider);
  return ref
      .watch(bookCatalogueProvider)
      .whenData(
        (books) => queryLibraryBooks(
          books,
          searchQuery: searchQuery,
          category: category,
          sort: sort,
        ),
      );
});

final libraryCategoriesProvider = Provider<AsyncValue<List<String>>>((ref) {
  return ref.watch(bookCatalogueProvider).whenData(libraryCategories);
});
