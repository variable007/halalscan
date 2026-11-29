import 'package:flutter/material.dart';

import '../services/l10n.dart';

enum ScanStatus { aman, cekLanjut, berisiko }

/// Whether the capture actually contained a readable ingredient list.
///
/// A pipeline that answers SAFE for every failed read hides real haram
/// ingredients: a photo that only caught the nutrition panel (and missed the
/// paragraph containing cooking wine) used to render a confident SAFE.
enum ScanOutcome {
  /// Ingredient list found and parsed; a verdict is meaningful.
  ok,

  /// Text read fine but no KOMPOSISI / INGREDIENT anchor and no usable
  /// ingredient tokens — likely only the nutrition panel.
  noIngredientList,

  /// Almost nothing readable (wrong script, blur, one line of branding).
  unreadable,
}

class ScanResult {
  final DateTime timestamp;
  final String? productName;
  final ScanStatus status;
  final List<IngredientIssue> issues;
  final double confidence;
  final bool isOnDevicePath;
  final String? cloudExplanation;
  final bool cloudDone;
  final String? rawText;
  final bool nutritionLikely;
  final bool perluCloud;
  final String? cloudError;
  final String? country;

  /// Cleaned ingredient tokens actually screened on-device (after nutrition
  /// panel removal, junk filtering, E-number recovery). This is the ONLY
  /// source for "N ingredients checked" — never a re-split of [rawText],
  /// which still contains panel text and OCR debris.
  final List<String> ingredients;
  final ScanOutcome outcome;

  /// True once the user renamed this scan. A user-chosen name must never be
  /// overwritten by a later heuristic or by the cloud deep-check.
  final bool nameLocked;

  /// Stable identity for one scan. The cloud deep-check is asynchronous, so
  /// an answer can land after the result screen opened (or for a different
  /// scan altogether); comparing timestamps was brittle — two screens must
  /// match on this id instead.
  final String? scanId;

  ScanResult({
    required this.timestamp,
    this.productName,
    required this.status,
    required this.issues,
    required this.confidence,
    required this.isOnDevicePath,
    this.cloudExplanation,
    this.cloudDone = false,
    this.rawText,
    this.perluCloud = false,
    this.cloudError,
    this.country,
    this.nutritionLikely = false,
    this.ingredients = const [],
    this.outcome = ScanOutcome.ok,
    this.nameLocked = false,
    this.scanId,
  });

  /// Copy with cloud/deep-check fields replaced — used when the cloud answer
  /// lands after the result screen is already open.
  ScanResult copyWith({
    String? productName,
    String? cloudExplanation,
    bool? cloudDone,
    String? cloudError,
    bool? nameLocked,
    /// Set to clear [productName] back to "unnamed" (copyWith's `??` cannot).
    bool resetName = false,
  }) =>
      ScanResult(
        timestamp: timestamp,
        productName: resetName ? null : (productName ?? this.productName),
        status: status,
        issues: issues,
        confidence: confidence,
        isOnDevicePath: isOnDevicePath,
        cloudExplanation: cloudExplanation ?? this.cloudExplanation,
        cloudDone: cloudDone ?? this.cloudDone,
        rawText: rawText,
        perluCloud: perluCloud,
        cloudError: cloudError ?? this.cloudError,
        country: country,
        nutritionLikely: nutritionLikely,
        ingredients: ingredients,
        outcome: outcome,
        nameLocked: nameLocked ?? this.nameLocked,
        scanId: scanId,
      );

  /// True when [other] is this same scan record (id first, timestamp for
  /// legacy rows written before scan ids existed).
  bool isSameScan(ScanResult? other) {
    if (other == null) return false;
    if (scanId != null && other.scanId != null) return scanId == other.scanId;
    return timestamp == other.timestamp;
  }

  /// Title shown on cards and in the result header.
  ///
  /// A capture of only the composition panel has no product name in frame, so
  /// the truthful title is "Unnamed scan", optionally disambiguated with the
  /// first flagged additive ("Unnamed scan · E471"). Raw OCR fragments must
  /// never end up here.
  String get displayTitle {
    final n = (productName ?? '').trim();
    if (n.isNotEmpty) return n;
    final tag = _fallbackTag;
    return tag == null ? t('result.noName') : '${t('result.noName')} · $tag';
  }

  String? get _fallbackTag {
    for (final issue in issues) {
      final name = issue.name.trim();
      if (name.isEmpty) continue;
      final e = RegExp(r'E\s?\d{3,4}[a-z]?', caseSensitive: false)
          .firstMatch(name);
      if (e != null) return e.group(0)!.replaceAll(' ', '').toUpperCase();
      return name.length <= 18 ? name : '${name.substring(0, 17)}…';
    }
    return null;
  }

  String statusLabel() {
    switch (status) {
      case ScanStatus.aman:
        return t('status.aman');
      case ScanStatus.cekLanjut:
        return t('status.cekLanjut');
      case ScanStatus.berisiko:
        return t('status.berisiko');
    }
  }

  Color statusColor() {
    switch (status) {
      case ScanStatus.aman:
        return const Color(0xFF15803D);
      case ScanStatus.cekLanjut:
        return const Color(0xFFB45309);
      case ScanStatus.berisiko:
        return const Color(0xFFB91C1C);
    }
  }

  Color statusBg() {
    switch (status) {
      case ScanStatus.aman:
        return const Color(0xFFE3F6E9);
      case ScanStatus.cekLanjut:
        return const Color(0xFFFEF3C7);
      case ScanStatus.berisiko:
        return const Color(0xFFFDE8E8);
    }
  }
}

class IngredientIssue {
  final String name;
  final String reason;
  final ScanStatus issueStatus;

  IngredientIssue({
    required this.name,
    required this.reason,
    required this.issueStatus,
  });
}