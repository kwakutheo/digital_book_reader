import 'package:digital_book_reader/features/catalogue/domain/book_manifest.dart';
import 'package:digital_book_reader/features/library/domain/library_query.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const books = [
    BookManifest(
      id: 'atlas',
      title: 'Atlas of Hope',
      author: 'Maria Aboagye',
      description: 'Description',
      language: 'en',
      cover: 'cover.jpg',
      thumbnail: 'thumbnail.jpg',
      preferredReadingMode: ReadingMode.reflowable,
      version: 1,
      formats: BookFormats(reflowable: 'editions/book.epub'),
      category: 'Faith',
    ),
    BookManifest(
      id: 'beacon',
      title: 'The Beacon',
      subtitle: 'A field guide',
      author: 'Daniel Mensah',
      description: 'Description',
      language: 'en',
      cover: 'cover.jpg',
      thumbnail: 'thumbnail.jpg',
      preferredReadingMode: ReadingMode.fixedPage,
      version: 1,
      formats: BookFormats(fixedPage: 'editions/book.pdf'),
      category: 'Reference',
      chapters: [BookChapter(id: 'guide', title: 'Starting in the field')],
    ),
    BookManifest(
      id: 'calling',
      title: 'Calling',
      author: 'Ada Badu',
      description: 'Description',
      language: 'en',
      cover: 'cover.jpg',
      thumbnail: 'thumbnail.jpg',
      preferredReadingMode: ReadingMode.reflowable,
      version: 1,
      formats: BookFormats(reflowable: 'editions/book.epub'),
      category: 'Faith',
    ),
  ];

  test('finds books by title, author, and subtitle', () {
    expect(queryLibraryBooks(books, searchQuery: 'beacon').single.id, 'beacon');
    expect(queryLibraryBooks(books, searchQuery: 'mensah').single.id, 'beacon');
    expect(
      queryLibraryBooks(books, searchQuery: 'field guide').single.id,
      'beacon',
    );
    expect(
      queryLibraryBooks(books, searchQuery: 'starting in the field').single.id,
      'beacon',
    );
  });

  test('filters categories and uses a stable requested sort', () {
    expect(libraryCategories(books), ['Faith', 'Reference']);
    expect(queryLibraryBooks(books, category: 'faith').map((book) => book.id), [
      'atlas',
      'calling',
    ]);
    expect(
      queryLibraryBooks(books, sort: LibrarySort.author).map((book) => book.id),
      ['calling', 'beacon', 'atlas'],
    );
  });
}
