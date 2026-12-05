import 'dart:convert';

import 'package:digital_book_reader/features/catalogue/data/book_catalogue_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'loads manifests registered in the catalogue and sorts them by title',
    () async {
      final repository = BookCatalogueRepository(
        _TestAssetBundle({
          'assets/books/catalogue.json': jsonEncode({
            'version': 1,
            'books': [
              'assets/books/zebra/book.json',
              'assets/books/alpha/book.json',
            ],
          }),
          'assets/books/zebra/book.json': _manifestJson(
            id: 'zebra',
            title: 'Zebra',
          ),
          'assets/books/alpha/book.json': _manifestJson(
            id: 'alpha',
            title: 'Alpha',
          ),
        }),
      );

      final books = await repository.loadBooks();

      expect(books.map((book) => book.id), ['alpha', 'zebra']);
      expect(
        books.singleWhere((book) => book.id == 'alpha').formats.hasBothFormats,
        isTrue,
      );
    },
  );

  test(
    'rejects a catalogue path outside the registered book directory',
    () async {
      final repository = BookCatalogueRepository(
        _TestAssetBundle({
          'assets/books/catalogue.json': jsonEncode({
            'version': 1,
            'books': ['assets/unregistered/book.json'],
          }),
        }),
      );

      expect(repository.loadBooks, throwsFormatException);
    },
  );
}

String _manifestJson({required String id, required String title}) {
  return jsonEncode({
    'id': id,
    'title': title,
    'author': 'Author',
    'description': 'Description',
    'language': 'en',
    'cover': 'cover.jpg',
    'thumbnail': 'thumbnail.jpg',
    'preferredReadingMode': 'reflowable',
    'version': 1,
    'formats': {
      'reflowable': 'editions/book.epub',
      'fixedPage': 'editions/book.pdf',
    },
  });
}

class _TestAssetBundle extends CachingAssetBundle {
  _TestAssetBundle(this.assets);

  final Map<String, String> assets;

  @override
  Future<ByteData> load(String key) async {
    final value = assets[key];
    if (value == null) {
      throw StateError('Missing test asset: $key');
    }
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(value)));
  }
}
