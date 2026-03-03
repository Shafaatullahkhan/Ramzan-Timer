import 'package:flutter_test/flutter_test.dart';

import 'package:animals_sound_application/app.dart';

void main() {
  testWidgets('shows splash content', (WidgetTester tester) async {
    await tester.pumpWidget(const AnimalsSoundApp());

    expect(find.text('Animal Sounds'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Choose a category'), findsOneWidget);
  });
}
