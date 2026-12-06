import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:digital_book_reader/core/persistence/reader_database.dart';
import 'package:digital_book_reader/features/settings/data/reader_display_preferences_repository.dart';
import 'package:digital_book_reader/features/settings/domain/reader_display_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ReaderDatabase database;
  late ReaderDisplayPreferencesRepository repository;

  setUp(() {
    database = ReaderDatabase.forTesting(NativeDatabase.memory());
    repository = ReaderDisplayPreferencesRepository(database);
  });

  tearDown(() => database.close());

  test('uses reader defaults until preferences are saved', () async {
    expect(await repository.load(), ReaderDisplayPreferences.defaults);

    const saved = ReaderDisplayPreferences(
      colorTheme: ReaderColorTheme.sepia,
      fontFamily: ReaderFontFamily.serif,
      fontSize: 22,
      lineHeight: 1.8,
      horizontalMargin: 32,
    );
    await repository.save(saved);

    final loaded = await repository.load();
    expect(loaded.colorTheme, ReaderColorTheme.sepia);
    expect(loaded.fontFamily, ReaderFontFamily.serif);
    expect(loaded.fontSize, 22);
    expect(loaded.lineHeight, 1.8);
    expect(loaded.horizontalMargin, 32);
  });

  test(
    'uses safe defaults for malformed values and clamps numeric values',
    () async {
      final updatedAt = DateTime(2026, 12, 6, 9);
      await database.batch((batch) {
        batch.insert(
          database.readerPreferences,
          ReaderPreferencesCompanion.insert(
            key: 'reader.colorTheme',
            value: 'unknown',
            updatedAt: updatedAt,
          ),
          mode: InsertMode.insertOrReplace,
        );
        batch.insert(
          database.readerPreferences,
          ReaderPreferencesCompanion.insert(
            key: 'reader.fontSize',
            value: '999',
            updatedAt: updatedAt,
          ),
          mode: InsertMode.insertOrReplace,
        );
        batch.insert(
          database.readerPreferences,
          ReaderPreferencesCompanion.insert(
            key: 'reader.lineHeight',
            value: 'not-a-number',
            updatedAt: updatedAt,
          ),
          mode: InsertMode.insertOrReplace,
        );
      });

      final loaded = await repository.load();
      expect(loaded.colorTheme, ReaderColorTheme.followApp);
      expect(loaded.fontSize, ReaderDisplayPreferences.maxFontSize);
      expect(loaded.lineHeight, ReaderDisplayPreferences.defaults.lineHeight);
    },
  );
}
