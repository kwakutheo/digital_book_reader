import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/database_provider.dart';
import 'reader_data_repository.dart';

final readerDataRepositoryProvider = Provider<ReaderDataRepository>((ref) {
  return ReaderDataRepository(ref.watch(readerDatabaseProvider));
});
