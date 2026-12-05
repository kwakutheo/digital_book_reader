import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/book_manifest.dart';
import 'book_catalogue_repository.dart';

final assetBundleProvider = Provider<AssetBundle>((ref) => rootBundle);

final bookCatalogueRepositoryProvider = Provider<BookCatalogueRepository>((
  ref,
) {
  return BookCatalogueRepository(ref.watch(assetBundleProvider));
});

final bookCatalogueProvider = FutureProvider<List<BookManifest>>((ref) {
  return ref.watch(bookCatalogueRepositoryProvider).loadBooks();
});
