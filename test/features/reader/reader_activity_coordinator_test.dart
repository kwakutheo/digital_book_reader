import 'package:drift/native.dart';
import 'package:digital_book_reader/core/persistence/reader_database.dart';
import 'package:digital_book_reader/features/reader/data/annotations_repository.dart';
import 'package:digital_book_reader/features/reader/data/bookmarks_repository.dart';
import 'package:digital_book_reader/features/reader/data/reader_activity_coordinator.dart';
import 'package:digital_book_reader/features/reader/data/reading_history_repository.dart';
import 'package:digital_book_reader/features/reader/data/reading_progress_repository.dart';
import 'package:digital_book_reader/features/reader/domain/reader_annotation.dart';
import 'package:digital_book_reader/features/reader/domain/reader_location.dart';
import 'package:digital_book_reader/features/reader/domain/reader_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ReaderDatabase database;
  late ReaderActivityCoordinator coordinator;

  const session = ReaderSession(
    bookId: 'book-a',
    title: 'Book A',
    edition: ReaderEdition.reflowable,
    assetPath: 'assets/books/book-a/editions/book.epub',
  );

  setUp(() {
    database = ReaderDatabase.forTesting(NativeDatabase.memory());
    coordinator = ReaderActivityCoordinator(
      progressRepository: ReadingProgressRepository(database),
      bookmarksRepository: BookmarksRepository(database),
      annotationsRepository: AnnotationsRepository(database),
      historyRepository: ReadingHistoryRepository(database),
    );
  });

  tearDown(() => database.close());

  test('persists renderer activity using durable locators', () async {
    final handle = ReaderSessionHandle(
      id: 'session-a',
      openedAt: DateTime(2026, 12, 5, 9),
    );
    const location = ReaderLocation(
      locator: 'epubcfi(/6/4!/4/2/10)',
      displayLocation: 'Chapter 2',
      progress: .5,
    );

    await coordinator.begin(session, handle);
    await coordinator.addBookmark(
      session,
      const ReaderBookmarkRequest(id: 'bookmark-a', location: location),
    );
    await coordinator.addAnnotation(
      session,
      const ReaderAnnotationRequest(
        id: 'annotation-a',
        type: ReaderAnnotationType.highlight,
        location: location,
        selectedText: 'A saved highlight.',
      ),
    );
    await coordinator.close(
      session,
      handle,
      ReaderSessionClose(
        location: location,
        closedAt: DateTime(2026, 12, 5, 9, 10),
      ),
    );

    final progress = await ReadingProgressRepository(
      database,
    ).watchContinueReading().first;
    final bookmarks = await BookmarksRepository(
      database,
    ).watchBookmarks().first;
    final annotations = await AnnotationsRepository(
      database,
    ).watchAnnotations(bookId: session.bookId).first;
    final history = await ReadingHistoryRepository(
      database,
    ).watchRecent().first;

    expect(progress.single.locator, location.locator);
    expect(bookmarks.single.label, 'Chapter 2');
    expect(annotations.single.locator, location.locator);
    expect(annotations.single.selectedText, 'A saved highlight.');
    expect(history.single.closedAt, DateTime(2026, 12, 5, 9, 10));

    final restored = await coordinator.restoreLocation(session);
    expect(restored?.locator, location.locator);
    expect(restored?.displayLocation, 'Chapter 2');
    expect(restored?.progress, .5);

    const fixedPageSession = ReaderSession(
      bookId: 'book-a',
      title: 'Book A',
      edition: ReaderEdition.fixedPage,
      assetPath: 'assets/books/book-a/editions/book.pdf',
    );
    expect(await coordinator.restoreLocation(fixedPageSession), isNull);
  });

  test('closing without a location closes history without overwriting progress', () async {
    const initialLocation = ReaderLocation(
      locator: 'epubcfi(/6/4!/4/2/10)',
      displayLocation: 'Page 5 of 10',
      progress: .5,
    );
    await coordinator.saveProgress(session, initialLocation);

    final handle = ReaderSessionHandle(
      id: 'session-aborted',
      openedAt: DateTime(2026, 12, 5, 10),
    );
    await coordinator.begin(session, handle, restoredLocation: initialLocation);
    await coordinator.close(
      session,
      handle,
      ReaderSessionClose(closedAt: DateTime(2026, 12, 5, 10, 1)),
    );

    final restored = await coordinator.restoreLocation(session);
    expect(restored?.locator, initialLocation.locator);
    expect(restored?.progress, .5);

    final history = await ReadingHistoryRepository(
      database,
    ).watchRecent().first;
    expect(history.single.id, 'session-aborted');
    expect(history.single.closedAt, DateTime(2026, 12, 5, 10, 1));
  });
}
