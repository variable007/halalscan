import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';

import 'services/l10n.dart';
import 'services/user_profile.dart';
import 'theme/tok.dart';
import 'widgets/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Bahasa tersimpan di SharedPreferences — muat sebelum app pertama dirender
  // supaya tidak ada kedipan teks ID→EN.
  await L10n.instance.load();
  T.instance.refresh();
  await UserProfile.instance.load();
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

/// MaterialApp wrapper yang rebuild saat bahasa aktif berubah.
class HalalScanApp extends StatefulWidget {
  const HalalScanApp({super.key});

  @override
  State<HalalScanApp> createState() => _HalalScanAppState();
}

class _HalalScanAppState extends State<HalalScanApp> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: L10n.instance,
      builder: (context, _) => MaterialApp(
        title: 'HalalScan',
        debugShowCheckedModeBanner: false,
        locale: L10n.instance.lang.locale,
        supportedLocales: const [Locale('id'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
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
