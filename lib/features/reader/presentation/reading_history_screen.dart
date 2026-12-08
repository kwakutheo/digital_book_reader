import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../catalogue/data/catalogue_providers.dart';
import '../../catalogue/domain/book_manifest.dart';
import '../data/reading_history_providers.dart';
import '../data/reading_history_repository.dart';

class ReadingHistoryScreen extends ConsumerWidget {
  const ReadingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(readingHistoryProvider);
    final catalogue = ref.watch(bookCatalogueProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reading History',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 10),
            Text(
              'Books you have opened recently.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 32),
            Expanded(
              child: history.when(
                data: (entries) => catalogue.when(
                  data: (books) => entries.isEmpty
                      ? const _EmptyHistory()
                      : _HistoryList(entries: entries, books: books),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) => const _CatalogueUnavailable(),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => const _HistoryUnavailable(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryList extends StatelessWidget {
  const _HistoryList({required this.entries, required this.books});

  final List<ReadingHistoryEntry> entries;
  final List<BookManifest> books;

  @override
  Widget build(BuildContext context) {
    final booksById = {for (final book in books) book.id: book};
    final localizations = MaterialLocalizations.of(context);
    return ListView.separated(
      itemCount: entries.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final book = booksById[entry.bookId];
        if (book == null) {
          return const SizedBox.shrink();
        }
        final queryParameters = <String, String>{
          'edition': ?entry.edition?.name,
          'locator': ?entry.locator,
        };
        return Card(
          child: ListTile(
            onTap: () => context.go(
              Uri(
                path: '/books/${book.id}/read',
                queryParameters: queryParameters.isEmpty
                    ? null
                    : queryParameters,
              ).toString(),
            ),
            leading: const Icon(Icons.history),
            title: Text(book.title),
            subtitle: Text(
              'Opened ${localizations.formatCompactDate(entry.openedAt)}',
            ),
            trailing: const Icon(Icons.chevron_right),
          ),
        );
      },
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Books you open will appear here.',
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

class _HistoryUnavailable extends StatelessWidget {
  const _HistoryUnavailable();

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('Your reading history is unavailable.'));
}
