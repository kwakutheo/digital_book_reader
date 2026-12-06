import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/book_manifest.dart';

class BookCatalogueRepository {
  const BookCatalogueRepository(this._bundle);

  final AssetBundle _bundle;

  Future<List<BookManifest>> loadBooks() async {
    final catalogue = await _readObject('assets/books/catalogue.json');
    final bookPaths = catalogue['books'];
    if (bookPaths is! List<Object?>) {
      throw const FormatException('Catalogue field "books" must be a list.');
    }

    final manifests = await Future.wait(
      bookPaths.map((path) async {
        if (path is! String || !path.startsWith('assets/books/')) {
          throw const FormatException(
            'Every catalogue book path must be inside assets/books/.',
          );
        }
        final manifest = BookManifest.fromJson(await _readObject(path));
        final expectedPath = 'assets/books/${manifest.id}/book.json';
        if (path != expectedPath) {
          throw FormatException(
            'Book manifest "$path" must be registered as "$expectedPath".',
          );
        }
        return manifest;
      }),
    );
    manifests.sort((first, second) => first.title.compareTo(second.title));
    return manifests;
  }

  Future<Map<String, Object?>> _readObject(String assetPath) async {
    final decoded = jsonDecode(await _bundle.loadString(assetPath));
    if (decoded is! Map<String, Object?>) {
      throw FormatException('Asset "$assetPath" must contain a JSON object.');
    }
    return decoded;
  }
}
