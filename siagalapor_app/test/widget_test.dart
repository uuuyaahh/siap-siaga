import 'package:flutter_test/flutter_test.dart';
import 'package:siagalapor_app/main.dart';

void main() {
  testWidgets('SiagaLapor smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SiagaLaporApp());
    expect(find.text('SiagaLapor Emergency'), findsOneWidget);
  });
}
