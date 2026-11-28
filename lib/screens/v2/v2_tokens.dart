import 'package:flutter/material.dart';

/// Tokens pixel-sampled from halalscan-home-v2-mockup.html (:root block).
class V2 {
  V2._();

  static const green900 = Color(0xFF0B6B43);
  static const green700 = Color(0xFF0E7A4F);
  static const green500 = Color(0xFF12995F);
  static const greenSolid = Color(0xFF0E8A54);
  static const greenDeep = Color(0xFF0A5C39);

  static const page = Color(0xFFF4F8F5);
  static const ink = Color(0xFF12291D);
  static const inkSoft = Color(0xFF5A6E62);
  static const inkFaint = Color(0xFF8CA294);
  static const card = Color(0xFFFFFFFF);
  static const line = Color(0xFFE4EEE7);

  static const amberBg = Color(0xFFFDF3DC);
  static const amberInk = Color(0xFFA96A12);
  static const amberChip = Color(0xFFFBEFC9);

  static const emptyIconBg = Color(0xFFE7F4EC);
  static const navIdle = Color(0xFF93A89A);
  static const greenBright = Color(0xFF17C37F);

  // history summary bar segments
  static const segSafe = Color(0xFF22A06F);
  static const segCheck = Color(0xFFE3AA2E);
  static const segRisky = Color(0xFFE05A5A);

  // verdict tints (tile background / ink) — mockup history cards
  static const safeInk = Color(0xFF0A7A52);
  static const safeBg = Color(0xFFE2F4EA);
  static const checkInk = Color(0xFF96690A);
  static const checkBg = Color(0xFFFDF2D3);
  static const riskyInk = Color(0xFFC93A3A);
  static const riskyBg = Color(0xFFFDECEC);
  static const chevSoft = Color(0xFFB9C9BE);

  static const radius = 20.0;

  /// header: linear-gradient(160deg, green900 0%, green700 52%, green500 100%)
  static const headerGradient = LinearGradient(
    begin: Alignment(-0.34, -1.0),
    end: Alignment(0.34, 1.0),
    colors: [green900, green700, green500],
    stops: [0.0, 0.52, 1.0],
  );

  /// sample-btn: linear-gradient(180deg, green500, greenSolid)
  static const ctaGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [green500, greenSolid],
  );

  /// nav-scan-btn: linear-gradient(160deg, green500, green700)
  static const navScanGradient = LinearGradient(
    begin: Alignment(-0.34, -1.0),
    end: Alignment(0.34, 1.0),
    colors: [green500, green700],
  );
}
