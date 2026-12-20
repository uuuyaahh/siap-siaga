import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/home_screen.dart';
import 'services/api_service.dart';
import 'theme/siaga_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiService.loadSavedEndpoint();
  try {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: SiagaColors.bgSurface,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  } catch (_) {}
  runApp(const SiagaLaporApp());
}

class SiagaLaporApp extends StatelessWidget {
  const SiagaLaporApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    );

    return MaterialApp(
      title: 'Siap Siaga Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: SiagaColors.bgPrimary,
        primaryColor: SiagaColors.accentRed,
        colorScheme: const ColorScheme.dark(
          primary: SiagaColors.accentRed,
          secondary: SiagaColors.accentSky,
          surface: SiagaColors.bgSurface,
          error: SiagaColors.accentRed,
          onPrimary: Colors.white,
          onSurface: SiagaColors.textPrimary,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: SiagaColors.bgSurface,
          foregroundColor: SiagaColors.textPrimary,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: SiagaColors.bgSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: SiagaColors.borderSubtle),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: SiagaColors.bgElevated,
          contentTextStyle: GoogleFonts.plusJakartaSans(
            color: SiagaColors.textPrimary,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        dividerColor: SiagaColors.borderSubtle,
        fontFamily: 'Roboto',
        textTheme: baseTextTheme,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
