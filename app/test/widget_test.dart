import 'package:flutter_test/flutter_test.dart';
import 'package:app/main.dart';

void main() {
  testWidgets('App renders main screen', (WidgetTester tester) async {
    await tester.pumpWidget(const HartyApp());

    expect(find.text('홈'), findsOneWidget);
    expect(find.text('커뮤니티'), findsOneWidget);
    expect(find.text('마이'), findsOneWidget);
  });
}
