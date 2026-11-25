import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'widgets/app_shell.dart';
import 'theme/tok.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // google-services.json menyediakan FirebaseOptions default di Android.
  await FirebaseInit.ensure();
  runApp(const HalalScanApp());
}

/// Firebase init yang tidak pernah mematikan app saat offline / config rusak.
class FirebaseInit {
  static Future<bool> ensure() async {
    try {
      await Firebase.initializeApp();
      return true;
    } catch (e) {
      debugPrint('Firebase init gagal (app tetap jalan offline): $e');
      return false;
    }
  }
}

class HalalScanApp extends StatelessWidget {
  const HalalScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: MaterialApp(
      title: 'HalalScan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Tok.em,
          brightness: Brightness.light,
        ).copyWith(
          primary: Tok.em,
          secondary: Tok.em,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: Tok.bg,
        fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
        dividerColor: Tok.line,
      ),
      home: const AppShell(),
      ),
    );
  }
}
