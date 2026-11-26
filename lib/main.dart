import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'services/user_profile.dart';
import 'theme/tok.dart';
import 'widgets/splash_screen.dart';

/// App Check debug token (surfaced in Settings → About for console registration).
final ValueNotifier<String?> gAppCheckDebugToken = ValueNotifier(null);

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
      await FirebaseAppCheck.instance.activate(
        providerAndroid: const AndroidDebugProvider(),
      );
      // Surface the debug token so it can be registered in the console
      // without adb (Settings → About → Debug token).
      FirebaseAppCheck.instance.onTokenChange.listen((token) {
        gAppCheckDebugToken.value = token;
        debugPrint('App Check debug token: $token');
      });
      // Explicitly fetch: onTokenChange only fires after a fetch/exchange.
      final debugToken = await FirebaseAppCheck.instance.getToken();
      gAppCheckDebugToken.value = debugToken;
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
