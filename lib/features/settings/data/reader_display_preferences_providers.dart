import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/database_provider.dart';
import '../domain/reader_display_preferences.dart';
import 'reader_display_preferences_repository.dart';

final readerDisplayPreferencesRepositoryProvider =
    Provider<ReaderDisplayPreferencesRepository>((ref) {
      return ReaderDisplayPreferencesRepository(
        ref.watch(readerDatabaseProvider),
      );
    });

final readerDisplayPreferencesProvider =
    AsyncNotifierProvider<
      ReaderDisplayPreferencesController,
      ReaderDisplayPreferences
    >(ReaderDisplayPreferencesController.new);

class ReaderDisplayPreferencesController
    extends AsyncNotifier<ReaderDisplayPreferences> {
  @override
  Future<ReaderDisplayPreferences> build() {
    return ref.watch(readerDisplayPreferencesRepositoryProvider).load();
  }

  Future<void> setColorTheme(ReaderColorTheme colorTheme) {
    return _save((preferences) => preferences.copyWith(colorTheme: colorTheme));
  }

  Future<void> setFontFamily(ReaderFontFamily fontFamily) {
    return _save((preferences) => preferences.copyWith(fontFamily: fontFamily));
  }

  Future<void> setFontSize(double fontSize) {
    return _save((preferences) => preferences.copyWith(fontSize: fontSize));
  }

  Future<void> setLineHeight(double lineHeight) {
    return _save((preferences) => preferences.copyWith(lineHeight: lineHeight));
  }

  Future<void> setHorizontalMargin(double horizontalMargin) {
    return _save(
      (preferences) => preferences.copyWith(horizontalMargin: horizontalMargin),
    );
  }

  Future<void> _save(
    ReaderDisplayPreferences Function(ReaderDisplayPreferences preferences)
    update,
  ) async {
    final previous = state.when(
      data: (value) => value,
      loading: () => ReaderDisplayPreferences.defaults,
      error: (error, stackTrace) => ReaderDisplayPreferences.defaults,
    );
    final next = update(previous).normalized();
    state = AsyncData(next);
    try {
      await ref.read(readerDisplayPreferencesRepositoryProvider).save(next);
    } catch (_) {
      state = AsyncData(previous);
      rethrow;
    }
  }
}
