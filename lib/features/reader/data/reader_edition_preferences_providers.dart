import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/database_provider.dart';
import '../domain/reader_edition_preference.dart';
import 'reader_edition_preferences_repository.dart';

final readerEditionPreferencesRepositoryProvider =
    Provider<ReaderEditionPreferencesRepository>((ref) {
      return ReaderEditionPreferencesRepository(
        ref.watch(readerDatabaseProvider),
      );
    });

final readerEditionPreferenceProvider =
    AsyncNotifierProvider.family<
      ReaderEditionPreferenceController,
      ReaderEditionPreference,
      String
    >(ReaderEditionPreferenceController.new);

class ReaderEditionPreferenceController
    extends AsyncNotifier<ReaderEditionPreference> {
  ReaderEditionPreferenceController(this._bookId);

  final String _bookId;

  @override
  Future<ReaderEditionPreference> build() {
    return ref.watch(readerEditionPreferencesRepositoryProvider).load(_bookId);
  }

  Future<void> setPreference(ReaderEditionPreference preference) async {
    final previous = state.when(
      data: (value) => value,
      loading: () => ReaderEditionPreference.automatic,
      error: (error, stackTrace) => ReaderEditionPreference.automatic,
    );
    state = AsyncData(preference);
    try {
      await ref
          .read(readerEditionPreferencesRepositoryProvider)
          .save(_bookId, preference);
    } catch (_) {
      state = AsyncData(previous);
      rethrow;
    }
  }
}
