import 'package:flutter_test/flutter_test.dart';
import 'package:siagalapor_officer/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SiagaLaporOfficerApp());
    expect(find.byType(SiagaLaporOfficerApp), findsOneWidget);
  });
}
