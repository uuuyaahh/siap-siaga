import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:siagalapor_officer/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Siap Siaga Officer App renders tactical login portal', (WidgetTester tester) async {
    await tester.pumpWidget(const SiagaLaporOfficerApp());

    expect(find.text('Siap Siaga Responder'), findsOneWidget);
    expect(find.text('1. Pilih Pos / Stasiun Pangkalan'), findsOneWidget);
    expect(find.text('AKTIFKAN RADAR TUGAS LAPANGAN'), findsOneWidget);
  });
}
