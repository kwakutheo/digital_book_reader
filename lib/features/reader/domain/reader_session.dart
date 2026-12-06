import '../../catalogue/domain/book_manifest.dart';

enum ReaderEdition { reflowable, fixedPage }

class ReaderSession {
  const ReaderSession({
    required this.bookId,
    required this.title,
    required this.edition,
    required this.assetPath,
  });

  final String bookId;
  final String title;
  final ReaderEdition edition;
  final String assetPath;

  factory ReaderSession.fromBook(
    BookManifest book, {
    ReaderEdition? preferredEdition,
  }) {
    final edition = switch (preferredEdition) {
      ReaderEdition.reflowable when book.formats.reflowable != null =>
        ReaderEdition.reflowable,
      ReaderEdition.fixedPage when book.formats.fixedPage != null =>
        ReaderEdition.fixedPage,
      _ => _automaticEdition(book),
    };
    final relativeAssetPath = switch (edition) {
      ReaderEdition.reflowable => book.formats.reflowable!,
      ReaderEdition.fixedPage => book.formats.fixedPage!,
    };
    return ReaderSession(
      bookId: book.id,
      title: book.title,
      edition: edition,
      assetPath: 'assets/books/${book.id}/$relativeAssetPath',
    );
  }

  static ReaderEdition _automaticEdition(BookManifest book) {
    return switch (book.preferredReadingMode) {
      ReadingMode.reflowable when book.formats.reflowable != null =>
        ReaderEdition.reflowable,
      ReadingMode.fixedPage when book.formats.fixedPage != null =>
        ReaderEdition.fixedPage,
      _ when book.formats.reflowable != null => ReaderEdition.reflowable,
      _ when book.formats.fixedPage != null => ReaderEdition.fixedPage,
      _ => throw StateError('Book ${book.id} has no readable edition.'),
    };
  }
}
