import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/database_provider.dart';
import 'annotations_repository.dart';

final annotationsRepositoryProvider = Provider<AnnotationsRepository>((ref) {
  return AnnotationsRepository(ref.watch(readerDatabaseProvider));
});

final annotationsForBookProvider = StreamProvider.autoDispose
    .family<List<SavedAnnotation>, String>((ref, bookId) {
      return ref
          .watch(annotationsRepositoryProvider)
          .watchAnnotations(bookId: bookId);
    });
