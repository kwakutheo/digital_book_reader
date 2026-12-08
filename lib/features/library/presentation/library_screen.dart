import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/readen_brand.dart';
import '../../catalogue/data/catalogue_providers.dart';
import '../../catalogue/domain/book_manifest.dart';
import '../../reader/data/reading_progress_providers.dart';
import '../../reader/data/reading_progress_repository.dart';
import '../../settings/data/app_preferences_providers.dart';
import '../../settings/domain/library_display_mode.dart';
import '../data/library_view_providers.dart';
import '../domain/library_query.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWide = MediaQuery.sizeOf(context).width >= 840;
    final catalogue = ref.watch(bookCatalogueProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isWide ? 48 : 24,
          vertical: isWide ? 40 : 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isWide) const ReadenBrand(showTagline: true),
            if (!isWide) const SizedBox(height: 36),
            Text('My Library', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 10),
            Text(
              'A place for every book that matters.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: isWide ? 72 : 48),
            catalogue.when(
              data: (books) => books.isEmpty
                  ? const _EmptyLibrary()
                  : const _LibraryContents(),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => _CatalogueError(
                onRetry: () => ref.invalidate(bookCatalogueProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LibraryContents extends ConsumerWidget {
  const _LibraryContents();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visibleBooks = ref.watch(libraryVisibleBooksProvider);
    final categories = ref.watch(libraryCategoriesProvider);
    final selectedCategory = ref.watch(libraryCategoryFilterProvider);
    final sort = ref.watch(librarySortProvider);
    final displayMode = ref
        .watch(libraryDisplayModeProvider)
        .when(
          data: (value) => value,
          loading: () => LibraryDisplayMode.grid,
          error: (error, stackTrace) => LibraryDisplayMode.grid,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LibrarySearchAndSort(sort: sort),
        categories.when(
          data: (items) => items.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('All books'),
                        selected: selectedCategory == null,
                        onSelected: (_) => ref
                            .read(libraryCategoryFilterProvider.notifier)
                            .setCategory(null),
                      ),
                      for (final category in items)
                        ChoiceChip(
                          label: Text(category),
                          selected: selectedCategory == category,
                          onSelected: (selected) => ref
                              .read(libraryCategoryFilterProvider.notifier)
                              .setCategory(selected ? category : null),
                        ),
                    ],
                  ),
                ),
          loading: () => const SizedBox.shrink(),
          error: (error, stackTrace) => const SizedBox.shrink(),
        ),
        const SizedBox(height: 28),
        visibleBooks.when(
          data: (books) => books.isEmpty
              ? _NoLibraryMatches(
                  onClear: () {
                    ref.read(librarySearchQueryProvider.notifier).setQuery('');
                    ref
                        .read(libraryCategoryFilterProvider.notifier)
                        .setCategory(null);
                  },
                )
              : _BookGrid(books: books, displayMode: displayMode),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => const _LibraryResultsUnavailable(),
        ),
      ],
    );
  }
}

class _LibrarySearchAndSort extends ConsumerWidget {
  const _LibrarySearchAndSort({required this.sort});

