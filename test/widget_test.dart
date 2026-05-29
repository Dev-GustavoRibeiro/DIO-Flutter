import 'package:flutter_test/flutter_test.dart';
import 'package:dio_flutter_labs/app/app_widget.dart';

void main() {
  testWidgets('Dashboard loads successfully smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AppWidget());
    
    // Verify that our home page app bar title is present.
    expect(find.text('DIO Flutter Labs'), findsOneWidget);
  });
}
