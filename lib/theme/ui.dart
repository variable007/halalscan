import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/scan_result.dart';
import 'tok.dart';

/// Fungsi style global — semua layar pakai ini biar konsisten mockup.
/// Font: Plus Jakarta Sans (mockup pakai font ini).

TextStyle tx({
  double? size,
  FontWeight? weight,
  Color? color,
  double? letterSpacing,
  double? height,
}) =>
    GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );

/// Label kecil uppercase (mis. "JALUR AI AKTIF", "BAHAN KRITIS").
TextStyle lblStyle({Color color = Tok.inkMute}) => tx(
      size: 9.5,
      weight: FontWeight.w800,
      letterSpacing: 1.2,
      color: color,
    );

/// Chip / pill kecil.
Widget chip({
  required String text,
  required Color bg,
  required Color fg,
  Color? border,
  double fontSize = 10,
}) =>
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Text(
        text,
        style: tx(size: fontSize, weight: FontWeight.w700, color: fg),
      ),
    );

Widget pill(String text, ScanStatus status) {
  final (bg, fg) = switch (status) {
    ScanStatus.aman => (Tok.safeSoft, Tok.safe),
    ScanStatus.cekLanjut => (Tok.warnSoft, Tok.warnInk),
    ScanStatus.berisiko => (Tok.dangerSoft, Tok.danger),
  };
  return chip(text: text, bg: bg, fg: fg, fontSize: 9.5);
}

/// Label section uppercase.
Widget sectionLbl(String text, {Color color = Tok.inkMute}) =>
    Text(text.toUpperCase(), style: lblStyle(color: color));

/// Card putih dengan border netral.
Widget card({
  required Widget child,
  EdgeInsets padding = const EdgeInsets.all(11),
  double radius = 16,
  Color color = Colors.white,
  Color borderColor = Tok.line,
  double borderWidth = 1,
}) =>
    Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: child,
    );

/// Tombol primary (emerald, gradient sesuai referensi).
Widget primaryBtn(
  String text,
  VoidCallback? onTap, {
  double radius = 16,
  EdgeInsets padding = const EdgeInsets.symmetric(vertical: 16),
  IconData? icon,
}) =>
    GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Tok.emLight, Tok.emBright],
          ),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: Tok.em.withValues(alpha: 0.28),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: Colors.white),
              const SizedBox(width: 8),
            ],
            Text(
              text,
              style: tx(size: 15, weight: FontWeight.w800, color: Colors.white),
            ),
          ],
        ),
      ),
    );

/// Disclaimer bawah layar.
Widget disclaimer(String text) => Container(
      padding: const EdgeInsets.only(top: 7),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Tok.dash, style: BorderStyle.solid)),
      ),
      child: Text(
        text,
        style: tx(size: 9.5, color: Tok.inkMute, height: 1.45),
      ),
    );

/// Spacer fleksibel (mockup pakai .spacer).
const spacer = Spacer();
