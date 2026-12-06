import 'package:drift/drift.dart';

import '../../../core/persistence/reader_database.dart';
import '../domain/reader_session.dart';

class SavedBookmark {
  const SavedBookmark({
    required this.id,
    required this.bookId,
    required this.edition,
    required this.locator,
    required this.createdAt,
    this.label,
  });

  final String id;
  final String bookId;
  final ReaderEdition edition;
  final String locator;
  final String? label;
  final DateTime createdAt;
}

class BookmarksRepository {
  const BookmarksRepository(this._database);

  final ReaderDatabase _database;

  Stream<List<SavedBookmark>> watchBookmarks() {
    final query = _database.select(_database.bookmarks)
      ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]);
    return query.watch().map(
      (rows) => rows.map(_toSavedBookmark).toList(growable: false),
    );
  }

  Future<void> save(SavedBookmark bookmark) {
    return _database
        .into(_database.bookmarks)
        .insert(
          BookmarksCompanion.insert(
            id: bookmark.id,
            bookId: bookmark.bookId,
            edition: bookmark.edition.name,
            locator: bookmark.locator,
            label: Value(bookmark.label),
            createdAt: bookmark.createdAt,
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> remove(String bookmarkId) {
    return (_database.delete(
      _database.bookmarks,
    )..where((row) => row.id.equals(bookmarkId))).go();
  }

  SavedBookmark _toSavedBookmark(Bookmark row) {
    return SavedBookmark(
      id: row.id,
      bookId: row.bookId,
      edition: ReaderEdition.values.byName(row.edition),
      locator: row.locator,
      label: row.label,
      createdAt: row.createdAt,
    );
  }
}
