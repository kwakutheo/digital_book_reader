import '../domain/reader_annotation.dart';
import '../domain/reader_location.dart';
import '../domain/reader_session.dart';
import 'annotations_repository.dart';
import 'bookmarks_repository.dart';
import 'reading_history_repository.dart';
import 'reading_progress_repository.dart';

class ReaderActivityCoordinator {
  const ReaderActivityCoordinator({
    required ReadingProgressRepository progressRepository,
    required BookmarksRepository bookmarksRepository,
    required AnnotationsRepository annotationsRepository,
    required ReadingHistoryRepository historyRepository,
  }) : _progressRepository = progressRepository,
       _bookmarksRepository = bookmarksRepository,
       _annotationsRepository = annotationsRepository,
       _historyRepository = historyRepository;

  final ReadingProgressRepository _progressRepository;
  final BookmarksRepository _bookmarksRepository;
  final AnnotationsRepository _annotationsRepository;
  final ReadingHistoryRepository _historyRepository;

  Future<void> begin(
    ReaderSession session,
    ReaderSessionHandle handle, {
    ReaderLocation? restoredLocation,
  }) {
    return _historyRepository.start(
      ReadingHistoryEntry(
        id: handle.id,
        bookId: session.bookId,
        edition: session.edition,
        locator: restoredLocation?.locator,
        openedAt: handle.openedAt,
      ),
    );
  }

  Future<void> saveProgress(ReaderSession session, ReaderLocation location) {
    return _progressRepository.save(
      SavedReadingProgress(
        bookId: session.bookId,
        edition: session.edition,
        locator: location.locator,
        displayLocation: location.displayLocation,
        progress: location.boundedProgress,
        isCompleted: location.isComplete,
        lastReadAt: DateTime.now(),
      ),
    );
  }

  /// Returns a saved location only when it belongs to the opened edition.
  ///
  /// EPUB CFIs and PDF page locators are not interchangeable, so changing a
  /// book's selected edition deliberately starts without a restored location.
  Future<ReaderLocation?> restoreLocation(ReaderSession session) async {
    final saved = await _progressRepository.loadForSession(session);
    if (saved == null) {
      return null;
    }
    return ReaderLocation(
      locator: saved.locator,
      displayLocation: saved.displayLocation,
      progress: saved.progress,
    );
  }

  Future<void> addBookmark(
    ReaderSession session,
    ReaderBookmarkRequest request,
  ) {
    return _bookmarksRepository.save(
      SavedBookmark(
        id: request.id,
        bookId: session.bookId,
        edition: session.edition,
        locator: request.location.locator,
        label: request.label ?? request.location.displayLocation,
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> addAnnotation(
    ReaderSession session,
    ReaderAnnotationRequest request,
  ) {
    return _annotationsRepository.save(
      SavedAnnotation(
        id: request.id,
        bookId: session.bookId,
        edition: session.edition,
        type: request.type,
        locator: request.location.locator,
        selectedText: request.selectedText,
        color: request.color,
        note: request.note,
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> close(
    ReaderSession session,
    ReaderSessionHandle handle,
    ReaderSessionClose close,
  ) async {
    if (close.location case final location?) {
      await saveProgress(session, location);
    }
    await _historyRepository.close(handle.id, close.closedAt);
  }
}
