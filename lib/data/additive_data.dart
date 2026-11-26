// Database aditif & bahan rawan lokal (FR-03).
// Sumber: referensi publik aditif halal (E-number umum + bahan rawan populer).
// Disusun manual; klaim ketepatan tidak dibuat di UI.

class Additive {
  final String kode;
  final String namaId;
  final String namaEn;
  final String kategori; // aman | syubhat | berisiko
  final String catatan;
  final String? catatanEn;

  const Additive(
    this.kode,
    this.namaId,
    this.namaEn,
    this.kategori,
    this.catatan, [
    this.catatanEn,
  ]);

  /// Alasan sesuai bahasa aktif. Falls back ke Bahasa Indonesia.
  String note(bool isEn) =>
      (isEn ? catatanEn : null) ?? catatan;
}

const List<Additive> kAdditives = [
  // ---------- AMAN ----------
  Additive('E100', 'Kurkumin', 'Curcumin', 'aman', 'Pigmen kunyit nabati.'),
  Additive('E101', 'Riboflavin', 'Riboflavin', 'aman', 'Vitamin B2; bisa dari fermentasi.'),
  Additive('E140', 'Klorofil', 'Chlorophyll', 'aman', 'Pigmen hijau nabati.'),
  Additive('E160a', 'Karoten', 'Carotene', 'aman', 'Pigmen oranye dari wortel.'),
  Additive('E160c', 'Ekstrak paprika', 'Paprika extract', 'aman', 'Pigmen nabati.'),
  Additive('E162', 'Merah bit', 'Beetroot red', 'aman', 'Pigmen dari bit.'),
  Additive('E163', 'Antosianin', 'Anthocyanins', 'aman', 'Pigmen buah nabati.'),
  Additive('E170', 'Kalsium karbonat', 'Calcium carbonate', 'aman', 'Mineral.'),
  Additive('E172', 'Oksida besi', 'Iron oxides', 'aman', 'Mineral pewarna.'),
  Additive('E200', 'Asam sorbat', 'Sorbic acid', 'aman', 'Pengawet umum.'),
  Additive('E202', 'Kalium sorbat', 'Potassium sorbate', 'aman', 'Pengawet umum.'),
  Additive('E210', 'Asam benzoat', 'Benzoic acid', 'aman', 'Pengawet umum.'),
  Additive('E211', 'Natrium benzoat', 'Sodium benzoate', 'aman', 'Pengawet umum.'),
  Additive('E212', 'Kalium benzoat', 'Potassium benzoate', 'aman', 'Pengawet umum.'),
  Additive('E220', 'Sulfur dioksida', 'Sulfur dioxide', 'aman', 'Pengawet; bisa memicu alergi asma.'),
  Additive('E223', 'Natrium metabisulfit', 'Sodium metabisulfite', 'aman', 'Pengawet antioksidan.'),
  Additive('E260', 'Asam asetat', 'Acetic acid', 'aman', 'Asam cuka.'),
  Additive('E270', 'Asam laktat', 'Lactic acid', 'aman', 'Asam organik hasil fermentasi.'),
  Additive('E280', 'Asam propionat', 'Propionic acid', 'aman', 'Pengawet roti.'),
  Additive('E300', 'Asam askorbat', 'Ascorbic acid', 'aman', 'Vitamin C; antioksidan.'),
  Additive('E301', 'Natrium askorbat', 'Sodium ascorbate', 'aman', 'Garam vitamin C.'),
  Additive('E306', 'Tokoferol', 'Tocopherol', 'aman', 'Vitamin E; antioksidan nabati.'),
  Additive('E307', 'Alfa-tokoferol', 'Alpha-tocopherol', 'aman', 'Vitamin E nabati.'),
  Additive('E322', 'Lesitin kedelai', 'Soy lecithin', 'aman', 'Pengemulsi nabati dari kedelai.'),
  Additive('E325', 'Natrium laktat', 'Sodium lactate', 'aman', 'Garam asam laktat.'),
  Additive('E330', 'Asam sitrat', 'Citric acid', 'aman', 'Asam buah umum.'),
  Additive('E331', 'Natrium sitrat', 'Sodium citrate', 'aman', 'Garam asam sitrat.'),
  Additive('E333', 'Kalsium sitrat', 'Calcium citrate', 'aman', 'Garam asam sitrat.'),
  Additive('E334', 'Asam tartarat', 'Tartaric acid', 'aman', 'Asam buah anggur.'),
  Additive('E338', 'Asam fosfat', 'Phosphoric acid', 'aman', 'Pengasam minuman.'),
  Additive('E339', 'Natrium fosfat', 'Sodium phosphates', 'aman', 'Pengatur keasaman.'),
  Additive('E340', 'Kalium fosfat', 'Potassium phosphates', 'aman', 'Pengatur keasaman.'),
  Additive('E341', 'Kalsium fosfat', 'Calcium phosphates', 'aman', 'Pengatur keasaman.'),
  Additive('E400', 'Asam alginat', 'Alginic acid', 'aman', 'Pengental rumput laut.'),
  Additive('E401', 'Natrium alginat', 'Sodium alginate', 'aman', 'Pengental rumput laut.'),
  Additive('E406', 'Agar', 'Agar', 'aman', 'Pengental rumput laut.'),
  Additive('E407', 'Karagenan', 'Carrageenan', 'aman', 'Pengental rumput laut.'),
  Additive('E410', 'Gum kacang lokus', 'Locust bean gum', 'aman', 'Pengental nabati.'),
  Additive('E412', 'Gum guar', 'Guar gum', 'aman', 'Pengental nabati.'),
  Additive('E414', 'Gum arab', 'Gum arabic', 'aman', 'Pengental nabati.'),
  Additive('E415', 'Xanthan gum', 'Xanthan gum', 'aman', 'Pengental hasil fermentasi.'),
  Additive('E418', 'Gum gellan', 'Gellan gum', 'aman', 'Pengental hasil fermentasi.'),
  Additive('E420', 'Sorbitol', 'Sorbitol', 'aman', 'Pemanis poliol.'),
  Additive('E421', 'Manitol', 'Mannitol', 'aman', 'Pemanis poliol.'),
  Additive('E440', 'Pektin', 'Pectin', 'aman', 'Pengental buah.'),
  Additive('E450', 'Natrium pirofosfat', 'Sodium pyrophosphate', 'aman', 'Pengembang adonan.'),
  Additive('E500', 'Natrium bikarbonat', 'Sodium bicarbonate', 'aman', 'Soda kue.'),
  Additive('E501', 'Kalium karbonat', 'Potassium carbonate', 'aman', 'Pengatur keasaman.'),
  Additive('E503', 'Amonium karbonat', 'Ammonium carbonate', 'aman', 'Pengembang adonan.'),
  Additive('E507', 'Asam klorida', 'Hydrochloric acid', 'aman', 'Pengatur keasaman.'),
  Additive('E508', 'Kalium klorida', 'Potassium chloride', 'aman', 'Garam pengganti.'),
  Additive('E509', 'Kalsium klorida', 'Calcium chloride', 'aman', 'Pengatur keasaman.'),
  Additive('E511', 'Magnesium klorida', 'Magnesium chloride', 'aman', 'Pengatur keasaman.'),
  Additive('E524', 'Natrium hidroksida', 'Sodium hydroxide', 'aman', 'Pengatur keasaman.'),
  Additive('E526', 'Kalsium hidroksida', 'Calcium hydroxide', 'aman', 'Pengatur keasaman.'),
  Additive('E551', 'Silikon dioksida', 'Silicon dioxide', 'aman', 'Anti-caking mineral.'),
  Additive('E553b', 'Talk', 'Talc', 'aman', 'Anti-caking mineral.'),
  Additive('E575', 'Glukono delta lakton', 'Glucono delta-lactone', 'aman', 'Pengasam fermentasi.'),

  // ---------- SYUBHAT ----------
  Additive('E422', 'Gliserol', 'Glycerol', 'syubhat', 'Humektan; sumber bisa nabati atau hewani — cek label.'),
  Additive('E431', 'Polietilen glikol stearat', 'Polyoxyethylene stearate', 'syubhat', 'Asam lemak bisa hewani.'),
  Additive('E432', 'Polisorbat 20', 'Polysorbate 20', 'syubhat', 'Emulsifier; asam lemak bisa hewani.'),
  Additive('E433', 'Polisorbat 80', 'Polysorbate 80', 'syubhat', 'Emulsifier; asam lemak bisa hewani.'),
  Additive('E435', 'Polisorbat 60', 'Polysorbate 60', 'syubhat', 'Emulsifier; sumber bisa hewani.'),
  Additive('E436', 'Polisorbat 65', 'Polysorbate 65', 'syubhat', 'Emulsifier; sumber bisa hewani.'),
  Additive('E441', 'Gelatin', 'Gelatin', 'syubhat', 'Umumnya dari tulang/kulit hewan; cek sumber.'),
  Additive('E442', 'Amonium fosfatida', 'Ammonium phosphatides', 'syubhat', 'Emulsifier; sumber lemak bisa hewani.'),
  Additive('E470a', 'Garam asam lemak', 'Fatty acid salts', 'syubhat', 'Sumber lemak bisa nabati atau hewani.'),
  Additive('E470b', 'Magnesium stearat', 'Magnesium stearate', 'syubhat', 'Asam stearat bisa hewani.'),
  Additive('E471', 'Mono/digliserida', 'Mono- and diglycerides', 'syubhat', 'Sumber bisa nabati atau hewani; label wajib sebut sumber.'),
  Additive('E472a', 'Asetat mono/digliserida', 'Acetic acid esters of mono/diglycerides', 'syubhat', 'Turunan lemak; sumber bisa hewani.'),
  Additive('E472b', 'Laktat mono/digliserida', 'Lactic acid esters of mono/diglycerides', 'syubhat', 'Turunan lemak; sumber bisa hewani.'),
  Additive('E472c', 'Sitrat mono/digliserida', 'Citric acid esters of mono/diglycerides', 'syubhat', 'Turunan lemak; sumber bisa hewani.'),
  Additive('E472e', 'DATEM', 'Diacetyl tartaric esters', 'syubhat', 'Emulsifier roti; sumber lemak bisa hewani.'),
  Additive('E473', 'Sukrosa ester', 'Sucrose esters of fatty acids', 'syubhat', 'Asam lemak bisa hewani.'),
  Additive('E474', 'Sukrogliserida', 'Sucroglycerides', 'syubhat', 'Sumber lemak bisa hewani.'),
  Additive('E475', 'Poligliserol ester', 'Polyglycerol esters of fatty acids', 'syubhat', 'Asam lemak bisa hewani.'),
  Additive('E476', 'Poligliserol polirisinoleat', 'Polyglycerol polyricinoleate', 'syubhat', 'Emulsifier cokelat; sumber bisa hewani.'),
  Additive('E477', 'Propilen glikol ester', 'Propylene glycol esters', 'syubhat', 'Asam lemak bisa hewani.'),
  Additive('E481', 'Natrium stearoil laktilat', 'Sodium stearoyl lactylate', 'syubhat', 'Asam lemak bisa hewani.'),
  Additive('E482', 'Kalsium stearoil laktilat', 'Calcium stearoyl lactylate', 'syubhat', 'Asam lemak bisa hewani.'),
  Additive('E483', 'Stearil tartrat', 'Stearyl tartrate', 'syubhat', 'Asam lemak bisa hewani.'),
  Additive('E491', 'Sorbitan monostearat', 'Sorbitan monostearate', 'syubhat', 'Emulsifier; asam lemak bisa hewani.'),
  Additive('E492', 'Sorbitan tristearat', 'Sorbitan tristearate', 'syubhat', 'Emulsifier; asam lemak bisa hewani.'),
  Additive('E493', 'Sorbitan monolaurat', 'Sorbitan monolaurate', 'syubhat', 'Emulsifier; asam lemak bisa hewani.'),
  Additive('E494', 'Sorbitan monooleat', 'Sorbitan monooleate', 'syubhat', 'Emulsifier; asam lemak bisa hewani.'),
  Additive('E495', 'Sorbitan monopalmitat', 'Sorbitan monopalmitate', 'syubhat', 'Emulsifier; asam lemak bisa hewani.'),
  Additive('E542', 'Tulang fosfat', 'Bone phosphate', 'syubhat', 'Berbasis tulang hewan.'),
  Additive('E901', 'Lilin lebah', 'Beeswax', 'syubhat', 'Sekresi lebah madu.'),
  Additive('E904', 'Shellac', 'Shellac', 'syubhat', 'Resin sekresi serangga lak.'),
  Additive('E913', 'Lanolin', 'Lanolin', 'syubhat', 'Lilin dari wol domba.'),
  Additive('E920', 'L-sistein', 'L-cysteine', 'syubhat', 'Asam amino; bisa dari bulu hewan atau fermentasi.'),
  Additive('E921', 'L-sistein HCl', 'L-cysteine hydrochloride', 'syubhat', 'Sumber bisa hewani atau sintetis.'),
  Additive('E1105', 'Lisozim', 'Lysozyme', 'syubhat', 'Enzim dari putih telur.'),

  // ---------- BERISIKO ----------
  Additive('-', 'Babi', 'Pork', 'berisiko', 'Daging babi dan turunannya tidak halal.'),
  Additive('-', 'Lard', 'Lard', 'berisiko', 'Lemak babi.'),
  Additive('-', 'Bacon', 'Bacon', 'berisiko', 'Daging babi olahan.'),
  Additive('-', 'Ham', 'Ham', 'berisiko', 'Daging babi olahan.'),
  Additive('-', 'Pork', 'Pork', 'berisiko', 'Daging babi.'),
  Additive('-', 'Alkohol', 'Alcohol', 'berisiko', 'Khamr; tidak untuk dikonsumsi.'),
  Additive('-', 'Ethanol', 'Ethanol', 'berisiko', 'Alkohol.'),
  Additive('-', 'Wine', 'Wine', 'berisiko', 'Minuman beralkohol.'),
  Additive('-', 'Beer', 'Beer', 'berisiko', 'Minuman beralkohol.'),
  Additive('-', 'Rum', 'Rum', 'berisiko', 'Minuman beralkohol.'),
  Additive('-', 'Karmin', 'Carmine', 'syubhat', 'Pewarna dari serangga koksineal; sebagian pemuka menolak.'),
  Additive('-', 'Koksineal', 'Cochineal', 'syubhat', 'Serangga pewarna merah.'),
  Additive('-', 'Rennet', 'Rennet', 'syubhat', 'Enzim penggumpal susu; sumber bisa hewan.'),
  Additive('-', 'Pepsin', 'Pepsin', 'syubhat', 'Enzim dari lambung hewan.'),
  Additive('-', 'Shortening', 'Shortening', 'syubhat', 'Lemak; cek sumber nabati/hewani.'),
  Additive('-', 'Margarin', 'Margarine', 'syubhat', 'Mengandung emulsifier; cek sumber & sertifikasi.'),
  Additive('-', 'Lemak hewani', 'Animal fat', 'syubhat', 'Lemak hewan tanpa keterangan jenis.'),
  Additive('-', 'Tallow', 'Tallow', 'syubhat', 'Lemak sapi/domba.'),
  Additive('-', 'Perisa', 'Flavor', 'syubhat', 'Perisa; sebagian berbasis alkohol atau hewani.'),
  Additive('-', 'Emulsifier', 'Emulsifier', 'syubhat', 'Cek sumber asam lemak.'),
  Additive('-', 'Pengemulsi', 'Emulsifier', 'syubhat', 'Cek sumber asam lemak.'),
  Additive('-', 'Enzim', 'Enzyme', 'syubhat', 'Enzim bisa mikroba atau hewani.'),
  Additive('-', 'Vanilla extract', 'Vanilla extract', 'syubhat', 'Ekstrak vanila biasanya beralkohol.'),
];

/// Cari entri berdasarkan kode E-number.
Additive? additiveByCode(String code) {
  final c = code.trim().toLowerCase();
  for (final a in kAdditives) {
    if (a.kode != '-' && a.kode.toLowerCase() == c) return a;
  }
  return null;
}