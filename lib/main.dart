import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'services/user_profile.dart';
import 'theme/tok.dart';
import 'widgets/splash_screen.dart';

/// Static App Check debug token for distributed test builds.
/// Injected at build time via --dart-define (never committed to the repo).
/// Registered in the Firebase console; rotate before production.
const String kStaticAppCheckToken = String.fromEnvironment(
  'APP_CHECK_DEBUG_TOKEN',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await UserProfile.instance.load();
  // google-services.json provides default FirebaseOptions on Android.
  await FirebaseInit.ensure();
  runApp(const HalalScanApp());
}

/// Firebase init that never crashes the app when offline / misconfigured.
class FirebaseInit {
  static Future<bool> ensure() async {
    try {
      await Firebase.initializeApp();
      // Firebase AI Logic requires App Check. Debug providers are accepted
      // for the hackathon submission (Play Integrity in production).
      // Static debug token: registered in the Firebase console, baked into
      // every distributed build so judge devices pass App Check with zero
      // setup. Rotate + move to Play Integrity before production.
      await FirebaseAppCheck.instance.activate(
        providerAndroid: const AndroidDebugProvider(
          debugToken: kStaticAppCheckToken,
        ),
      );
      return true;
    } catch (e) {
      debugPrint('Firebase init failed (app keeps running offline): $e');
      return false;
    }
  }
}

class HalalScanApp extends StatelessWidget {
  const HalalScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
      home: const SplashScreen(),
    );
  }
}
