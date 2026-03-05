import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/app/app.dart';

void main() {
  testWidgets('home screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const CloneApp());
    expect(find.text('Hi, Baran Öner!'), findsOneWidget);
    expect(find.text('Back to school'), findsOneWidget);
    expect(find.text('Feynman AI'), findsOneWidget);
  });
}
