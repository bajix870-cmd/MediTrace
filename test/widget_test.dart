import 'package:flutter_test/flutter_test.dart';
import 'package:medi_trace/app/app.dart';

void main() {
  testWidgets('MediTrace app launches successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MediTraceApp());

    expect(find.text('Welcome Back'), findsOneWidget);
  });
}
