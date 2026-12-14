import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:siagalapor_app/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Siap Siaga Citizen App renders main emergency UI and tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const SiagaLaporApp());

    expect(find.text('Siap Siaga Emergency'), findsOneWidget);
    expect(find.text('SOS'), findsOneWidget);
    expect(find.text('Mode Pelapor Anonim'), findsOneWidget);
    expect(find.text('SOS & Lapor'), findsOneWidget);
    expect(find.text('Radar Warga'), findsOneWidget);
    expect(find.text('Status Live'), findsOneWidget);
  });
}
