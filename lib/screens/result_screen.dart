import 'package:flutter/material.dart';

import '../models/scan_result.dart';
import '../services/history_store.dart';
import '../services/ai_scan_service.dart';
import '../services/deep_check_prompt.dart';
import '../services/l10n.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';
import '../widgets/scan_tile.dart';

/// Hasil Analisis — sesuai referensi:
/// header "Hasil Analisis", product card (thumb + nama + subline),
/// verdict pill besar (AMAN/CEK LANJUT/BERISIKO),
/// "Bahan yang ditandai" (Gelatin, E471) + "12 bahan lainnya aman",
/// tombol "Simpan ke Riwayat" hijau + "Pindai Ulang" outline.
class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.result,
    this.onScanAgain,
    this.autoSave = true,
  });

  final ScanResult result;
  final VoidCallback? onScanAgain;

  /// The sample run on Home is a demo and must NOT pollute History, but it
  /// still opens the real result screen.
  final bool autoSave;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _saved = false;

  /// Latest live result (own scan only), used so saving persists the cloud
  /// explanation that may have arrived after the screen opened.
  ScanResult? _live;

  /// User-chosen name for this scan (null = use the heuristic / fallback).
  String? _name;

  /// Rename the current scan. The user's name is authoritative: it is written
  /// straight to History and never overwritten by the deep-check.
  Future<void> _rename(ScanResult r) async {
    final ctrl = TextEditingController(text: (_name ?? r.productName ?? '').trim());
    final entered = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('result.renameTitle'),
            style: tx(size: 16, weight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: ctrl,
              autofocus: true,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(hintText: t('result.renameHint')),
              onSubmitted: (v) => Navigator.of(ctx).pop(v),
            ),
            Text(t('result.renameEmpty'),
                style: tx(size: 11, color: Tok.inkMute)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(t('result.renameCancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text),
            child: Text(t('result.rename')),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (entered == null) return;
    final clean = entered.trim().replaceAll(RegExp(r'\s+'), ' ');
    setState(() => _name = clean.isEmpty ? null : clean);
    _live = (_live ?? widget.result).copyWith(
      resetName: clean.isEmpty,
      productName: clean.isEmpty ? null : clean,
      nameLocked: true,
    );
    // Update the stored record too (it is auto-saved on open).
    await HistoryStore.instance.rename(widget.result.timestamp, clean);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t('result.renamedToast')),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    // Auto-save: every result the user opens lands in history, so nothing is
    // lost when they forget the (previously manual) Save button. A failed
    // capture is not a verdict and is never saved.
    if (widget.autoSave) {
      _save();
    } else {
      _syncSavedFromHistory();
    }
  }

  /// The sample opens the result without saving; still reflect reality if the
  /// same scan is already in History.
  Future<void> _syncSavedFromHistory() async {
    final all = await HistoryStore.instance.load();
    if (!mounted) return;
    setState(() => _saved = all.any((x) => widget.result.isSameScan(x)));
  }

  @override
  Widget build(BuildContext context) {
    // Listen to the live cloud deep-check state so an answer that lands
    // after this screen opened still updates the explanation card (instead
    // of the pending spinner spinning forever).
    return ValueListenableBuilder<ScanResult?>(
      valueListenable: AiScanService.instance.cloudResult,
      builder: (context, live, _) => _buildBody(live),
    );
  }

  Widget _buildBody(ScanResult? live) {
    // Only adopt the live result when it belongs to THIS scan.
    final ownLive = widget.result.isSameScan(live) ? live : null;
    if (ownLive != null) _live = ownLive;
    final r = ownLive ?? widget.result;
    // User rename overrides whatever the heuristic produced (and survives the
    // cloud deep-check, which only touches explanation fields).
    final shown =
        _name == null ? r : r.copyWith(productName: _name, nameLocked: true);

    final (verdictColor, verdictIcon, verdictInk) = switch (r.status) {
      ScanStatus.aman => (Tok.safe, Icons.check_rounded, Colors.white),
      ScanStatus.cekLanjut => (Tok.warn, Icons.help_outline, Tok.warnInk),
      ScanStatus.berisiko => (Tok.danger, Icons.priority_high_rounded, Colors.white),
    };

    final flagged = r.issues
        .where((i) => i.issueStatus != ScanStatus.aman)
        .toList();
    final safeCount =
        r.issues.where((i) => i.issueStatus == ScanStatus.aman).length;
    // Use the CLEANED ingredient list. Re-splitting rawText brought the
    // whole nutrition panel into the count ("133 other ingredients" for a
    // snack with ~30 real ingredients).
    final checked = r.ingredients;
    final safeTotal = checked.isNotEmpty
        ? (checked.length - flagged.length).clamp(0, checked.length)
        : safeCount;

    return Scaffold(
      backgroundColor: Tok.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ---- header ----
            Padding(
              padding: const EdgeInsets.fromLTRB(Tok.pad, 8, Tok.pad, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const Icon(Icons.arrow_back_ios_new,
                        size: 18, color: Tok.ink),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Center(
                      child: Text(t('result.title'),
                          style: tx(size: 15.5, weight: FontWeight.w800,
                              color: Tok.ink)),
                    ),
                  ),
                  const SizedBox(width: 26),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(Tok.pad, 4, Tok.pad, 20),
                children: [
                  // ---- failed read: no verdict, tell the user why ----
                  if (r.outcome != ScanOutcome.ok) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Tok.warnSoft,
                        borderRadius: BorderRadius.circular(Tok.radiusSm),
                        border: Border.all(
                            color: Tok.warn.withValues(alpha: 0.4)),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.center_focus_strong_rounded,
                              size: 34, color: Tok.warnInk),
                          const SizedBox(height: 10),
                          Text(
                            r.outcome == ScanOutcome.noIngredientList
                                ? t('result.noList')
                                : t('result.unreadable'),
                            textAlign: TextAlign.center,
                            style: tx(
                                size: 13,
                                weight: FontWeight.w700,
                                color: Tok.warnInk,
                                height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // ---- product card ----
                  ScanTile(result: shown, hideChevron: true),
                  const SizedBox(height: 8),
                  _nameRow(r),
                  const SizedBox(height: 12),

                  // ---- nutrition panel detected → redirect user ----
                  if (r.nutritionLikely && r.outcome == ScanOutcome.ok) ...[
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: Tok.warnSoft,
                        borderRadius: BorderRadius.circular(Tok.radiusSm),
                        border: Border.all(
                            color: Tok.warn.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline_rounded,
                              size: 16, color: Tok.warnInk),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'This looks like the nutrition panel — please '
                              'scan the ingredients list on the pack.',
                              style: tx(
                                  size: 12,
                                  weight: FontWeight.w700,
                                  color: Tok.warnInk,
                                  height: 1.45),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // ---- verdict bar (only when a verdict is meaningful) ----
                  if (r.outcome == ScanOutcome.ok)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: verdictColor,
                        borderRadius: BorderRadius.circular(Tok.radiusSm),
                      ),
                      child: Row(
                        children: [
                          Icon(verdictIcon, size: 26, color: verdictInk),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.statusLabel(),
                                    style: tx(
                                        size: 15,
                                        weight: FontWeight.w800,
                                        color: verdictInk,
                                        letterSpacing: 0.8)),
                                const SizedBox(height: 2),
                                Text(
                                  _verdictDesc(r, flagged.length),
                                  style: tx(
                                      size: 11.5,
                                      color:
                                          verdictInk.withValues(alpha: 0.85)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (r.outcome != ScanOutcome.ok) ...[
                    const SizedBox(height: 24),
                    Center(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.photo_camera_outlined,
                            size: 18),
                        label: const Text('Scan Again'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // ---- bahan yang ditandai ----
                  if (flagged.isNotEmpty) ...[
                    Text(t('result.flagged'),
                        style: tx(
                            size: 13.5,
                            weight: FontWeight.w800,
                            color: Tok.ink)),
                    const SizedBox(height: 9),
                    ...flagged.map((i) => Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: _issueCard(i),
                        )),
                  ] else ...[
                    Text(t('result.checked'),
                        style: tx(
                            size: 13.5,
                            weight: FontWeight.w800,
                            color: Tok.ink)),
                    const SizedBox(height: 9),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Tok.card,
                        borderRadius:
                            BorderRadius.circular(Tok.radiusSm),
                        border: Border.all(color: Tok.line),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: Tok.safeSoft,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Icon(Icons.check_rounded,
                                size: 19, color: Tok.safe),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _amanSummary(r),
                              style: tx(
                                  size: 12.5,
                                  color: Tok.ink,
                                  height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),

                  // ---- "12 bahan lainnya terdeteksi aman" ----
                  if (safeTotal > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle_outline,
                              size: 16, color: Tok.safe),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              t.f('result.safeOthers', {'n': '$safeTotal'}),
                              style: tx(
                                  size: 12,
                                  weight: FontWeight.w600,
                                  color: Tok.inkSoft),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),

                  // ---- cloud explanation / pending hint ----
                  if (r.cloudExplanation != null) ...[
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: Tok.emSoft,
                        borderRadius:
                            BorderRadius.circular(Tok.radiusSm),
                        border: Border.all(
                            color: Tok.em.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.auto_awesome,
                                  size: 15, color: Tok.emSolid),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(t('result.cloud'),
                                    style: tx(
                                        size: 11,
                                        weight: FontWeight.w800,
                                        color: Tok.emSolid)),
                              ),
                              // Runtime proof badge: which engine answered.
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Tok.emSolid.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  AiScanService.instance.lastInferenceSource,
                                  style: tx(
                                      size: 9,
                                      weight: FontWeight.w800,
                                      color: Tok.emSolid),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Text(deepCheckBody(r.cloudExplanation!),
                              style: tx(
                                  size: 12,
                                  color: Tok.ink,
                                  height: 1.55)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ]
                  else if (_cloudSettledAsFailed(r)) ...[
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0x1AB45309),
                        borderRadius: BorderRadius.circular(Tok.radiusSm),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.cloud_off_rounded,
                              size: 14, color: Color(0xFFB45309)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                                "You're offline — this verdict is from the "
                                'on-device check only. Deep-check will run '
                                "when you're back online.",
                                style: tx(
                                    size: 11.5,
                                    color: const Color(0xFFB45309),
                                    height: 1.45)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ]
                  else if (r.perluCloud && !r.cloudDone && _cloudWaitingFor(r)) ...[
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: Tok.warnSoft,
                        borderRadius: BorderRadius.circular(Tok.radiusSm),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Tok.warnInk),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(t('result.cloudPending'),
                                style: tx(
                                    size: 11.5,
                                    color: Tok.warnInk,
                                    height: 1.45)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // ---- komposisi mentah (collapsible) ----
                  if ((r.rawText ?? '').isNotEmpty)
                    _rawTextSection(r),
                  const SizedBox(height: 16),

                  // ---- tombol ----
                  // The scan is saved automatically when the result opens,
                  // so there is no "Save" step to forget. The button now
                  // removes it again (undo).
                  if (r.outcome == ScanOutcome.ok) ...[
                    primaryBtn(
                      _saved ? t('result.removeFromHistory') : t('result.save'),
                      _saved ? _remove : _save,
                      icon: _saved
                          ? Icons.bookmark_remove_outlined
                          : Icons.bookmark_add_outlined,
                    ),
                    const SizedBox(height: 10),
                  ],
                  _outlineBtn(t('result.scanAgain'),
                      widget.onScanAgain ??
                          () => Navigator.of(context).maybePop()),
                  const SizedBox(height: 12),

                  // ---- tips ----
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Tok.warnSoft,
                      borderRadius:
                          BorderRadius.circular(Tok.radiusSm),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.lightbulb_outline,
                            size: 16, color: Tok.warnInk),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            t('result.tips'),
                            style: tx(
                                size: 11.5,
                                color: Tok.warnInk,
                                height: 1.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The service tracks ONE deep-check at a time; its global phase only
  /// describes this scan when the ids match (or the id is unknown for legacy
  /// records).
  bool _cloudBelongsTo(ScanResult r) {
    final id = AiScanService.instance.cloudScanId;
    if (id == null || r.scanId == null) return true;
    return id == r.scanId;
  }

  /// Failed deep-check for THIS scan: show the offline card instead of a
  /// spinner that never resolves (the old bug: cloud finished, UI kept
  /// saying "deep-check in progress"). When the service is busy with a
  /// different scan we know nothing about this one, so claim nothing.
  bool _cloudSettledAsFailed(ScanResult r) {
    if (!r.perluCloud || r.cloudDone) return false;
    if ((r.cloudError ?? '').isNotEmpty) return true;
    if (!_cloudBelongsTo(r)) return false;
    return AiScanService.instance.cloudPhase == CloudPhase.failed;
  }

  bool _cloudWaitingFor(ScanResult r) {
    if (!_cloudBelongsTo(r)) return false;
    final phase = AiScanService.instance.cloudPhase;
    return phase == CloudPhase.waiting;
  }

  /// Tap-to-rename row under the product card. The title always comes from
  /// [ScanResult.displayTitle] so an unnamed composition scan reads
  /// "Unnamed scan · E471" instead of an OCR fragment.
  Widget _nameRow(ScanResult r) {
    final title = _name ?? r.displayTitle;
    return GestureDetector(
      onTap: () => _rename(r),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: Tok.card,
          borderRadius: BorderRadius.circular(Tok.radiusSm),
          border: Border.all(color: Tok.line),
        ),
        child: Row(
          children: [
            const Icon(Icons.edit_outlined, size: 15, color: Tok.emSolid),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tx(size: 12.5, weight: FontWeight.w700, color: Tok.ink),
              ),
            ),
            const SizedBox(width: 8),
            Text(t('result.nameEditHint'),
                style: tx(size: 10.5, weight: FontWeight.w600,
                    color: Tok.inkMute)),
          ],
        ),
      ),
    );
  }

  String _verdictDesc(ScanResult r, int flaggedCount) {
    switch (r.status) {
      case ScanStatus.aman:
        return t('result.amanDesc');
      case ScanStatus.cekLanjut:
        return t.f('result.cekDesc', {'n': '$flaggedCount'});
      case ScanStatus.berisiko:
        return t.f('result.berisikoDesc', {'n': '$flaggedCount'});
    }
  }

  Widget _issueCard(IngredientIssue i) {
    final (bg, border, iconColor, icon) =
        switch (i.issueStatus) {
      ScanStatus.berisiko => (
          Tok.dangerSoft,
          Tok.danger.withValues(alpha: 0.3),
          Tok.danger,
          Icons.priority_high_rounded,
        ),
      _ => (
          Tok.warnSoft,
          Tok.warn.withValues(alpha: 0.4),
          Tok.warnInk,
          Icons.help_outline,
        ),
    };

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Tok.radiusSm),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        i.name,
                        style: tx(
                            size: 13,
                            weight: FontWeight.w800,
                            color: Tok.ink),
                      ),
                    ),
                    if (i.issueStatus == ScanStatus.cekLanjut)
                      Text(t('result.cekLanjutTag'),
                          style: tx(
                              size: 9,
                              weight: FontWeight.w800,
                              color: Tok.warnInk,
                              letterSpacing: 0.4)),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  i.reason,
                  style: tx(
                      size: 11.5,
                      color: Tok.inkSoft,
                      height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rawTextSection(ScanResult r) {
    final parts = (r.rawText ?? '')
        .split(RegExp(r'[,;\n]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Tok.card,
        borderRadius: BorderRadius.circular(Tok.radiusSm),
        border: Border.all(color: Tok.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t('result.composition'),
              style: tx(size: 12, weight: FontWeight.w800, color: Tok.ink)),
          const SizedBox(height: 6),
          Text(parts.join(', '),
              style: tx(size: 11.5, color: Tok.inkSoft, height: 1.55)),
        ],
      ),
    );
  }

  Future<void> _save() async {
    // Save the LIVE result so a cloud explanation that landed after this
    // screen opened is persisted too, not the frozen constructor argument.
    final base = _live ?? widget.result;
    // A capture with no readable ingredient list has no verdict; saving it
    // would put a SAFE-looking row in History forever.
    if (base.outcome != ScanOutcome.ok) return;
    final toSave = (_name == null || _name!.isEmpty)
        ? base
        : base.copyWith(productName: _name, nameLocked: true);
    await HistoryStore.instance.add(toSave);
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t('result.savedToast')),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _remove() async {
    await HistoryStore.instance.remove(_live ?? widget.result);
    if (!mounted) return;
    setState(() => _saved = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t('result.removedToast')),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// "Ingredients checked" copy: up to five CLEAN ingredients, never a raw
  /// OCR fragment. A joined raw fragment used to render as one giant fake
  /// ingredient ("and milk, Contain Allergens, seeingredin etc.").
  String _amanSummary(ScanResult r) {
    final clean = r.ingredients
        .where((s) => s.trim().length >= 3)
        .take(5)
        .toList();
    if (clean.isEmpty) {
      // Fall back to the clean raw text only if it exists; never the panel.
      final parts = (r.rawText ?? '')
          .split(RegExp(r'[,;\n]'))
          .map((s) => s.trim())
          .where((s) => s.length >= 3 && s.length <= 40)
          .take(3)
          .toList();
      if (parts.isEmpty) return t('result.amanSummary');
      return t.f('result.amanSummaryList', {'list': parts.join(', ')});
    }
    final head = clean.join(', ');
    if (r.ingredients.length > clean.length) {
      final more = r.ingredients.length - clean.length;
      return '$head — +$more more checked, all safe.';
    }
    return t.f('result.amanSummaryList', {'list': head});
  }

  Widget _outlineBtn(String text, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: Tok.card,
            borderRadius: BorderRadius.circular(Tok.radiusSm),
            border: Border.all(color: Tok.emSolid, width: 1.3),
          ),
          child: Center(
            child: Text(
              text,
              style: tx(
                  size: 14.5,
                  weight: FontWeight.w800,
                  color: Tok.emSolid),
            ),
          ),
        ),
      );
}
