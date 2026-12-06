import 'package:drift/native.dart';
import 'package:digital_book_reader/core/persistence/reader_database.dart';
import 'package:digital_book_reader/features/reader/data/reading_history_repository.dart';
import 'package:digital_book_reader/features/reader/domain/reader_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ReaderDatabase database;
  late ReadingHistoryRepository repository;

  setUp(() {
    database = ReaderDatabase.forTesting(NativeDatabase.memory());
    repository = ReadingHistoryRepository(database);
  });

  tearDown(() => database.close());

  test('records recent openings and closes an entry', () async {
    final openedAt = DateTime(2026, 12, 5, 9);
    await repository.start(
      ReadingHistoryEntry(
        id: 'session-a',
        bookId: 'book-a',
        edition: ReaderEdition.reflowable,
        locator: 'chapter-1',
        openedAt: openedAt,
      ),
    );
    await repository.start(
      ReadingHistoryEntry(
        id: 'session-b',
        bookId: 'book-b',
        openedAt: openedAt.add(const Duration(minutes: 1)),
      ),
    );
    await repository.close(
      'session-a',
      openedAt.add(const Duration(minutes: 4)),
    );

    final entries = await repository.watchRecent().first;
    expect(entries.map((entry) => entry.id), ['session-b', 'session-a']);
    expect(entries.last.closedAt, openedAt.add(const Duration(minutes: 4)));
  });
}
