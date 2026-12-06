import 'package:digital_book_reader/features/catalogue/domain/book_manifest.dart';
import 'package:digital_book_reader/features/reader/domain/reader_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  BookManifest book({
    required ReadingMode preferred,
    String? reflowable,
    String? fixedPage,
  }) {
    return BookManifest(
      id: 'sample-book',
      title: 'Sample Book',
      author: 'Author',
      description: 'Description',
      language: 'en',
      cover: 'cover.jpg',
      thumbnail: 'thumbnail.jpg',
      preferredReadingMode: preferred,
      version: 1,
      formats: BookFormats(reflowable: reflowable, fixedPage: fixedPage),
    );
  }

  test('uses the preferred readable edition', () {
    final session = ReaderSession.fromBook(
      book(
        preferred: ReadingMode.fixedPage,
        reflowable: 'editions/book.epub',
        fixedPage: 'editions/book.pdf',
      ),
    );

    expect(session.edition, ReaderEdition.fixedPage);
    expect(session.assetPath, 'assets/books/sample-book/editions/book.pdf');
  });

  test('falls back to the available edition', () {
    final session = ReaderSession.fromBook(
      book(preferred: ReadingMode.fixedPage, reflowable: 'editions/book.epub'),
    );

    expect(session.edition, ReaderEdition.reflowable);
  });

  test('uses a compatible manual edition choice', () {
    final session = ReaderSession.fromBook(
      book(
        preferred: ReadingMode.fixedPage,
        reflowable: 'editions/book.epub',
        fixedPage: 'editions/book.pdf',
      ),
      preferredEdition: ReaderEdition.reflowable,
    );

    expect(session.edition, ReaderEdition.reflowable);
    expect(session.assetPath, 'assets/books/sample-book/editions/book.epub');
  });

  test('safely falls back when a manual edition is unavailable', () {
    final session = ReaderSession.fromBook(
      book(preferred: ReadingMode.fixedPage, fixedPage: 'editions/book.pdf'),
      preferredEdition: ReaderEdition.reflowable,
    );

    expect(session.edition, ReaderEdition.fixedPage);
  });

  test('rejects a book without a readable edition', () {
    expect(
      () => ReaderSession.fromBook(book(preferred: ReadingMode.reflowable)),
      throwsStateError,
    );
  });
}
