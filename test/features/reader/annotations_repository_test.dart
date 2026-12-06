import 'package:drift/native.dart';
import 'package:digital_book_reader/core/persistence/reader_database.dart';
import 'package:digital_book_reader/features/reader/data/annotations_repository.dart';
import 'package:digital_book_reader/features/reader/domain/reader_annotation.dart';
import 'package:digital_book_reader/features/reader/domain/reader_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ReaderDatabase database;
  late AnnotationsRepository repository;

  setUp(() {
    database = ReaderDatabase.forTesting(NativeDatabase.memory());
    repository = AnnotationsRepository(database);
  });

  tearDown(() => database.close());

  test('stores, scopes, and removes durable annotations', () async {
    final firstTime = DateTime(2026, 12, 5, 9);
    await repository.save(
      SavedAnnotation(
        id: 'highlight-a',
        bookId: 'book-a',
        edition: ReaderEdition.reflowable,
        type: ReaderAnnotationType.highlight,
        locator: 'epubcfi(/6/4!/4/2/10)',
        selectedText: 'A durable highlighted passage.',
        color: '#D6B779',
        createdAt: firstTime,
      ),
    );
    await repository.save(
      SavedAnnotation(
        id: 'note-b',
        bookId: 'book-b',
        edition: ReaderEdition.fixedPage,
        type: ReaderAnnotationType.note,
        locator: 'page=10&rect=20,30,140,55',
        note: 'Review this chapter.',
        createdAt: firstTime.add(const Duration(minutes: 1)),
        updatedAt: firstTime.add(const Duration(minutes: 2)),
      ),
    );

    final allAnnotations = await repository.watchAnnotations().first;
    expect(allAnnotations.map((item) => item.id), ['note-b', 'highlight-a']);

    final bookAAnnotations = await repository
        .watchAnnotations(bookId: 'book-a')
        .first;
    expect(bookAAnnotations, hasLength(1));
    expect(
      bookAAnnotations.single.selectedText,
      'A durable highlighted passage.',
    );
    expect(bookAAnnotations.single.color, '#D6B779');

    await repository.remove('highlight-a');
    expect((await repository.watchAnnotations().first).single.id, 'note-b');
  });
}
