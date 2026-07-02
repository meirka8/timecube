import 'package:flutter_test/flutter_test.dart';
import 'package:timecube/main.dart';

void main() {
  testWidgets('App renders TimeCube title', (WidgetTester tester) async {
    await tester.pumpWidget(const TimecubeApp());
    expect(find.text('TimeCube'), findsOneWidget);
  });
}
