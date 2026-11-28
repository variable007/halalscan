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
  });

  /// Copy with cloud/deep-check fields replaced — used when the cloud answer
  /// lands after the result screen is already open.
  ScanResult copyWith({
    String? productName,
    String? cloudExplanation,
    bool? cloudDone,
    String? cloudError,
  }) =>
      ScanResult(
        timestamp: timestamp,
        productName: productName ?? this.productName,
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
      );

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