import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../catalogue/data/catalogue_providers.dart';
import '../../catalogue/domain/book_manifest.dart';
import '../data/bookmarks_providers.dart';
import '../data/bookmarks_repository.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(bookmarksProvider);
    final catalogue = ref.watch(bookCatalogueProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bookmarks', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 10),
            Text(
              'Your saved places, ready when you are.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 32),
            Expanded(
              child: bookmarks.when(
                data: (entries) => catalogue.when(
                  data: (books) => entries.isEmpty
                      ? const _EmptyBookmarks()
                      : _BookmarksList(entries: entries, books: books),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) => const _CatalogueUnavailable(),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => const _BookmarksUnavailable(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookmarksList extends ConsumerWidget {
  const _BookmarksList({required this.entries, required this.books});

  final List<SavedBookmark> entries;
  final List<BookManifest> books;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksById = {for (final book in books) book.id: book};
    return ListView.separated(
      itemCount: entries.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final book = booksById[entry.bookId];
        if (book == null) {
          return const SizedBox.shrink();
        }
        return Card(
          child: ListTile(
            onTap: () => context.go(
              Uri(
                path: '/books/${book.id}/read',
                queryParameters: {
                  'edition': entry.edition.name,
                  'locator': entry.locator,
                },
              ).toString(),
            ),
            leading: const Icon(Icons.bookmark),
            title: Text(entry.label ?? book.title),
            subtitle: entry.label == null ? null : Text(book.title),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Remove bookmark',
              onPressed: () =>
                  ref.read(bookmarksRepositoryProvider).remove(entry.id),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyBookmarks extends StatelessWidget {
  const _EmptyBookmarks();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Bookmarks you create while reading will appear here.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}

class _CatalogueUnavailable extends StatelessWidget {
  const _CatalogueUnavailable();

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('Your book catalogue is unavailable.'));
}

class _BookmarksUnavailable extends StatelessWidget {
  const _BookmarksUnavailable();

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('Your bookmarks are unavailable.'));
}
