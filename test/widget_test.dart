import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/main.dart';

void main() {
  testWidgets('UniMate Plant App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const UniMatePlantApp());
    expect(find.text('ملحق تصنيف النبات (1)'), findsOneWidget);
  });
}
