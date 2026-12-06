import 'package:drift/drift.dart';

import '../../../core/persistence/reader_database.dart';
import '../domain/reader_session.dart';

class SavedReadingProgress {
  const SavedReadingProgress({
    required this.bookId,
    required this.edition,
    required this.locator,
    required this.progress,
    required this.lastReadAt,
    this.displayLocation,
    this.isCompleted = false,
  });

  final String bookId;
  final ReaderEdition edition;
  final String locator;
  final String? displayLocation;
  final double progress;
  final bool isCompleted;
  final DateTime lastReadAt;
}

class ReadingProgressRepository {
  const ReadingProgressRepository(this._database);

  final ReaderDatabase _database;

  Stream<List<SavedReadingProgress>> watchAll() {
    final query = _database.select(_database.readingProgress)
      ..orderBy([(row) => OrderingTerm.desc(row.lastReadAt)]);
    return query.watch().map(
      (rows) => rows.map(_toSavedProgress).toList(growable: false),
    );
  }

  Stream<List<SavedReadingProgress>> watchContinueReading() {
    final query = _database.select(_database.readingProgress)
      ..where((row) => row.isCompleted.equals(false))
      ..orderBy([(row) => OrderingTerm.desc(row.lastReadAt)]);
    return query.watch().map(
      (rows) => rows.map(_toSavedProgress).toList(growable: false),
    );
  }

  Future<void> save(SavedReadingProgress progress) {
    return _database
        .into(_database.readingProgress)
        .insert(
          ReadingProgressCompanion.insert(
            bookId: progress.bookId,
            edition: progress.edition.name,
            locator: progress.locator,
            displayLocation: Value(progress.displayLocation),
            progress: progress.progress.clamp(0, 1).toDouble(),
            isCompleted: Value(progress.isCompleted),
            lastReadAt: progress.lastReadAt,
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<SavedReadingProgress?> loadForSession(ReaderSession session) async {
    final query = _database.select(_database.readingProgress)
      ..where((row) => row.bookId.equals(session.bookId))
      ..where((row) => row.edition.equals(session.edition.name));
    final saved = await query.getSingleOrNull();
    return saved == null ? null : _toSavedProgress(saved);
  }

  SavedReadingProgress _toSavedProgress(ReadingProgressData row) {
    return SavedReadingProgress(
      bookId: row.bookId,
      edition: ReaderEdition.values.byName(row.edition),
      locator: row.locator,
      displayLocation: row.displayLocation,
      progress: row.progress,
      isCompleted: row.isCompleted,
      lastReadAt: row.lastReadAt,
    );
  }
}
