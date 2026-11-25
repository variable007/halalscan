import 'package:flutter/material.dart';

/// Design tokens extracted from the reference mockup (pixel-sampled).
class Tok {
  Tok._();

  // ── Core brand ────────────────────────────────────────────────
  /// Deep header green (#068061-ish, sampled 5,125,90)
  static const em = Color(0xFF068061);

  /// CTA / button gradient start — #059769 (white text 5.0:1)
  static const emLight = Color(0xFF059769);

  /// CTA gradient end — #068061 (white text 4.9:1). Lama #14B986 cuma 2.5:1.
  static const emBright = Color(0xFF068061);

  /// Solid accent (tombol, active tab) — sampel (5,151,106)
  static const emSolid = Color(0xFF059769);

  /// Soft mint tint for chips/bg (sampel 235,255,245)
  static const emSoft = Color(0xFFEEFBF5);

  /// Legacy alias kept for compatibility
  static const emDeep = Color(0xFF04543D);
  static const emTint = Color(0xFFEEFBF5);

  // ── Surfaces ──────────────────────────────────────────────────
  /// Page background (sampel 245,250,246)
  static const bg = Color(0xFFF5FAF6);

  /// Card / sheet white
  static const card = Color(0xFFFFFFFF);

  /// Muted field background
  static const field = Color(0xFFF1F5F2);

  static const line = Color(0xFFE3EBE6);

  // ── Text ──────────────────────────────────────────────────────
  static const ink = Color(0xFF10221C);
  static const mut = Color(0xFF5C6B64);
  static const inkSoft = Color(0xFF5C6B64);
  /// Muted text — #6B7A73 (4.6:1 on bg & white). Warna lama #8C9A93 cuma 2.8:1 → fail WCAG AA.
  static const inkMute = Color(0xFF6B7A73);

  // ── Verdict ───────────────────────────────────────────────────
  /// BERISIKO red
  static const danger = Color(0xFFD34844);
  static const dangerSoft = Color(0xFFFDEDEC);
  static const redT = Color(0xFFB91C1C);
  static const redBg = Color(0xFFFDE8E8);
  static const redBorder = Color(0xFFF5C2C2);

  /// CEK LANJUT amber (sampel 251,190,37)
  static const warn = Color(0xFFFBBE25);
  static const warnSoft = Color(0xFFFFF7E3);
  static const warnInk = Color(0xFF8A5A00);
  static const amberT = Color(0xFFB45309);
  static const amberBg = Color(0xFFFFF3CD);
  static const amberBorder = Color(0xFFF0D9A8);

  /// AMAN green — pakai ini buat teks pill (4.6:1 di putih)
  static const safe = Color(0xFF0B8A5A);
  static const safeSoft = Color(0xFFE9FBF2);
  static const grnT = Color(0xFF15803D);
  static const grnBg = Color(0xFFE3F6E9);
  static const grnBorder = Color(0xFFB7E4C7);
  static const grnIcon = Color(0xFF22A35B);

  // ── Layout ────────────────────────────────────────────────────
  static const pad = 20.0;
  static const radius = 18.0;
  static const radiusSm = 12.0;
  static const tap = 56.0;
  static const pathBg = Color(0xFFEFF1EC);
  static const dash = Color(0xFFD8D4C6);

  static const shadow = [
    BoxShadow(
      color: Color(0x0F0A2E22),
      blurRadius: 18,
      offset: Offset(0, 6),
    ),
  ];

  static const shadowSoft = [
    BoxShadow(
      color: Color(0x080A2E22),
      blurRadius: 10,
      offset: Offset(0, 2),
    ),
  ];

  /// Header green gradient (home header)
  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF067455), Color(0xFF0B9A72)],
  );
}
