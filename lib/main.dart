import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:halalscan/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // google-services.json menyediakan FirebaseOptions default di Android.
  await Firebase.initializeApp();
  runApp(const HalalScanApp());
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
          seedColor: const Color(0xFF0C6B44),
          brightness: Brightness.light,
        ),
        fontFamily: 'PlusJakartaSans',
      ),
      home: const HomeScreen(),
    );
  }
}