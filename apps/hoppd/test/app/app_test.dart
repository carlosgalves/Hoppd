import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/app/app.dart';

void main() {
  testWidgets('opens the app', (tester) async {
    await tester.pumpWidget(const HoppdApp());

    expect(find.text('Hoppd'), findsOneWidget);
  });
}
