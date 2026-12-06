import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../catalogue/data/catalogue_providers.dart';
import '../../catalogue/domain/book_manifest.dart';
import '../data/reading_progress_providers.dart';
import '../data/reading_progress_repository.dart';

class ContinueReadingScreen extends ConsumerWidget {
  const ContinueReadingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(continueReadingProvider);
    final catalogue = ref.watch(bookCatalogueProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Continue Reading',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 10),
            Text(
              'Pick up exactly where you left off.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 32),
            Expanded(
              child: progress.when(
                data: (entries) => catalogue.when(
                  data: (books) => entries.isEmpty
                      ? const _EmptyContinueReading()
                      : _ProgressList(entries: entries, books: books),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) => const _CatalogueUnavailable(),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => const _ProgressUnavailable(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressList extends StatelessWidget {
  const _ProgressList({required this.entries, required this.books});

  final List<SavedReadingProgress> entries;
  final List<BookManifest> books;

  @override
  Widget build(BuildContext context) {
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
              '/books/${book.id}/read?edition=${entry.edition.name}',
            ),
            leading: const Icon(Icons.menu_book_outlined),
            title: Text(book.title),
            subtitle: Text(
              entry.displayLocation ??
                  '${(entry.progress * 100).round()}% read',
            ),
            trailing: SizedBox(
              width: 72,
              child: LinearProgressIndicator(value: entry.progress),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyContinueReading extends StatelessWidget {
  const _EmptyContinueReading();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Open a book to begin building your reading history.',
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

class _ProgressUnavailable extends StatelessWidget {
  const _ProgressUnavailable();

  @override
  Widget build(BuildContext context) => const Center(
    child: Text('Your saved reading positions are unavailable.'),
  );
}
