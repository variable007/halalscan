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
  Additive('E100', 'Kurkumin', 'Curcumin', 'aman', 'Turmeric plant pigment.'),
  Additive('E101', 'Riboflavin', 'Riboflavin', 'aman', 'Vitamin B2; can come from fermentation.'),
  Additive('E140', 'Klorofil', 'Chlorophyll', 'aman', 'Green plant pigment.'),
  Additive('E160a', 'Karoten', 'Carotene', 'aman', 'Orange pigment from carrots.'),
  Additive('E160c', 'Ekstrak paprika', 'Paprika extract', 'aman', 'Plant pigment.'),
  Additive('E162', 'Merah bit', 'Beetroot red', 'aman', 'Beetroot pigment.'),
  Additive('E163', 'Antosianin', 'Anthocyanins', 'aman', 'Fruit/ plant pigment.'),
  Additive('E170', 'Kalsium karbonat', 'Calcium carbonate', 'aman', 'Mineral.'),
  Additive('E172', 'Oksida besi', 'Iron oxides', 'aman', 'Colouring mineral.'),
  Additive('E200', 'Asam sorbat', 'Sorbic acid', 'aman', 'Common preservative.'),
  Additive('E202', 'Kalium sorbat', 'Potassium sorbate', 'aman', 'Common preservative.'),
  Additive('E210', 'Asam benzoat', 'Benzoic acid', 'aman', 'Common preservative.'),
  Additive('E211', 'Natrium benzoat', 'Sodium benzoate', 'aman', 'Common preservative.'),
  Additive('E212', 'Kalium benzoat', 'Potassium benzoate', 'aman', 'Common preservative.'),
  Additive('E220', 'Sulfur dioksida', 'Sulfur dioxide', 'aman', 'Preservative; can trigger asthma allergies.'),
  Additive('E223', 'Natrium metabisulfit', 'Sodium metabisulfite', 'aman', 'Antioxidant preservative.'),
  Additive('E260', 'Asam asetat', 'Acetic acid', 'aman', 'Vinegar acid.'),
  Additive('E270', 'Asam laktat', 'Lactic acid', 'aman', 'Organic acid from fermentation.'),
  Additive('E280', 'Asam propionat', 'Propionic acid', 'aman', 'Bread preservative.'),
  Additive('E300', 'Asam askorbat', 'Ascorbic acid', 'aman', 'Vitamin C; antioxidant.'),
  Additive('E301', 'Natrium askorbat', 'Sodium ascorbate', 'aman', 'Vitamin C salt.'),
  Additive('E306', 'Tokoferol', 'Tocopherol', 'aman', 'Vitamin E; plant-based antioxidant.'),
  Additive('E307', 'Alfa-tokoferol', 'Alpha-tocopherol', 'aman', 'Plant-based vitamin E.'),
  Additive('E322', 'Lesitin kedelai', 'Soy lecithin', 'aman', 'Plant-based emulsifier from soy.'),
  Additive('E325', 'Natrium laktat', 'Sodium lactate', 'aman', 'Salt of lactic acid.'),
  Additive('E330', 'Asam sitrat', 'Citric acid', 'aman', 'Common fruit acid.'),
  Additive('E331', 'Natrium sitrat', 'Sodium citrate', 'aman', 'Salt of citric acid.'),
  Additive('E333', 'Kalsium sitrat', 'Calcium citrate', 'aman', 'Salt of citric acid.'),
  Additive('E334', 'Asam tartarat', 'Tartaric acid', 'aman', 'Grape-derived fruit acid.'),
  Additive('E338', 'Asam fosfat', 'Phosphoric acid', 'aman', 'Beverage acidulant.'),
  Additive('E339', 'Natrium fosfat', 'Sodium phosphates', 'aman', 'Acidity regulator.'),
  Additive('E340', 'Kalium fosfat', 'Potassium phosphates', 'aman', 'Acidity regulator.'),
  Additive('E341', 'Kalsium fosfat', 'Calcium phosphates', 'aman', 'Acidity regulator.'),
  Additive('E400', 'Asam alginat', 'Alginic acid', 'aman', 'Seaweed thickener.'),
  Additive('E401', 'Natrium alginat', 'Sodium alginate', 'aman', 'Seaweed thickener.'),
  Additive('E406', 'Agar', 'Agar', 'aman', 'Seaweed thickener.'),
  Additive('E407', 'Karagenan', 'Carrageenan', 'aman', 'Seaweed thickener.'),
  Additive('E410', 'Gum kacang lokus', 'Locust bean gum', 'aman', 'Plant-based thickener.'),
  Additive('E412', 'Gum guar', 'Guar gum', 'aman', 'Plant-based thickener.'),
  Additive('E414', 'Gum arab', 'Gum arabic', 'aman', 'Plant-based thickener.'),
  Additive('E415', 'Xanthan gum', 'Xanthan gum', 'aman', 'Thickener from fermentation.'),
  Additive('E418', 'Gum gellan', 'Gellan gum', 'aman', 'Thickener from fermentation.'),
  Additive('E420', 'Sorbitol', 'Sorbitol', 'aman', 'Sugar alcohol sweetener.'),
  Additive('E421', 'Manitol', 'Mannitol', 'aman', 'Sugar alcohol sweetener.'),
  Additive('E440', 'Pektin', 'Pectin', 'aman', 'Fruit thickener.'),
  Additive('E450', 'Natrium pirofosfat', 'Sodium pyrophosphate', 'aman', 'Dough raiser.'),
  Additive('E500', 'Natrium bikarbonat', 'Sodium bicarbonate', 'aman', 'Baking soda.'),
  Additive('E501', 'Kalium karbonat', 'Potassium carbonate', 'aman', 'Acidity regulator.'),
  Additive('E503', 'Amonium karbonat', 'Ammonium carbonate', 'aman', 'Dough raiser.'),
  Additive('E507', 'Asam klorida', 'Hydrochloric acid', 'aman', 'Acidity regulator.'),
  Additive('E508', 'Kalium klorida', 'Potassium chloride', 'aman', 'Salt substitute.'),
  Additive('E509', 'Kalsium klorida', 'Calcium chloride', 'aman', 'Acidity regulator.'),
  Additive('E511', 'Magnesium klorida', 'Magnesium chloride', 'aman', 'Acidity regulator.'),
  Additive('E524', 'Natrium hidroksida', 'Sodium hydroxide', 'aman', 'Acidity regulator.'),
  Additive('E526', 'Kalsium hidroksida', 'Calcium hydroxide', 'aman', 'Acidity regulator.'),
  Additive('E551', 'Silikon dioksida', 'Silicon dioxide', 'aman', 'Anti-caking mineral.'),
  Additive('E417', 'Gum tara', 'Tara gum', 'aman', 'Plant-derived thickener.'),
  Additive('E425', 'Konjak glukomanan', 'Konjac gum', 'aman', 'Plant-derived thickener from konjac root.'),
  Additive('E466', 'Natrium karboksimetil selulosa', 'Sodium carboxymethyl cellulose (CMC)', 'aman',
      'Cellulose-based thickener; plant origin, no animal input.'),
  Additive('E621', 'Mononatrium glutamat', 'Monosodium glutamate (MSG)', 'aman',
      'Umami flavour enhancer; made by fermentation, no animal derivatives.'),
  Additive('E627', 'Dinatrium guanilat', 'Disodium guanylate', 'aman',
      'Umami flavour enhancer, usually from yeast or fish; generally accepted.'),
  Additive('E631', 'Dinatrium inosinat', 'Disodium inosinate', 'aman',
      'Umami flavour enhancer, typically fermentation-derived.'),
  Additive('E635', 'Ribonukleotida dinatrium', 'Disodium ribonucleotides', 'aman',
      'Umami blend of E627/E631; no animal input in typical production.'),
  Additive('E636', 'Maltol', 'Maltol', 'aman', 'Synthetic flavour compound.'),
  Additive('E637', 'Etil maltol', 'Ethyl maltol', 'aman', 'Synthetic flavour compound.'),
  Additive('E966', 'Laktitol', 'Lactitol', 'aman',
      'Sugar alcohol from lactose; no animal processing.'),
  Additive('E967', 'Xilitol', 'Xylitol', 'aman', 'Sugar alcohol, plant-derived.'),
  Additive('E968', 'Eritritol', 'Erythritol', 'aman', 'Sugar alcohol from fermentation.'),
  Additive('E553b', 'Talk', 'Talc', 'aman', 'Anti-caking mineral.'),
  Additive('E960', 'Glikosida steviol', 'Steviol glycosides', 'aman',
      'Plant-derived intense sweetener from stevia leaf.'),
  Additive('E575', 'Glukono delta lakton', 'Glucono delta-lactone', 'aman', 'Fermentation acidulant.'),

  // ---------- SYUBHAT ----------
  Additive('E422', 'Gliserol', 'Glycerol', 'syubhat', 'Humectant; source can be plant or animal — check the label.'),
  Additive('E431', 'Polietilen glikol stearat', 'Polyoxyethylene stearate', 'syubhat', 'Fatty acids can be animal-derived.'),
  Additive('E432', 'Polisorbat 20', 'Polysorbate 20', 'syubhat', 'Emulsifier; fatty acids can be animal-derived.'),
  Additive('E433', 'Polisorbat 80', 'Polysorbate 80', 'syubhat', 'Emulsifier; fatty acids can be animal-derived.'),
  Additive('E435', 'Polisorbat 60', 'Polysorbate 60', 'syubhat', 'Emulsifier; source can be animal-derived.'),
  Additive('E436', 'Polisorbat 65', 'Polysorbate 65', 'syubhat', 'Emulsifier; source can be animal-derived.'),
  Additive('E441', 'Gelatin', 'Gelatin', 'syubhat', 'Usually from animal bones/skin; check the source.'),
  Additive('E442', 'Amonium fosfatida', 'Ammonium phosphatides', 'syubhat', 'Emulsifier; fatty acid source can be animal-derived.'),
  Additive('E470a', 'Garam asam lemak', 'Fatty acid salts', 'syubhat', 'Fat source can be plant or animal.'),
  Additive('E470b', 'Magnesium stearat', 'Magnesium stearate', 'syubhat', 'Stearic acid can be animal-derived.'),
  Additive('E471', 'Mono/digliserida', 'Mono- and diglycerides', 'syubhat', 'Source can be plant or animal; the label must state which.'),
  Additive('E472a', 'Asetat mono/digliserida', 'Acetic acid esters of mono/diglycerides', 'syubhat', 'Fat derivative; source can be animal-derived.'),
  Additive('E472b', 'Laktat mono/digliserida', 'Lactic acid esters of mono/diglycerides', 'syubhat', 'Fat derivative; source can be animal-derived.'),
  Additive('E472c', 'Sitrat mono/digliserida', 'Citric acid esters of mono/diglycerides', 'syubhat', 'Fat derivative; source can be animal-derived.'),
  Additive('E472e', 'DATEM', 'Diacetyl tartaric esters', 'syubhat', 'Bread emulsifier; fatty acids can be animal-derived.'),
  Additive('E473', 'Sukrosa ester', 'Sucrose esters of fatty acids', 'syubhat', 'Fatty acids can be animal-derived.'),
  Additive('E474', 'Sukrogliserida', 'Sucroglycerides', 'syubhat', 'Fat source can be animal-derived.'),
  Additive('E475', 'Poligliserol ester', 'Polyglycerol esters of fatty acids', 'syubhat', 'Fatty acids can be animal-derived.'),
  Additive('E476', 'Poligliserol polirisinoleat', 'Polyglycerol polyricinoleate', 'syubhat', 'Chocolate emulsifier; source can be animal-derived.'),
  Additive('E477', 'Propilen glikol ester', 'Propylene glycol esters', 'syubhat', 'Fatty acids can be animal-derived.'),
  Additive('E481', 'Natrium stearoil laktilat', 'Sodium stearoyl lactylate', 'syubhat', 'Fatty acids can be animal-derived.'),
  Additive('E482', 'Kalsium stearoil laktilat', 'Calcium stearoyl lactylate', 'syubhat', 'Fatty acids can be animal-derived.'),
  Additive('E483', 'Stearil tartrat', 'Stearyl tartrate', 'syubhat', 'Fatty acids can be animal-derived.'),
  Additive('E491', 'Sorbitan monostearat', 'Sorbitan monostearate', 'syubhat', 'Emulsifier; fatty acids can be animal-derived.'),
  Additive('E492', 'Sorbitan tristearat', 'Sorbitan tristearate', 'syubhat', 'Emulsifier; fatty acids can be animal-derived.'),
  Additive('E493', 'Sorbitan monolaurat', 'Sorbitan monolaurate', 'syubhat', 'Emulsifier; fatty acids can be animal-derived.'),
  Additive('E494', 'Sorbitan monooleat', 'Sorbitan monooleate', 'syubhat', 'Emulsifier; fatty acids can be animal-derived.'),
  Additive('E495', 'Sorbitan monopalmitat', 'Sorbitan monopalmitate', 'syubhat', 'Emulsifier; fatty acids can be animal-derived.'),
  Additive('E542', 'Tulang fosfat', 'Bone phosphate', 'syubhat', 'Animal bone-based.'),
  Additive('E901', 'Lilin lebah', 'Beeswax', 'syubhat', 'Honeybee secretion.'),
  Additive('E904', 'Shellac', 'Shellac', 'syubhat', 'Resin from lac insects.'),
  Additive('E913', 'Lanolin', 'Lanolin', 'syubhat', 'Wax from sheep wool.'),
  Additive('E920', 'L-sistein', 'L-cysteine', 'syubhat', 'Amino acid; can come from animal hair or fermentation.'),
  Additive('E921', 'L-sistein HCl', 'L-cysteine hydrochloride', 'syubhat', 'Source can be animal-derived or synthetic.'),
  Additive('E1105', 'Lisozim', 'Lysozyme', 'syubhat', 'Enzyme from egg whites.'),
  Additive('E120', 'Karmin (kochinil)', 'Carmine (cochineal)', 'syubhat',
      'Red colour from crushed cochineal insects. Ruled haram by most scholars.'),
  Additive('E1100', 'Amilase', 'Amylase', 'syubhat',
      'Enzyme; the source can be microbial or animal-derived.'),

  // ---------- BERISIKO ----------
  Additive('-', 'Babi', 'Pork', 'berisiko', 'Pork and its derivatives are not halal.'),
  Additive('-', 'Lard', 'Lard', 'berisiko', 'Pork fat.'),
  Additive('-', 'Bacon', 'Bacon', 'berisiko', 'Processed pork product.'),
  Additive('-', 'Ham', 'Ham', 'berisiko', 'Processed pork product.'),
  Additive('-', 'Pork', 'Pork', 'berisiko', 'Pork.'),
  Additive('-', 'Alkohol', 'Alcohol', 'berisiko', 'Intoxicant; not permissible to consume.'),
  Additive('-', 'Ethanol', 'Ethanol', 'berisiko', 'Alcohol.'),
  Additive('-', 'Wine', 'Wine', 'berisiko', 'Alcoholic beverage.'),
  Additive('-', 'Beer', 'Beer', 'berisiko', 'Alcoholic beverage.'),
  Additive('-', 'Rum', 'Rum', 'berisiko', 'Alcoholic beverage.'),
  Additive('-', 'Karmin', 'Carmine', 'syubhat', 'Colour from cochineal insects; some scholars reject it.'),
  Additive('-', 'Koksineal', 'Cochineal', 'syubhat', 'Red colouring insect.'),
  Additive('-', 'Rennet', 'Rennet', 'syubhat', 'Milk-clotting enzyme; source can be animal.'),
  Additive('-', 'Pepsin', 'Pepsin', 'syubhat', 'Enzyme from animal stomachs.'),
  Additive('-', 'Shortening', 'Shortening', 'syubhat', 'Fat; check plant/animal source.'),
  Additive('-', 'Margarin', 'Margarine', 'syubhat', 'Contains emulsifiers; check source and certification.'),
  Additive('-', 'Lemak hewani', 'Animal fat', 'syubhat', 'Animal fat without a specified type.'),
  Additive('-', 'Tallow', 'Tallow', 'syubhat', 'Beef/mutton fat.'),
  Additive('-', 'Perisa', 'Flavor', 'syubhat', 'Flavouring; some are alcohol- or animal-based.'),
  Additive('-', 'Emulsifier', 'Emulsifier', 'syubhat', 'Check the fatty acid source.'),
  Additive('-', 'Pengemulsi', 'Emulsifier', 'syubhat', 'Check the fatty acid source.'),
  Additive('-', 'Enzim', 'Enzyme', 'syubhat', 'Enzyme can be microbial or animal-derived.'),
  Additive('-', 'Vanilla extract', 'Vanilla extract', 'syubhat', 'Vanilla extract usually contains alcohol.'),
];

/// Cari entri berdasarkan kode E-number.
Additive? additiveByCode(String code) {
  final c = code.trim().toLowerCase();
  for (final a in kAdditives) {
    if (a.kode != '-' && a.kode.toLowerCase() == c) return a;
  }
  return null;
}