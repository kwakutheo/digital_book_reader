import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

part 'reader_database.g.dart';

class ReaderPreferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

class ReadingProgress extends Table {
  TextColumn get bookId => text()();
  TextColumn get edition => text()();
  TextColumn get locator => text()();
  TextColumn get displayLocation => text().nullable()();
  RealColumn get progress => real()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastReadAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {bookId};
}

class Bookmarks extends Table {
  TextColumn get id => text()();
  TextColumn get bookId => text()();
  TextColumn get edition => text()();
  TextColumn get locator => text()();
  TextColumn get label => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Annotations extends Table {
  TextColumn get id => text()();
  TextColumn get bookId => text()();
  TextColumn get edition => text()();
  TextColumn get type => text()();
  TextColumn get locator => text()();
  TextColumn get selectedText => text().nullable()();
  TextColumn get color => text().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ReadingHistory extends Table {
  TextColumn get id => text()();
  TextColumn get bookId => text()();
  TextColumn get edition => text().nullable()();
  TextColumn get locator => text().nullable()();
  DateTimeColumn get openedAt => dateTime()();
  DateTimeColumn get closedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    ReaderPreferences,
    ReadingProgress,
    Bookmarks,
    Annotations,
    ReadingHistory,
  ],
)
class ReaderDatabase extends _$ReaderDatabase {
  ReaderDatabase() : super(_openConnection());

  ReaderDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationSupportDirectory();
    final databaseFile = File(path.join(directory.path, 'readen.sqlite'));
    return NativeDatabase.createInBackground(databaseFile);
  });
}
