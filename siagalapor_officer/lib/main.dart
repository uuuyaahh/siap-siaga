import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/officer_login_screen.dart';
import 'services/officer_api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await OfficerApiService.loadSavedBaseUrl();
  runApp(const SiagaLaporOfficerApp());
}

class SiagaLaporOfficerApp extends StatelessWidget {
  const SiagaLaporOfficerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Siap Siaga Petugas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0F19),
        primaryColor: const Color(0xFFEF4444),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(
          ThemeData(brightness: Brightness.dark).textTheme,
        ),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFEF4444),
          secondary: Color(0xFF10B981),
          surface: Color(0xFF111827),
        ),
      ),
      home: const OfficerLoginScreen(),
    );
  }
}
