import 'package:drift/native.dart';
import 'package:digital_book_reader/core/persistence/reader_database.dart';
import 'package:digital_book_reader/features/settings/data/reader_data_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ReaderDatabase database;
  late ReaderDataRepository repository;

  setUp(() {
    database = ReaderDatabase.forTesting(NativeDatabase.memory());
    repository = ReaderDataRepository(database);
  });

  tearDown(() => database.close());

  test('clears reading activity but keeps reader preferences', () async {
    final timestamp = DateTime(2026, 12, 6, 9);
    await database.batch((batch) {
      batch.insert(
        database.readerPreferences,
        ReaderPreferencesCompanion.insert(
          key: 'appearance.themeMode',
          value: 'dark',
          updatedAt: timestamp,
        ),
      );
      batch.insert(
        database.readingProgress,
        ReadingProgressCompanion.insert(
          bookId: 'book-a',
          edition: 'reflowable',
          locator: 'epubcfi(/6/4)',
          progress: .5,
          lastReadAt: timestamp,
        ),
      );
      batch.insert(
        database.bookmarks,
        BookmarksCompanion.insert(
          id: 'bookmark-a',
          bookId: 'book-a',
          edition: 'reflowable',
          locator: 'epubcfi(/6/4)',
          createdAt: timestamp,
        ),
      );
      batch.insert(
        database.annotations,
        AnnotationsCompanion.insert(
          id: 'annotation-a',
          bookId: 'book-a',
          edition: 'reflowable',
          type: 'highlight',
          locator: 'epubcfi(/6/4)',
          createdAt: timestamp,
        ),
      );
      batch.insert(
        database.readingHistory,
        ReadingHistoryCompanion.insert(
          id: 'history-a',
          bookId: 'book-a',
          openedAt: timestamp,
        ),
      );
    });

    await repository.clearReadingActivity();

    expect(await database.select(database.readingProgress).get(), isEmpty);
    expect(await database.select(database.bookmarks).get(), isEmpty);
    expect(await database.select(database.annotations).get(), isEmpty);
    expect(await database.select(database.readingHistory).get(), isEmpty);
    expect(
      (await database.select(database.readerPreferences).get()).single.value,
      'dark',
    );
  });
}
