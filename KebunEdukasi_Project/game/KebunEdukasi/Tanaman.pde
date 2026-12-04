// Tanaman.pde (v1.0.0)
class Tanaman {
  int id;
  String nama;
  String tipeBenih;
  int hargaJual;
  float lajuTumbuhPerTick;
  color warnaUtama;
  String manfaatGizi;
  String kegunaanSehariHari;
  String tipsPerawatan;
  String ringkasanManfaatKegunaanCache;
  String pemberitahuanSingkatCache;

  Tanaman(
    int id,
    String nama,
    String tipeBenih,
    int hargaJual,
    float lajuTumbuhPerTick,
    color warnaUtama,
    String manfaatGizi,
    String kegunaanSehariHari,
    String tipsPerawatan
  ) {
    this.id = id;
    this.nama = nama != null ? nama : "Tanaman";
    this.tipeBenih = tipeBenih != null ? tipeBenih : "Umum";
    this.hargaJual = max(0, hargaJual);
    this.lajuTumbuhPerTick = max(0.1, lajuTumbuhPerTick);
    this.warnaUtama = warnaUtama;
    this.manfaatGizi = manfaatGizi != null ? manfaatGizi : "";
    this.kegunaanSehariHari = kegunaanSehariHari != null ? kegunaanSehariHari : "";
    this.tipsPerawatan = tipsPerawatan != null ? tipsPerawatan : "";
    this.ringkasanManfaatKegunaanCache =
      "Manfaat Gizi: " + this.manfaatGizi + "\n" +
      "Kegunaan: " + this.kegunaanSehariHari + "\n" +
      "Tips Perawatan: " + this.tipsPerawatan;
    this.pemberitahuanSingkatCache =
      this.manfaatGizi + " | Kegunaan: " + this.kegunaanSehariHari;
  }

  String getRingkasanManfaatKegunaan() {
    return ringkasanManfaatKegunaanCache;
  }

  String getPemberitahuanSingkat() {
    return pemberitahuanSingkatCache;
  }
}
