import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../catalogue/data/catalogue_providers.dart';
import '../data/reader_edition_preferences_providers.dart';
import '../data/reader_providers.dart';
import '../domain/reader_engine.dart';
import '../domain/reader_edition_preference.dart';
import '../domain/reader_session.dart';
import '../../settings/data/reader_display_preferences_providers.dart';
import '../../settings/domain/reader_display_preferences.dart';
import 'epub_reader.dart';

class ReadenReaderScreen extends ConsumerWidget {
  const ReadenReaderScreen({
    required this.bookId,
    this.requestedEdition,
    this.initialLocator,
    super.key,
  });

  final String bookId;
  final ReaderEdition? requestedEdition;
  final String? initialLocator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(bookByIdProvider(bookId));
    return book.when(
      data: (book) {
        if (book == null) {
          return const _UnavailableBook();
        }
        final preferenceAsync = ref.watch(
          readerEditionPreferenceProvider(book.id),
        );
        if (requestedEdition == null && preferenceAsync.isLoading) {
          return const _ReaderLoadingScaffold();
        }
        final preference = preferenceAsync.when(
          data: (value) => value,
          loading: () => ReaderEditionPreference.automatic,
          error: (error, stackTrace) => ReaderEditionPreference.automatic,
        );
        final session = ReaderSession.fromBook(
          book,
          preferredEdition: requestedEdition ?? preference.requestedEdition,
        );
        final engineStatus = ref.watch(readerEngineProvider).supports(session);
        if (session.edition == ReaderEdition.reflowable &&
            engineStatus == ReaderEngineStatus.ready) {
          final displayPreferencesAsync = ref.watch(
            readerDisplayPreferencesProvider,
          );
          if (displayPreferencesAsync.isLoading) {
            return const _ReaderLoadingScaffold();
          }
          final displayPreferences = displayPreferencesAsync.when(
            data: (value) => value,
            loading: () => ReaderDisplayPreferences.defaults,
            error: (error, stackTrace) => ReaderDisplayPreferences.defaults,
          );
          return EpubReader(
            session: session,
            activityCoordinator: ref.watch(readerActivityCoordinatorProvider),
            displayPreferences: displayPreferences,
            initialLocator: initialLocator,
            onClose: () => context.go('/books/${session.bookId}'),
          );
        }
        return _ReaderScaffold(session: session, engineStatus: engineStatus);
      },
      loading: () => const _ReaderLoadingScaffold(),
      error: (error, stackTrace) => const _UnavailableBook(),
    );
  }
}

class _ReaderScaffold extends StatelessWidget {
  const _ReaderScaffold({required this.session, required this.engineStatus});

  final ReaderSession session;
  final ReaderEngineStatus engineStatus;

  @override
  Widget build(BuildContext context) {
    final edition = switch (session.edition) {
      ReaderEdition.reflowable => 'Reflowable EPUB',
      ReaderEdition.fixedPage => 'Fixed-page PDF',
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(
          session.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Close reader',
          onPressed: () => context.go('/books/${session.bookId}'),
        ),
        actions: const [
          IconButton(
            onPressed: null,
            icon: Icon(Icons.bookmark_outline),
            tooltip: 'Bookmark',
          ),
          IconButton(
            onPressed: null,
            icon: Icon(Icons.more_horiz),
            tooltip: 'Reading options',
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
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
                      '$edition selected',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      engineStatus == ReaderEngineStatus.ready
                          ? 'The reader is ready.'
                          : 'The book package is recognized, but its reading '
                                'engine has not been selected yet.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReaderLoadingScaffold extends StatelessWidget {
  const _ReaderLoadingScaffold();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(child: Center(child: CircularProgressIndicator())),
    );
  }
}

class _UnavailableBook extends StatelessWidget {
  const _UnavailableBook();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: FilledButton.icon(
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Return to My Library'),
          ),
        ),
      ),
    );
  }
}
