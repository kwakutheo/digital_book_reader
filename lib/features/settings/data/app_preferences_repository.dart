import 'package:drift/drift.dart';
import 'package:flutter/material.dart';

import '../../../core/persistence/reader_database.dart';
import '../domain/library_display_mode.dart';

class AppPreferencesRepository {
  const AppPreferencesRepository(this._database);

  static const _themeModeKey = 'appearance.themeMode';
  static const _libraryDisplayModeKey = 'library.displayMode';

  final ReaderDatabase _database;

  Future<ThemeMode> loadThemeMode() async {
    final query = _database.select(_database.readerPreferences)
      ..where((row) => row.key.equals(_themeModeKey));
    final value = await query.getSingleOrNull();
    return switch (value?.value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) {
    return _database
        .into(_database.readerPreferences)
        .insert(
          ReaderPreferencesCompanion.insert(
            key: _themeModeKey,
            value: mode.name,
            updatedAt: DateTime.now(),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<LibraryDisplayMode> loadLibraryDisplayMode() async {
    final query = _database.select(_database.readerPreferences)
      ..where((row) => row.key.equals(_libraryDisplayModeKey));
    final value = await query.getSingleOrNull();
    return switch (value?.value) {
      'list' => LibraryDisplayMode.list,
      _ => LibraryDisplayMode.grid,
    };
  }

  Future<void> saveLibraryDisplayMode(LibraryDisplayMode mode) {
    return _database
        .into(_database.readerPreferences)
        .insert(
          ReaderPreferencesCompanion.insert(
            key: _libraryDisplayModeKey,
            value: mode.name,
            updatedAt: DateTime.now(),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }
}
