import 'package:digital_book_reader/features/reader/domain/reader_engine.dart';
import 'package:digital_book_reader/features/reader/domain/reader_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = EpubJsReaderEngine();

  test('enables the EPUB.js renderer only for reflowable sessions', () {
    expect(
      engine.supports(
        const ReaderSession(
          bookId: 'epub-book',
          title: 'An EPUB',
          edition: ReaderEdition.reflowable,
          assetPath: 'assets/books/epub-book/editions/reflowable.epub',
        ),
      ),
      ReaderEngineStatus.ready,
    );
    expect(
      engine.supports(
        const ReaderSession(
          bookId: 'pdf-book',
          title: 'A PDF',
          edition: ReaderEdition.fixedPage,
          assetPath: 'assets/books/pdf-book/editions/fixed.pdf',
        ),
      ),
      ReaderEngineStatus.unavailable,
    );
  });
}
