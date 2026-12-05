import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'reader_database.dart';

final readerDatabaseProvider = Provider<ReaderDatabase>((ref) {
  final database = ReaderDatabase();
  ref.onDispose(database.close);
  return database;
});
