import '../../catalogue/domain/book_manifest.dart';

enum LibrarySort { title, author }

List<String> libraryCategories(Iterable<BookManifest> books) {
  final categories = <String>{};
  for (final book in books) {
    final category = book.category?.trim();
    if (category != null && category.isNotEmpty) {
      categories.add(category);
    }
  }
  final sorted = categories.toList(growable: false)
    ..sort(_caseInsensitiveCompare);
  return sorted;
}

List<BookManifest> queryLibraryBooks(
  Iterable<BookManifest> books, {
  String searchQuery = '',
  String? category,
  LibrarySort sort = LibrarySort.title,
}) {
  final normalizedQuery = searchQuery.trim().toLowerCase();
  final normalizedCategory = category?.trim().toLowerCase();
  final visible = [
    for (final book in books)
      if (_matchesSearch(book, normalizedQuery) &&
          _matchesCategory(book, normalizedCategory))
        book,
  ];

  visible.sort(switch (sort) {
    LibrarySort.title => (first, second) => _compareBy(
      first.title,
      second.title,
      first.id,
      second.id,
    ),
    LibrarySort.author => (first, second) => _compareBy(
      first.author,
      second.author,
      first.title,
      second.title,
    ),
  });
  return visible;
}

bool _matchesSearch(BookManifest book, String query) {
  if (query.isEmpty) {
    return true;
  }
  return book.title.toLowerCase().contains(query) ||
      book.author.toLowerCase().contains(query) ||
      (book.subtitle?.toLowerCase().contains(query) ?? false) ||
      book.chapters.any(
        (chapter) => chapter.title.toLowerCase().contains(query),
      );
}

bool _matchesCategory(BookManifest book, String? category) {
  if (category == null || category.isEmpty) {
    return true;
  }
  return book.category?.trim().toLowerCase() == category;
}

int _compareBy(
  String first,
  String second,
  String firstTieBreaker,
  String secondTieBreaker,
) {
  final primary = _caseInsensitiveCompare(first, second);
  return primary == 0
      ? _caseInsensitiveCompare(firstTieBreaker, secondTieBreaker)
      : primary;
}

int _caseInsensitiveCompare(String first, String second) {
  return first.toLowerCase().compareTo(second.toLowerCase());
}
