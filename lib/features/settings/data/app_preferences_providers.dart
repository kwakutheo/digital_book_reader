import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/database_provider.dart';
import '../domain/library_display_mode.dart';
import 'app_preferences_repository.dart';

final appPreferencesRepositoryProvider = Provider<AppPreferencesRepository>((
  ref,
) {
  return AppPreferencesRepository(ref.watch(readerDatabaseProvider));
});

final appThemeModeProvider =
    AsyncNotifierProvider<AppThemeModeController, ThemeMode>(
      AppThemeModeController.new,
    );

class AppThemeModeController extends AsyncNotifier<ThemeMode> {
  @override
  Future<ThemeMode> build() {
    return ref.watch(appPreferencesRepositoryProvider).loadThemeMode();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final previous = state.when(
      data: (value) => value,
      loading: () => ThemeMode.system,
      error: (error, stackTrace) => ThemeMode.system,
    );
    state = AsyncData(mode);
    try {
      await ref.read(appPreferencesRepositoryProvider).saveThemeMode(mode);
    } catch (_) {
      state = AsyncData(previous);
      rethrow;
    }
  }
}

final libraryDisplayModeProvider =
    AsyncNotifierProvider<LibraryDisplayModeController, LibraryDisplayMode>(
      LibraryDisplayModeController.new,
    );

class LibraryDisplayModeController extends AsyncNotifier<LibraryDisplayMode> {
  @override
  Future<LibraryDisplayMode> build() {
    return ref.watch(appPreferencesRepositoryProvider).loadLibraryDisplayMode();
  }

  Future<void> setDisplayMode(LibraryDisplayMode mode) async {
    final previous = state.when(
      data: (value) => value,
      loading: () => LibraryDisplayMode.grid,
      error: (error, stackTrace) => LibraryDisplayMode.grid,
    );
    state = AsyncData(mode);
    try {
      await ref
          .read(appPreferencesRepositoryProvider)
          .saveLibraryDisplayMode(mode);
    } catch (_) {
      state = AsyncData(previous);
      rethrow;
    }
  }
}
