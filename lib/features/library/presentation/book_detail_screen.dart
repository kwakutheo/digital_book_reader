import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/catalogue/data/catalogue_providers.dart';
import '../../../features/catalogue/domain/book_manifest.dart';
import '../../reader/data/reader_edition_preferences_providers.dart';
import '../../reader/data/reading_progress_providers.dart';
import '../../reader/data/reading_progress_repository.dart';
import '../../reader/domain/reader_edition_preference.dart';
import '../../reader/domain/reader_session.dart';

class BookDetailScreen extends ConsumerWidget {
  const BookDetailScreen({required this.bookId, super.key});

  final String bookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(bookByIdProvider(bookId));
    final progressEntries = ref
        .watch(readingProgressProvider)
        .when(
          data: (entries) => entries,
          loading: () => const <SavedReadingProgress>[],
          error: (error, stackTrace) => const <SavedReadingProgress>[],
        );

    return SafeArea(
      child: book.when(
        data: (book) {
          if (book == null) {
            return const _BookNotFound();
          }
          final editionPreference = ref
              .watch(readerEditionPreferenceProvider(book.id))
              .when(
                data: (value) => value,
                loading: () => ReaderEditionPreference.automatic,
                error: (error, stackTrace) => ReaderEditionPreference.automatic,
              );
          final activeSession = ReaderSession.fromBook(
            book,
            preferredEdition: editionPreference.requestedEdition,
          );
          final progress = progressEntries
              .cast<SavedReadingProgress?>()
              .firstWhere(
                (entry) =>
                    entry?.bookId == bookId &&
                    entry?.edition == activeSession.edition,
                orElse: () => null,
              );
          return _BookDetail(
            book: book,
            progress: progress,
            editionPreference: editionPreference,
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _BookLoadError(
          onRetry: () => ref.invalidate(bookByIdProvider(bookId)),
        ),
      ),
    );
  }
}

class _BookDetail extends StatelessWidget {
  const _BookDetail({
    required this.book,
    required this.editionPreference,
    this.progress,
  });

  final BookManifest book;
  final SavedReadingProgress? progress;
  final ReaderEditionPreference editionPreference;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 840;
    final section = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(book.title, style: Theme.of(context).textTheme.displaySmall),
        if (book.subtitle case final subtitle?) ...[
          const SizedBox(height: 8),
          Text(subtitle, style: Theme.of(context).textTheme.titleLarge),
        ],
        const SizedBox(height: 12),
        Text(book.author, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 28),
        Text(book.description, style: Theme.of(context).textTheme.bodyLarge),
        if (_publicationDetails.isNotEmpty) ...[
          const SizedBox(height: 28),
          _PublicationDetails(details: _publicationDetails),
        ],
        const SizedBox(height: 28),
        _EditionCard(
          book: book,
          progress: progress,
          editionPreference: editionPreference,
        ),
        if (book.chapters.isNotEmpty) ...[
          const SizedBox(height: 32),
          Text('Contents', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          for (final chapter in book.chapters)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.format_list_numbered),
              title: Text(chapter.title),
            ),
        ],
      ],
    );

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 48 : 24,
        vertical: isWide ? 40 : 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.arrow_back),
            label: const Text('My Library'),
          ),
          const SizedBox(height: 28),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Cover(book: book, width: 250),
                const SizedBox(width: 48),
                Expanded(child: section),
              ],
            )
          else ...[
            Center(child: _Cover(book: book, width: 210)),
            const SizedBox(height: 32),
            section,
          ],
        ],
      ),
    );
  }

  List<({String label, String value})> get _publicationDetails => [
    if (book.publisher case final publisher?)
      (label: 'Publisher', value: publisher),
    if (book.category case final category?)
      (label: 'Category', value: category),
    if (book.publicationDate case final publicationDate?)
      (label: 'Published', value: publicationDate),
    if (book.isbn case final isbn?) (label: 'ISBN', value: isbn),
    (label: 'Language', value: book.language.toUpperCase()),
  ];
}

class _PublicationDetails extends StatelessWidget {
  const _PublicationDetails({required this.details});

  final List<({String label, String value})> details;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final detail in details)
          Chip(
            label: Text('${detail.label}: ${detail.value}'),
            avatar: const Icon(Icons.info_outline, size: 18),
          ),
      ],
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.book, required this.width});

  final BookManifest book;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: ValueKey('book-cover-${book.id}'),
      width: width,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: 0.65,
          child: Image.asset(
            'assets/books/${book.id}/${book.cover}',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => ColoredBox(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.menu_book_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EditionCard extends ConsumerWidget {
  const _EditionCard({
    required this.book,
    required this.editionPreference,
    this.progress,
  });

  final BookManifest book;
  final SavedReadingProgress? progress;
  final ReaderEditionPreference editionPreference;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formats = <String>[
      if (book.formats.reflowable != null) 'Reflowable EPUB',
      if (book.formats.fixedPage != null) 'Fixed-page PDF',
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reading editions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(formats.join(' · ')),
            if (book.formats.hasBothFormats) ...[
              const SizedBox(height: 20),
              DropdownButtonFormField<ReaderEditionPreference>(
                key: ValueKey(
                  'edition-preference-${book.id}-${editionPreference.name}',
                ),
                initialValue: editionPreference,
                decoration: const InputDecoration(
                  labelText: 'Use when opening this book',
                ),
                items: const [
                  DropdownMenuItem(
                    value: ReaderEditionPreference.automatic,
                    child: Text('Automatic (recommended)'),
                  ),
                  DropdownMenuItem(
                    value: ReaderEditionPreference.reflowable,
                    child: Text('Reflowable EPUB'),
                  ),
                  DropdownMenuItem(
                    value: ReaderEditionPreference.fixedPage,
                    child: Text('Fixed-page PDF'),
                  ),
                ],
                onChanged: (preference) {
                  if (preference != null) {
                    ref
                        .read(readerEditionPreferenceProvider(book.id).notifier)
                        .setPreference(preference);
                  }
                },
              ),
              const SizedBox(height: 8),
              Text(
                'Your choice is saved on this device.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (progress case final savedProgress?) ...[
              const SizedBox(height: 12),
              Text(
                savedProgress.isCompleted
                    ? 'Completed'
                    : '${(savedProgress.progress * 100).round()}% read',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (!savedProgress.isCompleted) ...[
                const SizedBox(height: 6),
                LinearProgressIndicator(value: savedProgress.progress),
              ],
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => context.go('/books/${book.id}/read'),
              icon: Icon(
                progress == null ? Icons.play_arrow : Icons.menu_book_outlined,
              ),
              label: Text(_actionLabel),
            ),
            const SizedBox(height: 8),
            Text(
              'READEN opens reflowable EPUB editions offline and restores your '
              'last saved location for that edition.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  String get _actionLabel {
    if (progress == null) {
      return 'Start reading';
    }
    return progress!.isCompleted ? 'Read again' : 'Continue reading';
  }
}

class _BookNotFound extends StatelessWidget {
  const _BookNotFound();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.find_in_page_outlined, size: 56),
          const SizedBox(height: 16),
          Text(
            'Book not found',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.go('/'),
            child: const Text('Return to My Library'),
          ),
        ],
      ),
    );
  }
}

class _BookLoadError extends StatelessWidget {
  const _BookLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FilledButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
        label: const Text('Try loading this book again'),
      ),
    );
  }
}
