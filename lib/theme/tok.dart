import 'package:flutter/material.dart';

/// Design tokens — disalin persis dari mockup-halalscan.html (:root).
class Tok {
  Tok._();

  // Emerald (halal / segar / terpercaya)
  static const em = Color(0xFF0C6B44);
  static const emDeep = Color(0xFF084C31);
  static const emTint = Color(0xFFE7F4EC);
  static const emLight = Color(0xFF0E7A4F);

  // Netral
  static const ink = Color(0xFF14231B);
  static const mut = Color(0xFF5C6B62);
  static const bg = Color(0xFFF8F7F3);
  static const line = Color(0xFFE5E2D8);
  static const muted2 = Color(0xFF9AA39C);
  static const dash = Color(0xFFD8D4C6);

  // Amber (perlu cek)
  static const amberT = Color(0xFFB45309);
  static const amberBg = Color(0xFFFEF3C7);
  static const amberBorder = Color(0xFFF0D9A8);

  // Merah (berisiko)
  static const redT = Color(0xFFB91C1C);
  static const redBg = Color(0xFFFDE8E8);
  static const redBorder = Color(0xFFF5C2C2);

  // Hijau (aman)
  static const grnT = Color(0xFF15803D);
  static const grnBg = Color(0xFFE3F6E9);
  static const grnBorder = Color(0xFFB7E4C7);
  static const grnIcon = Color(0xFF22A35B);

  // Path (netral)
  static const pathBg = Color(0xFFEFF1EC);

  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [emLight, emDeep],
    stops: [0.0, 0.9],
  );
}
