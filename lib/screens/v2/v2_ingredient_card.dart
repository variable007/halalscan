import 'package:flutter/material.dart';

import '../../services/l10n.dart';
import '../../theme/ui.dart';
import '../additive_library_screen.dart';
import 'v2_tokens.dart';

/// "Ingredients to watch out for" card — Home v2 mockup (ing-card).
/// Amber badge, E-code chips, rows with chevrons, See-all footer.
class V2IngredientCard extends StatelessWidget {
  const V2IngredientCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      decoration: BoxDecoration(
        color: V2.card,
        borderRadius: BorderRadius.circular(V2.radius),
        border: Border.all(color: V2.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0B103C26),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: V2.amberBg,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.science_outlined,
                    size: 23, color: Color(0xFFC07F16)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('home.eduTitle'),
                        style: tx(size: 16, weight: FontWeight.w800,
                            color: V2.ink, height: 1.2)),
                    const SizedBox(height: 2),
                    Text(t('home.eduSub'),
                        style: tx(size: 12.5, weight: FontWeight.w500,
                            color: V2.inkSoft)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final row in _rows) _IngRow(code: row.code, name: row.name, desc: row.desc),
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => const AdditiveLibraryScreen()),
            ),
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 44,
              margin: const EdgeInsets.only(top: 2),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: V2.line)),
              ),
              alignment: Alignment.center,
              child: Text(t('home.eduSeeAll'),
                  style: tx(size: 14, weight: FontWeight.w800,
                      color: V2.greenSolid)),
            ),
          ),
        ],
      ),
    );
  }

  static const List<({String code, String desc, String name})> _rows = [
    (
      code: 'E471',
      name: 'Mono- and diglycerides',
      desc: 'Emulsifier; the fat source can be plant or animal.',
    ),
    (
      code: 'E441',
      name: 'Gelatin',
      desc: 'Usually made from animal bone or skin.',
    ),
    (
      code: 'E120',
      name: 'Carmine',
      desc: 'Red colouring derived from cochineal insects.',
    ),
  ];
}

class _IngRow extends StatelessWidget {
  const _IngRow({required this.code, required this.name, required this.desc});

  final String code;
  final String name;
  final String desc;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 1),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: V2.amberChip,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(code,
                style: tx(size: 12, weight: FontWeight.w800,
                    color: V2.amberInk, letterSpacing: 0.24)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: tx(size: 14.5, weight: FontWeight.w700,
                    color: V2.ink, height: 1.3)),
                const SizedBox(height: 2),
                Text(desc,
                    style: tx(size: 12.5, color: V2.inkSoft, height: 1.45)),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Icon(Icons.chevron_right, size: 19, color: V2.chevSoft),
          ),
        ],
      ),
    );
  }
}
