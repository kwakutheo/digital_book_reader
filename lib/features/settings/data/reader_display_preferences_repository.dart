import 'package:drift/drift.dart';

import '../../../core/persistence/reader_database.dart';
import '../domain/reader_display_preferences.dart';

class ReaderDisplayPreferencesRepository {
  const ReaderDisplayPreferencesRepository(this._database);

  static const _colorThemeKey = 'reader.colorTheme';
  static const _fontFamilyKey = 'reader.fontFamily';
  static const _fontSizeKey = 'reader.fontSize';
  static const _lineHeightKey = 'reader.lineHeight';
  static const _horizontalMarginKey = 'reader.horizontalMargin';

  static const _keys = [
    _colorThemeKey,
    _fontFamilyKey,
    _fontSizeKey,
    _lineHeightKey,
    _horizontalMarginKey,
  ];

  final ReaderDatabase _database;

  Future<ReaderDisplayPreferences> load() async {
    final query = _database.select(_database.readerPreferences)
      ..where((row) => row.key.isIn(_keys));
    final rows = await query.get();
    final values = {for (final row in rows) row.key: row.value};
    final defaults = ReaderDisplayPreferences.defaults;

    return ReaderDisplayPreferences(
      colorTheme: _colorThemeFrom(values[_colorThemeKey]),
      fontFamily: _fontFamilyFrom(values[_fontFamilyKey]),
      fontSize: _doubleFrom(values[_fontSizeKey], defaults.fontSize),
      lineHeight: _doubleFrom(values[_lineHeightKey], defaults.lineHeight),
      horizontalMargin: _doubleFrom(
        values[_horizontalMarginKey],
        defaults.horizontalMargin,
      ),
    ).normalized();
  }

  Future<void> save(ReaderDisplayPreferences preferences) {
    final normalized = preferences.normalized();
    final updatedAt = DateTime.now();
    final values = <String, String>{
      _colorThemeKey: normalized.colorTheme.name,
      _fontFamilyKey: normalized.fontFamily.name,
      _fontSizeKey: normalized.fontSize.toString(),
      _lineHeightKey: normalized.lineHeight.toString(),
      _horizontalMarginKey: normalized.horizontalMargin.toString(),
    };

    return _database.batch((batch) {
      for (final entry in values.entries) {
        batch.insert(
          _database.readerPreferences,
          ReaderPreferencesCompanion.insert(
            key: entry.key,
            value: entry.value,
            updatedAt: updatedAt,
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  ReaderColorTheme _colorThemeFrom(String? value) {
    return switch (value) {
      'light' => ReaderColorTheme.light,
      'dark' => ReaderColorTheme.dark,
      'sepia' => ReaderColorTheme.sepia,
      _ => ReaderColorTheme.followApp,
    };
  }

  ReaderFontFamily _fontFamilyFrom(String? value) {
    return switch (value) {
      'serif' => ReaderFontFamily.serif,
      'sansSerif' => ReaderFontFamily.sansSerif,
      _ => ReaderFontFamily.system,
    };
  }

  double _doubleFrom(String? value, double fallback) {
    return double.tryParse(value ?? '') ?? fallback;
  }
}
