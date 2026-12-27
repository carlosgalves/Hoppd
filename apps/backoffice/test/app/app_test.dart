import 'package:backoffice/app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('opens the Backoffice', (tester) async {
    await tester.pumpWidget(const BackofficeApp());

    expect(find.text('Backoffice'), findsOneWidget);
  });
}
