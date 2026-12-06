import 'package:drift/drift.dart';

import '../../../core/persistence/reader_database.dart';
import '../domain/reader_annotation.dart';
import '../domain/reader_session.dart';

/// A durable annotation that can be restored by a renderer using [locator].
class SavedAnnotation {
  const SavedAnnotation({
    required this.id,
    required this.bookId,
    required this.edition,
    required this.type,
    required this.locator,
    required this.createdAt,
    this.selectedText,
    this.color,
    this.note,
    this.updatedAt,
  });

  final String id;
  final String bookId;
  final ReaderEdition edition;
  final ReaderAnnotationType type;
  final String locator;
  final String? selectedText;
  final String? color;
  final String? note;
  final DateTime createdAt;
  final DateTime? updatedAt;
}

class AnnotationsRepository {
  const AnnotationsRepository(this._database);

  final ReaderDatabase _database;

  Stream<List<SavedAnnotation>> watchAnnotations({String? bookId}) {
    final query = _database.select(_database.annotations);
    if (bookId != null) {
      query.where((row) => row.bookId.equals(bookId));
    }
    query.orderBy([(row) => OrderingTerm.desc(row.createdAt)]);
    return query.watch().map(
      (rows) => rows.map(_toSavedAnnotation).toList(growable: false),
    );
  }

  Future<void> save(SavedAnnotation annotation) {
    return _database
        .into(_database.annotations)
        .insert(
          AnnotationsCompanion.insert(
            id: annotation.id,
            bookId: annotation.bookId,
            edition: annotation.edition.name,
            type: annotation.type.name,
            locator: annotation.locator,
            selectedText: Value(annotation.selectedText),
            color: Value(annotation.color),
            note: Value(annotation.note),
            createdAt: annotation.createdAt,
            updatedAt: Value(annotation.updatedAt),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> remove(String annotationId) {
    return (_database.delete(
      _database.annotations,
    )..where((row) => row.id.equals(annotationId))).go();
  }

  SavedAnnotation _toSavedAnnotation(Annotation row) {
    return SavedAnnotation(
      id: row.id,
      bookId: row.bookId,
      edition: ReaderEdition.values.byName(row.edition),
      type: ReaderAnnotationType.values.byName(row.type),
      locator: row.locator,
      selectedText: row.selectedText,
      color: row.color,
      note: row.note,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
