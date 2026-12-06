import '../../../core/persistence/reader_database.dart';

/// Manages reader-owned data that a person may explicitly remove on-device.
///
/// Application and reader-display preferences are intentionally retained.
class ReaderDataRepository {
  const ReaderDataRepository(this._database);

  final ReaderDatabase _database;

  Future<void> clearReadingActivity() {
    return _database.transaction(() async {
      await _database.delete(_database.readingProgress).go();
      await _database.delete(_database.bookmarks).go();
      await _database.delete(_database.annotations).go();
      await _database.delete(_database.readingHistory).go();
    });
  }
}
