import 'package:digital_book_reader/app/readen_app.dart';
import 'package:digital_book_reader/core/persistence/database_provider.dart';
import 'package:digital_book_reader/core/persistence/reader_database.dart';
import 'package:digital_book_reader/features/catalogue/data/catalogue_providers.dart';
import 'package:digital_book_reader/features/catalogue/domain/book_manifest.dart';
import 'package:digital_book_reader/features/library/domain/library_query.dart';
import 'package:digital_book_reader/features/reader/data/bookmarks_repository.dart';
import 'package:digital_book_reader/features/reader/data/reader_edition_preferences_repository.dart';
import 'package:digital_book_reader/features/reader/domain/reader_edition_preference.dart';
import 'package:digital_book_reader/features/reader/domain/reader_session.dart';
import 'package:digital_book_reader/features/reader/presentation/readen_reader_screen.dart';
import 'package:digital_book_reader/features/settings/data/app_preferences_repository.dart';
import 'package:digital_book_reader/features/settings/domain/library_display_mode.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ReaderDatabase database;

  setUp(() {
    database = ReaderDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => database.close());

  testWidgets('starts in the READEN library', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [readerDatabaseProvider.overrideWithValue(database)],
        child: const ReadenApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Library'), findsAtLeastNWidgets(1));
    expect(
      find.text(
        'Secrets of Biblical Signs and Wonders with the Weapons of God',
      ),
      findsOneWidget,
    );
    expect(find.text('The Messenger'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('filters registered books from the library search field', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          readerDatabaseProvider.overrideWithValue(database),
          bookCatalogueProvider.overrideWith((ref) async => _testBooks),
        ],
        child: const ReadenApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Atlas of Hope'), findsOneWidget);
    expect(find.text('The Beacon'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'beacon');
    await tester.pump();

    expect(find.text('Atlas of Hope'), findsNothing);
    expect(find.text('The Beacon'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('opens a book detail with a laid out cover', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          readerDatabaseProvider.overrideWithValue(database),
          bookCatalogueProvider.overrideWith((ref) async => _testBooks),
        ],
        child: const ReadenApp(),
      ),
    );
    await tester.pumpAndSettle();

    final atlasCard = find.ancestor(
      of: find.text('Atlas of Hope'),
      matching: find.byType(InkWell),
    );
    await tester.ensureVisible(atlasCard);
    await tester.pumpAndSettle();
    await tester.tap(atlasCard);
    await tester.pumpAndSettle();

    final cover = find.byKey(const ValueKey('book-cover-atlas'));
    expect(cover, findsOneWidget);
    expect(tester.getSize(cover).width, 210);
    expect(tester.getSize(cover).height, closeTo(323.08, 0.01));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('uses the persisted compact list library display', (
    tester,
  ) async {
    await AppPreferencesRepository(
      database,
    ).saveLibraryDisplayMode(LibraryDisplayMode.list);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          readerDatabaseProvider.overrideWithValue(database),
          bookCatalogueProvider.overrideWith((ref) async => _testBooks),
        ],
        child: const ReadenApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GridView), findsNothing);
    expect(find.byType(ListView), findsOneWidget);
    expect(find.text('Atlas of Hope'), findsOneWidget);
    expect(find.text('The Beacon'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('changes the library sort from its menu control', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          readerDatabaseProvider.overrideWithValue(database),
          bookCatalogueProvider.overrideWith((ref) async => _testBooks),
        ],
        child: const ReadenApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PopupMenuButton<LibrarySort>));
    await tester.pumpAndSettle();
    expect(find.text('Sort by author'), findsOneWidget);

    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<LibrarySort>, 'Sort by author'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Author'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('remembers a manual edition choice for a dual-format book', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          readerDatabaseProvider.overrideWithValue(database),
          bookCatalogueProvider.overrideWith((ref) async => _testBooks),
        ],
        child: const ReadenApp(),
      ),
    );
    await tester.pumpAndSettle();

    final atlasCard = find.ancestor(
      of: find.text('Atlas of Hope'),
      matching: find.byType(InkWell),
    );
    await tester.ensureVisible(atlasCard);
    await tester.tap(atlasCard);
    await tester.pumpAndSettle();
    expect(find.text('Use when opening this book'), findsOneWidget);

    final editionSelector = find.byType(
      DropdownButtonFormField<ReaderEditionPreference>,
    );
    await tester.ensureVisible(editionSelector);
    await tester.tap(editionSelector);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Fixed-page PDF'));
    await tester.pumpAndSettle();

    expect(
      await ReaderEditionPreferencesRepository(database).load('atlas'),
      ReaderEditionPreference.fixedPage,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('opens a bookmark in full-screen reader with its locator', (
    tester,
  ) async {
    await BookmarksRepository(database).save(
      SavedBookmark(
        id: 'bm-1',
        bookId: 'atlas',
        edition: ReaderEdition.fixedPage,
        locator: 'page-42',
        label: 'Chapter 4',
        createdAt: DateTime(2026, 12, 6, 10),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          readerDatabaseProvider.overrideWithValue(database),
          bookCatalogueProvider.overrideWith((ref) async => _testBooks),
        ],
        child: const ReadenApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bookmarks'));
    await tester.pumpAndSettle();

    expect(find.text('Chapter 4'), findsOneWidget);
    await tester.tap(find.text('Chapter 4'));
    await tester.pumpAndSettle();

    final readerFinder = find.byType(ReadenReaderScreen);
    expect(readerFinder, findsOneWidget);
    final reader = tester.widget<ReadenReaderScreen>(readerFinder);
    expect(reader.bookId, 'atlas');
    expect(reader.requestedEdition, ReaderEdition.fixedPage);
    expect(reader.initialLocator, 'page-42');
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}

const _testBooks = [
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
    formats: BookFormats(
      reflowable: 'editions/book.epub',
      fixedPage: 'editions/book.pdf',
    ),
  ),
  BookManifest(
    id: 'beacon',
    title: 'The Beacon',
    author: 'Daniel Mensah',
    description: 'Description',
    language: 'en',
    cover: 'cover.jpg',
    thumbnail: 'thumbnail.jpg',
    preferredReadingMode: ReadingMode.fixedPage,
    version: 1,
    formats: BookFormats(fixedPage: 'editions/book.pdf'),
  ),
];
