import 'package:drift/native.dart';
import 'package:digital_book_reader/core/persistence/reader_database.dart';
import 'package:digital_book_reader/features/reader/data/reader_edition_preferences_repository.dart';
import 'package:digital_book_reader/features/reader/domain/reader_edition_preference.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ReaderDatabase database;
  late ReaderEditionPreferencesRepository repository;

  setUp(() {
    database = ReaderDatabase.forTesting(NativeDatabase.memory());
    repository = ReaderEditionPreferencesRepository(database);
  });

  tearDown(() => database.close());

  test('defaults to automatic and saves a choice per book', () async {
    expect(
      await repository.load('atlas-of-hope'),
      ReaderEditionPreference.automatic,
    );

    await repository.save('atlas-of-hope', ReaderEditionPreference.reflowable);
    await repository.save('the-beacon', ReaderEditionPreference.fixedPage);

    expect(
      await repository.load('atlas-of-hope'),
      ReaderEditionPreference.reflowable,
    );
    expect(
      await repository.load('the-beacon'),
      ReaderEditionPreference.fixedPage,
    );
  });

  test('rejects unstable book identifiers', () {
    expect(repository.load('../atlas'), throwsArgumentError);
  });
}
