import 'package:digital_book_reader/core/routing/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppDestination', () {
    test('resolves known routes', () {
      expect(AppDestination.fromPath('/bookmarks'), AppDestination.bookmarks);
    });

    test('falls back to the library for an unknown route', () {
      expect(AppDestination.fromPath('/unknown'), AppDestination.library);
    });
  });
}
