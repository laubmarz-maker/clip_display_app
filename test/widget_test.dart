import 'package:flutter_test/flutter_test.dart';
import 'package:clip_display_app/main.dart';

void main() {
  testWidgets('App loads ClipDisplayApp', (WidgetTester tester) async {
    await tester.pumpWidget(const ClipDisplayApp());
    expect(find.text('HOLA'), findsOneWidget);
  });
}