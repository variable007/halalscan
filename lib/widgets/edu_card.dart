import 'package:flutter/material.dart';

import '../services/l10n.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';

/// Satu baris bahan yang perlu diwaspadai.
class _EduItem {
  const _EduItem(this.code, this.nameId, this.nameEn, this.noteId, this.noteEn);
  final String code;
  final String nameId;
  final String nameEn;
  final String noteId;
  final String noteEn;

  String name(bool en) => en ? nameEn : nameId;
  String note(bool en) => en ? noteEn : noteId;
}

const List<_EduItem> _eduItems = [
  _EduItem(
    'E471',
    'Mono/digliserida',
    'Mono- and diglycerides',
    'Pengemulsi; sumber lemak bisa nabati atau hewani.',
    'Emulsifier; the fat source can be plant or animal.',
  ),
  _EduItem(
    'E441',
    'Gelatin',
    'Gelatin',
    'Umumnya dari tulang atau kulit hewan.',
    'Usually made from animal bone or skin.',
  ),
  _EduItem(
    'E120',
    'Karmin (koksineal)',
    'Carmine (cochineal)',
    'Pewarna merah dari serangga.',
    'Red colourant derived from insects.',
  ),
  _EduItem(
    '-',
    'L-sistein',
    'L-cysteine',
    'Asam amino; bisa dari bulu hewan atau fermentasi.',
    'Amino acid; may come from animal feathers or fermentation.',
  ),
];

/// Kartu edukasi "Bahan yang perlu diwaspadai" — mengisi ruang kosong di
/// bawah riwayat dan menambah kedalaman materi saat demo.
class EduCard extends StatelessWidget {
  const EduCard({super.key});

  @override
  Widget build(BuildContext context) {
    final en = L10n.instance.isEn;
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
