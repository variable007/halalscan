import 'package:flutter/material.dart';

import '../data/additive_data.dart';
import '../screens/v2/v2_tokens.dart';
import '../services/l10n.dart';
import '../theme/ui.dart';

/// Ingredient encyclopedia — full searchable list of the local additive
/// database (ground truth used by the on-device triage).
/// Opened from the "Learn more" footer on the home ingredient card.
class AdditiveLibraryScreen extends StatefulWidget {
  const AdditiveLibraryScreen({super.key});

  @override
  State<AdditiveLibraryScreen> createState() => _AdditiveLibraryScreenState();
}

class _AdditiveLibraryScreenState extends State<AdditiveLibraryScreen> {
  final _ctrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  List<Additive> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return kAdditives;
    return kAdditives.where((a) {
      return a.kode.toLowerCase().contains(q) ||
          a.namaEn.toLowerCase().contains(q) ||
          a.namaId.toLowerCase().contains(q) ||
          a.catatan.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    return Scaffold(
      backgroundColor: V2.page,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new,
                        size: 18, color: V2.ink),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Text(t('home.eduTitleScreen'),
                        style: tx(
                            size: 16, weight: FontWeight.w800, color: V2.ink)),
                  ),
                  Text('${kAdditives.length}',
                      style: tx(
                          size: 12.5,
                          weight: FontWeight.w700,
                          color: V2.inkFaint)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: V2.card,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: V2.line),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded,
                        size: 19, color: V2.inkFaint),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        onChanged: (v) => setState(() => _query = v),
                        style: tx(size: 13.5, color: V2.ink),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: t('home.eduSearch'),
                          hintStyle:
                              tx(size: 13, color: V2.inkFaint),
                        ),
                      ),
                    ),
                    if (_query.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _ctrl.clear();
                          setState(() => _query = '');
                        },
                        child: const Icon(Icons.close_rounded,
                            size: 18, color: V2.inkFaint),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Text(t('home.eduEmpty'),
                          style: tx(size: 13, color: V2.inkSoft)),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: list.length,
                      separatorBuilder: (ctx, idx) => const SizedBox(height: 8),
                      itemBuilder: (context, i) => _row(list[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(Additive a) {
    final (bg, fg, label) = switch (a.kategori) {
      'berisiko' => (const Color(0xFFFDE8E8), const Color(0xFFB91C1C), 'RISKY'),
      'syubhat' => (V2.amberChip, V2.amberInk, 'CHECK'),
      _ => (const Color(0xFFE3F6E9), const Color(0xFF0E7A4F), 'SAFE'),
    };
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: V2.card,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: V2.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 1),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(a.kode,
                style: tx(
                    size: 11.5,
                    weight: FontWeight.w800,
                    color: fg,
                    letterSpacing: 0.2)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.namaEn,
                    style: tx(
                        size: 14, weight: FontWeight.w700, color: V2.ink)),
                const SizedBox(height: 3),
                Text(a.catatan,
                    style: tx(size: 12, color: V2.inkSoft, height: 1.45)),
                const SizedBox(height: 6),
                Text(label,
                    style: tx(
                        size: 9.5,
                        weight: FontWeight.w800,
                        color: fg,
                        letterSpacing: 0.6)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
