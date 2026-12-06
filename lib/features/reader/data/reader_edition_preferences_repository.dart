import 'package:drift/drift.dart';

import '../../../core/persistence/reader_database.dart';
import '../domain/reader_edition_preference.dart';

class ReaderEditionPreferencesRepository {
  const ReaderEditionPreferencesRepository(this._database);

  static const _keyPrefix = 'reader.edition.';
  static final _bookIdPattern = RegExp(r'^[a-z0-9][a-z0-9_-]*$');

  final ReaderDatabase _database;

  Future<ReaderEditionPreference> load(String bookId) async {
    final query = _database.select(_database.readerPreferences)
      ..where((row) => row.key.equals(_keyFor(bookId)));
    final saved = await query.getSingleOrNull();
    return ReaderEditionPreference.fromStoredValue(saved?.value);
  }

  Future<void> save(String bookId, ReaderEditionPreference preference) {
    return _database
        .into(_database.readerPreferences)
        .insert(
          ReaderPreferencesCompanion.insert(
            key: _keyFor(bookId),
            value: preference.name,
            updatedAt: DateTime.now(),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  String _keyFor(String bookId) {
    if (!_bookIdPattern.hasMatch(bookId)) {
      throw ArgumentError.value(bookId, 'bookId', 'must be a stable book id');
    }
    return '$_keyPrefix$bookId';
  }
}
