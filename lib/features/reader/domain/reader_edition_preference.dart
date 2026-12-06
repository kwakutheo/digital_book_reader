import 'reader_session.dart';

/// The edition choice a reader makes for one book on this device.
enum ReaderEditionPreference {
  automatic,
  reflowable,
  fixedPage;

  ReaderEdition? get requestedEdition => switch (this) {
    ReaderEditionPreference.automatic => null,
    ReaderEditionPreference.reflowable => ReaderEdition.reflowable,
    ReaderEditionPreference.fixedPage => ReaderEdition.fixedPage,
  };

  static ReaderEditionPreference fromStoredValue(String? value) {
    return ReaderEditionPreference.values.firstWhere(
      (preference) => preference.name == value,
      orElse: () => ReaderEditionPreference.automatic,
    );
  }
}
