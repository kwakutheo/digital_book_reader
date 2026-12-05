import 'package:digital_book_reader/app/readen_app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('starts in the READEN library', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ReadenApp()));
    await tester.pumpAndSettle();

    expect(find.text('My Library'), findsAtLeastNWidgets(1));
    expect(find.text('Your library is being prepared'), findsOneWidget);
  });
}
