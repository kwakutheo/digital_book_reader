import 'package:drift/drift.dart';

import '../../../core/persistence/reader_database.dart';
import '../domain/reader_session.dart';

class ReadingHistoryEntry {
  const ReadingHistoryEntry({
    required this.id,
    required this.bookId,
    required this.openedAt,
    this.edition,
    this.locator,
    this.closedAt,
  });

  final String id;
  final String bookId;
  final ReaderEdition? edition;
  final String? locator;
  final DateTime openedAt;
  final DateTime? closedAt;
}

class ReadingHistoryRepository {
  const ReadingHistoryRepository(this._database);

  final ReaderDatabase _database;

  Stream<List<ReadingHistoryEntry>> watchRecent({int limit = 50}) {
    final query = _database.select(_database.readingHistory)
      ..orderBy([(row) => OrderingTerm.desc(row.openedAt)])
      ..limit(limit);
    return query.watch().map(
      (rows) => rows.map(_toEntry).toList(growable: false),
    );
  }

  Future<void> start(ReadingHistoryEntry entry) {
    return _database
        .into(_database.readingHistory)
        .insert(
          ReadingHistoryCompanion.insert(
            id: entry.id,
            bookId: entry.bookId,
            edition: Value(entry.edition?.name),
            locator: Value(entry.locator),
            openedAt: entry.openedAt,
            closedAt: Value(entry.closedAt),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> close(String entryId, DateTime closedAt) {
    return (_database.update(_database.readingHistory)
          ..where((row) => row.id.equals(entryId)))
        .write(ReadingHistoryCompanion(closedAt: Value(closedAt)));
  }

  ReadingHistoryEntry _toEntry(ReadingHistoryData row) {
    return ReadingHistoryEntry(
      id: row.id,
      bookId: row.bookId,
      edition: row.edition == null
          ? null
          : ReaderEdition.values.byName(row.edition!),
      locator: row.locator,
      openedAt: row.openedAt,
      closedAt: row.closedAt,
    );
  }
}
