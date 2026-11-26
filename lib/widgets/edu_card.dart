import 'package:flutter/material.dart';

import '../services/l10n.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';

/// One row of ingredients worth knowing about.
class _EduItem {
  const _EduItem(this.code, this.nameEn, this.noteEn);
  final String code;
  final String nameEn;
  final String noteEn;

  String name(bool en) => nameEn;
  String note(bool en) => noteEn;
}

const List<_EduItem> _eduItems = [
  _EduItem(
    'E471',
    'Mono- and diglycerides',
    'Emulsifier; the fat source can be plant or animal.',
  ),
  _EduItem(
    'E441',
    'Gelatin',
    'Usually made from animal bone or skin.',
  ),
  _EduItem(
    'E120',
    'Carmine (cochineal)',
    'Red colourant derived from insects.',
  ),
  _EduItem(
    '-',
    'L-cysteine',
    'Amino acid; may come from animal feathers or fermentation.',
  ),
];

/// Kartu edukasi "Bahan yang perlu diwaspadai" — mengisi ruang kosong di
/// bawah riwayat dan menambah kedalaman materi saat demo.
class EduCard extends StatelessWidget {
  const EduCard({super.key});

  @override
  Widget build(BuildContext context) {
    final en = true;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Tok.card,
        borderRadius: BorderRadius.circular(Tok.radiusSm),
        border: Border.all(color: Tok.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: Tok.warnSoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.school_outlined,
                    size: 17, color: Tok.warnInk),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('home.eduTitle'),
                      style: tx(
                          size: 12.5,
                          weight: FontWeight.w800,
                          color: Tok.ink),
                    ),
                    Text(
                      t('home.eduSub'),
                      style: tx(size: 10.5, color: Tok.inkMute),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          ..._eduItems.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _EduRow(item: e, en: en),
              )),
        ],
      ),
    );
  }
}

class _EduRow extends StatelessWidget {
  const _EduRow({required this.item, required this.en});

  final _EduItem item;
  final bool en;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 2),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Tok.warnSoft,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            item.code,
            style: tx(
                size: 9,
                weight: FontWeight.w800,
                color: Tok.warnInk,
                letterSpacing: 0.2),
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name(en),
                style: tx(
                    size: 11.5, weight: FontWeight.w700, color: Tok.ink),
              ),
              Text(
                item.note(en),
                style: tx(size: 10.5, color: Tok.inkMute, height: 1.35),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
