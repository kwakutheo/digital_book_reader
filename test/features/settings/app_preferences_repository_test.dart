import 'package:drift/native.dart';
import 'package:digital_book_reader/core/persistence/reader_database.dart';
import 'package:digital_book_reader/features/settings/data/app_preferences_repository.dart';
import 'package:digital_book_reader/features/settings/domain/library_display_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ReaderDatabase database;
  late AppPreferencesRepository repository;

  setUp(() {
    database = ReaderDatabase.forTesting(NativeDatabase.memory());
    repository = AppPreferencesRepository(database);
  });

  tearDown(() => database.close());

  test('uses the system theme until a preference is saved', () async {
    expect(await repository.loadThemeMode(), ThemeMode.system);

    await repository.saveThemeMode(ThemeMode.dark);
    expect(await repository.loadThemeMode(), ThemeMode.dark);

    await repository.saveThemeMode(ThemeMode.light);
    expect(await repository.loadThemeMode(), ThemeMode.light);
  });

  test(
    'uses the cover grid until a library display preference is saved',
    () async {
      expect(
        await repository.loadLibraryDisplayMode(),
        LibraryDisplayMode.grid,
      );

      await repository.saveLibraryDisplayMode(LibraryDisplayMode.list);
      expect(
        await repository.loadLibraryDisplayMode(),
        LibraryDisplayMode.list,
      );
    },
  );
}
