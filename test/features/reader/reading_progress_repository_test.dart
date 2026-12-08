import 'package:drift/native.dart';
import 'package:digital_book_reader/core/persistence/reader_database.dart';
import 'package:digital_book_reader/features/reader/data/reading_progress_repository.dart';
import 'package:digital_book_reader/features/reader/domain/reader_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ReaderDatabase database;
  late ReadingProgressRepository repository;

  setUp(() {
    database = ReaderDatabase.forTesting(NativeDatabase.memory());
    repository = ReadingProgressRepository(database);
  });

  tearDown(() => database.close());

  test('saves progress once per book and excludes completed books', () async {
    final now = DateTime(2026, 12, 5, 9);
    await repository.save(
      SavedReadingProgress(
        bookId: 'book-a',
        edition: ReaderEdition.reflowable,
        locator: 'chapter-1',
        progress: .25,
        lastReadAt: now,
      ),
    );
    await repository.save(
      SavedReadingProgress(
        bookId: 'book-a',
        edition: ReaderEdition.reflowable,
        locator: 'chapter-2',
        progress: .5,
        lastReadAt: now.add(const Duration(minutes: 1)),
      ),
    );
    await repository.save(
      SavedReadingProgress(
        bookId: 'book-b',
        edition: ReaderEdition.fixedPage,
        locator: 'page-10',
        progress: 1,
        isCompleted: true,
        lastReadAt: now,
      ),
    );

    final entries = await repository.watchContinueReading().first;
    final allEntries = await repository.watchAll().first;

    expect(entries, hasLength(1));
    expect(entries.single.bookId, 'book-a');
    expect(entries.single.locator, 'chapter-2');
    expect(entries.single.progress, .5);
    expect(allEntries.map((entry) => entry.bookId), ['book-a', 'book-b']);
  });

  test('loads progress only for its matching reading edition', () async {
    final progress = SavedReadingProgress(
      bookId: 'book-a',
      edition: ReaderEdition.reflowable,
      locator: 'epubcfi(/6/4!/4/2/10)',
      progress: .5,
      lastReadAt: DateTime(2026, 12, 5, 9),
    );
    await repository.save(progress);

    const epubSession = ReaderSession(
      bookId: 'book-a',
      title: 'Book A',
      edition: ReaderEdition.reflowable,
      assetPath: 'assets/books/book-a/editions/book.epub',
    );
    const pdfSession = ReaderSession(
      bookId: 'book-a',
      title: 'Book A',
      edition: ReaderEdition.fixedPage,
      assetPath: 'assets/books/book-a/editions/book.pdf',
    );

    expect(
      (await repository.loadForSession(epubSession))?.locator,
      progress.locator,
    );
    expect(await repository.loadForSession(pdfSession), isNull);
  });

  test('keeps independent progress per edition for the same book', () async {
    final now = DateTime(2026, 12, 5, 9);
    await repository.save(
      SavedReadingProgress(
        bookId: 'book-a',
        edition: ReaderEdition.reflowable,
        locator: 'epubcfi(/6/4!/4/2/10)',
        progress: .6,
        lastReadAt: now,
      ),
    );
    await repository.save(
      SavedReadingProgress(
        bookId: 'book-a',
        edition: ReaderEdition.fixedPage,
        locator: 'page-12',
        progress: .2,
        lastReadAt: now.add(const Duration(minutes: 2)),
      ),
    );

    const epubSession = ReaderSession(
      bookId: 'book-a',
      title: 'Book A',
      edition: ReaderEdition.reflowable,
      assetPath: 'assets/books/book-a/editions/book.epub',
    );
    const pdfSession = ReaderSession(
      bookId: 'book-a',
      title: 'Book A',
      edition: ReaderEdition.fixedPage,
      assetPath: 'assets/books/book-a/editions/book.pdf',
    );

    final loadedEpub = await repository.loadForSession(epubSession);
    final loadedPdf = await repository.loadForSession(pdfSession);
    expect(loadedEpub?.locator, 'epubcfi(/6/4!/4/2/10)');
    expect(loadedEpub?.progress, .6);
    expect(loadedPdf?.locator, 'page-12');
    expect(loadedPdf?.progress, .2);
  });
}