  final LibrarySort sort;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWide = MediaQuery.sizeOf(context).width >= 600;
    final search = TextField(
      onChanged: (value) =>
          ref.read(librarySearchQueryProvider.notifier).setQuery(value),
      textInputAction: TextInputAction.search,
      decoration: const InputDecoration(
        prefixIcon: Icon(Icons.search),
        hintText: 'Search titles or authors',
        border: OutlineInputBorder(),
      ),
    );
    final sortButton = PopupMenuButton<LibrarySort>(
      tooltip: 'Sort library',
      onSelected: (choice) =>
          ref.read(librarySortProvider.notifier).setSort(choice),
      itemBuilder: (context) => [
        CheckedPopupMenuItem(
          value: LibrarySort.title,
          checked: sort == LibrarySort.title,
          child: const Text('Sort by title'),
        ),
        CheckedPopupMenuItem(
          value: LibrarySort.author,
          checked: sort == LibrarySort.author,
          child: const Text('Sort by author'),
        ),
      ],
      child: IgnorePointer(
        child: OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.sort),
          label: Text(sort == LibrarySort.title ? 'Title' : 'Author'),
        ),
      ),
    );

    return isWide
        ? Row(
            children: [
              Expanded(child: search),
              const SizedBox(width: 12),
              sortButton,
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              search,
              const SizedBox(height: 12),
              Align(alignment: Alignment.centerRight, child: sortButton),
            ],
          );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.auto_stories_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 20),
                Text(
                  'Your library is being prepared',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text(
                  'READEN will display each publication after its validated '
                  'book package and approved reading editions have been added '
                  'to the catalogue.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BookGrid extends ConsumerWidget {
  const _BookGrid({required this.books, required this.displayMode});

  final List<BookManifest> books;
  final LibraryDisplayMode displayMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final progress = ref
        .watch(readingProgressProvider)
        .when(
          data: (entries) {
            final latestByBook = <String, SavedReadingProgress>{};
            for (final entry in entries) {
              latestByBook.putIfAbsent(entry.bookId, () => entry);
            }
            return latestByBook;
          },
          loading: () => const <String, SavedReadingProgress>{},
          error: (error, stackTrace) => const <String, SavedReadingProgress>{},
        );
    if (displayMode == LibraryDisplayMode.list) {
      return _BookList(books: books, progress: progress);
    }
    final columnCount = width >= 1200
        ? 5
        : width >= 840
        ? 4
        : 2;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: books.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columnCount,
        childAspectRatio: 0.62,
        mainAxisSpacing: 20,
        crossAxisSpacing: 16,
      ),
      itemBuilder: (context, index) =>
          _BookCard(book: books[index], progress: progress[books[index].id]),
    );
  }
}

class _BookList extends StatelessWidget {
  const _BookList({required this.books, required this.progress});

  final List<BookManifest> books;
  final Map<String, SavedReadingProgress> progress;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: books.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final book = books[index];
        return Card(
          child: ListTile(
            onTap: () => context.go('/books/${book.id}'),
            contentPadding: const EdgeInsets.all(12),
            leading: _CompactCover(book: book),
            title: Text(book.title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(book.author),
                const SizedBox(height: 6),
                _ReadingStatus(progress: progress[book.id]),
              ],
            ),
            trailing: const Icon(Icons.chevron_right),
          ),
        );
      },
    );
  }
}

class _NoLibraryMatches extends StatelessWidget {
  const _NoLibraryMatches({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.manage_search_outlined, size: 48),
              const SizedBox(height: 16),
              Text(
                'No matching books',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Try a different title, author, or category.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onClear,
                child: const Text('Clear filters'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LibraryResultsUnavailable extends StatelessWidget {
  const _LibraryResultsUnavailable();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Library results are unavailable.'));
  }
}

class _BookCard extends StatelessWidget {
  const _BookCard({required this.book, this.progress});

  final BookManifest book;
  final SavedReadingProgress? progress;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/books/${book.id}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/books/${book.id}/${book.thumbnail}',
                      fit: BoxFit.cover,
                      semanticLabel: 'Cover of ${book.title}',
                      errorBuilder: (context, error, stackTrace) => Center(
                        child: Icon(
                          Icons.menu_book_outlined,
                          size: 40,
                          color: Theme.of(
                            context,
                          ).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                book.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              _ReadingStatus(progress: progress),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactCover extends StatelessWidget {
  const _CompactCover({required this.book});

  final BookManifest book;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 44,
        height: 64,
        child: Image.asset(
          'assets/books/${book.id}/${book.thumbnail}',
          fit: BoxFit.cover,
          semanticLabel: 'Cover of ${book.title}',
          errorBuilder: (context, error, stackTrace) => ColoredBox(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Icon(
              Icons.menu_book_outlined,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}

class _ReadingStatus extends StatelessWidget {
  const _ReadingStatus({this.progress});

  final SavedReadingProgress? progress;

  @override
  Widget build(BuildContext context) {
    if (progress == null) {
      return Text('Not started', style: Theme.of(context).textTheme.bodySmall);
    }
    if (progress!.isCompleted) {
      return Text('Completed', style: Theme.of(context).textTheme.bodySmall);
    }
    final percent = (progress!.progress * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Continue · $percent%',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 5),
        LinearProgressIndicator(value: progress!.progress),
      ],
    );
  }
}

class _CatalogueError extends StatelessWidget {
  const _CatalogueError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 16),
              Text(
                'The catalogue could not be loaded',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Check the registered book packages and try again.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: onRetry, child: const Text('Try again')),
            ],
          ),
        ),
      ),
    );
  }
}
