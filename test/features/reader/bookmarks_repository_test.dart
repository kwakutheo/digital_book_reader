import 'package:drift/native.dart';
import 'package:digital_book_reader/core/persistence/reader_database.dart';
import 'package:digital_book_reader/features/reader/data/bookmarks_repository.dart';
import 'package:digital_book_reader/features/reader/domain/reader_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ReaderDatabase database;
  late BookmarksRepository repository;

  setUp(() {
    database = ReaderDatabase.forTesting(NativeDatabase.memory());
    repository = BookmarksRepository(database);
  });

  tearDown(() => database.close());

  test('saves, orders, and removes bookmarks', () async {
    final initialTime = DateTime(2026, 12, 5, 9);
    await repository.save(
      SavedBookmark(
        id: 'first',
        bookId: 'book-a',
        edition: ReaderEdition.reflowable,
        locator: 'chapter-1',
        createdAt: initialTime,
      ),
    );
    await repository.save(
      SavedBookmark(
        id: 'second',
        bookId: 'book-b',
        edition: ReaderEdition.fixedPage,
        locator: 'page-10',
        label: 'Important section',
        createdAt: initialTime.add(const Duration(minutes: 1)),
      ),
    );

    expect((await repository.watchBookmarks().first).map((item) => item.id), [
      'second',
      'first',
    ]);

    await repository.remove('second');
    expect((await repository.watchBookmarks().first).single.id, 'first');
  });
}
