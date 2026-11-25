
class AdditiveDb {
  static List<Map<String, dynamic>> additives = _loadData();

  static List<Map<String, dynamic>> _loadData() {
    final raw = [
      {"kode":"E100","nama_id":"Kurkumin","nama_en":"Curcumin","kategori":"aman","catatan":"Pigmen nabati biasa.", "sumber":"Referensi umum aditif"},
      {"kode":"E200","nama_id":"Asam sorbat","nama_en":"Sorbic acid","kategori":"aman","catatan":"Pengawet umum}", "sumber":"Referensi umum aditif"},
      {"kode":"E210","nama_id":"Asam benzoat","nama_en":"Benzoic acid","kategori":"aman","catatan":"Pengawet umum}", "sumber":"Referensi umum aditif"},
      {"kode":"E322","nama_id":"Lesitin kedelai","nama_en":"Lecithin (soy)","kategori":"aman","catatan":"Pengemulsi nabati, sumber kedelai.", "sumber":"Referensi umum aditif"},
      {"kode":"E471","nama_id":"Mono/digliserida","nama_en":"Mono- and diglycerides","kategori":"syubhat","catatan":"Sumber bisa nabati atau hewani; label wajib nyebut sumber.", "sumber":"Referensi umum aditif"},
      {"kode":"E441","nama_id":"Gelatin","nama_en":"Gelatin","kategori":"syubhat","catatan":"Biasanya dari tulang/ kulit hewan; perlu cek sumber.", "sumber":"Referensi umum aditif"},
      {"kode":"E120","nama_id":"Koksineal (karmesin)","nama_en":"Carmine/cochineal","kategori":"syubhat","catatan":"Pigmen dari serangga; bagi sebagian pemuka Islam perlu pengecekan.", "sumber":"Referensi umum aditif"},
      {"kode":"E270","nama_id":"Asam laktat","nama_en":"Lactic acid","kategori":"aman","catatan":"Asam organik umum; sumber bisa fermentasi bakteri.", "sumber":"Referensi umum aditif"},
      {"kode":"E300","nama_id":"Asam askorbat","nama_en":"Ascorbic acid","kategori":"aman","catatan":"Vitamin C; antioksidan umum.", "sumber":"Referensi umum aditif"},
      {"kode":"E330","nama_id":"Asam sitrat","nama_en":"Citric acid","kategori":"aman","catatan":"Asam buah umum.", "sumber":"Referensi umum aditif"},
    ];

    return raw.map((e) => {
      "kode": e["kode"],
      "nama_id": e["nama_id"],
      "nama_en": e["nama_en"],
      "kategori": e["kategori"],
      "catatan": e["catatan"],
      "sumber": e["sumber"],
    }).toList();
  }

  static List<String> findMatch(String ingredientText) {
    final lower = ingredientText.toLowerCase();
    final matched = <String>[];
    for (final r in additives) {
      final kode = (r["kode"] ?? "").toLowerCase();
      final namaId = (r["nama_id"] ?? "").toLowerCase();
      final namaEn = (r["nama_en"] ?? "").toLowerCase();
      if (lower.contains(kode) || lower.contains(namaId) || lower.contains(namaEn)) {
        matched.add(r["kode"] ?? r["nama_id"]);
      }
    }
    return matched;
  }

  static Map<String, dynamic>? lookupByCode(String code) {
    for (final r in additives) {
      if ((r["kode"] ?? "").toLowerCase() == code.toLowerCase()) {
        return r;
      }
    }
    return null;
  }

  static List<Map<String, dynamic>> all() => additives;
}
