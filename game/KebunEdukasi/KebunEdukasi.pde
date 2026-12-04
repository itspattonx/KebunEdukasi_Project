// KebunEdukasi.pde (v1.0.0)
final String VERSI_GAME = "v1.0.0";

final float BASE_W = 1280.0;
final float BASE_H = 720.0;
float skalaLayar = 1.0;
float offsetLayarX = 0.0;
float offsetLayarY = 0.0;
int lastScreenW = -1;
int lastScreenH = -1;

int gameState = 0;
int koin = 150;
int totalPanenSesi = 0;
int alatAktif = 1;
int petakTerpilih = 0;
String catatanRiwayatAktif = "Hari ke-1: Memulai budidaya kebun baru.";

int hariKe = 1;
float waktuSiklus = 0.08;
final float DURASI_SATU_HARI_DETIK = 60.0;
int waktuUpdateTerakhirMs = 0;
int waktuTickTerakhirMs = 0;
final int INTERVAL_TICK_PERAWATAN_MS = 1000;

final int TAS_KOSONG = 0;
final int TAS_BENIH  = 1;
final int TAS_PUPUK  = 2;
final int TAS_PANEN  = 3;

final int JUMLAH_SLOT_TAS = 12;
int[] tasJenis = new int[JUMLAH_SLOT_TAS];
String[] tasTipeBenih = new String[JUMLAH_SLOT_TAS];
int[] tasJumlah = new int[JUMLAH_SLOT_TAS];
int[] tasTanamanId = new int[JUMLAH_SLOT_TAS];
int[] tasPersenPupuk = new int[JUMLAH_SLOT_TAS];

int slotTasDitekan = -1;
int slotTasSedangDigeser = -1;
float dragAwalVx = 0.0;
float dragAwalVy = 0.0;
float dragCurrentVx = 0.0;
float dragCurrentVy = 0.0;
final float AMBANG_DRAG_TAS = 6.0;

final int JUMLAH_SLOT_GUDANG = 100;
int[] gudangSlotItem = new int[JUMLAH_SLOT_GUDANG];
int[] gudangSlotJumlah = new int[JUMLAH_SLOT_GUDANG];

int slotTasDipilih = 0;
int slotGudangDipilih = 0;
int halamanGudang = 0;

int jumlahPetakAktif = 3;
final int MAX_PETAK = 9;
int hargaEkspansi = 60;
int hargaBenihMisteri = 30;
int hargaPupuk = 20;

int waktuAutosaveTerakhir = 0;
final int INTERVAL_AUTOSAVE_MS = 2500;

int fokusInput = 0;
String inputIdUser = "";
String inputPassword = "";
String pesanAkun = "Buat akun baru atau masuk menggunakan akun yang sudah terdaftar.";

boolean tokoTerbuka = false;
boolean tasTerbuka = false;
boolean gudangTerbuka = false;
boolean pengaturanTerbuka = false;
int tabPengaturanAktif = 0;
boolean konfirmasiKeluarGame = false;

String konfirmasiTipe = "";
int konfirmasiTargetPetak = -1;

String notifikasi = "Pilih alat [1]-[5] lalu klik petak untuk merawat tanaman.";
String judulEdukasi = "Panduan Perawatan";
String isiEdukasi = "1. Beli Benih Misteri & Pupuk Organik di [T] Toko; keduanya masuk ke 12 slot Tas.\n" +
                   "2. Geser item di Tas ke slot kosong untuk merapikan posisi; jika dilepas di slot terisi atau di luar slot, item kembali ke slot asal.\n" +
                   "3. Tekan [ESC] kapan saja untuk membuka menu konfirmasi keluar atau tetap di game.";

ArrayList<Petak> lahan;
ArrayList<Tanaman> daftarTanaman;
EdukasiData edukasiData;
PixelArt2D pixelArt;
UIManager uiManager;
AkunManager akunManager;
AudioManager audioManager;

void settings() {
  fullScreen();
  smooth(4);
}

void setup() {
  if (surface != null) {
    surface.setTitle("Kebun Edukasi");
    surface.setResizable(false);
    surface.setLocation(0, 0);
  }
  perbaruiSkalaLayar(true);
  textAlign(LEFT, TOP);

  edukasiData = new EdukasiData();
  edukasiData.muatData("edukasi/tanaman_info.json");

  daftarTanaman = new ArrayList<Tanaman>();
  daftarTanaman.add(new Tanaman(
    0, "Bayam Hijau", "Umum", 32, 4.0, color(62, 168, 74),
    "Sumber zat besi, folat, dan vitamin A/K untuk membantu pembentukan sel darah merah serta menjaga kesehatan mata dan tulang.",
    "Diolah menjadi sayur bening, tumisan sehat, atau campuran menu MPASI dan masakan rumahan bergizi.",
    "Jaga kelembapan tanah di kisaran 30-80% dan basmi hama [4] sejak dini agar daun tetap utuh dan segar."
  ));
  daftarTanaman.add(new Tanaman(
    1, "Kangkung", "Umum", 30, 4.2, color(78, 178, 86),
    "Mengandung serat pangan, beta-karoten, dan vitamin C yang mendukung pencernaan serta daya tahan tubuh.",
    "Cocok untuk tumis kangkung, cah sayuran, atau pelengkap hidangan harian yang cepat diolah.",
    "Pertahankan nutrisi tanah minimal 20% dan hindari genangan air berlebih (>80%) agar pertumbuhan tetap stabil."
  ));
  daftarTanaman.add(new Tanaman(
    2, "Sawi Manis", "Umum", 35, 3.8, color(104, 192, 72),
    "Kaya vitamin C, vitamin K, kalsium, dan antioksidan alami untuk menjaga imunitas serta kepadatan tulang.",
    "Sering digunakan sebagai sayuran pendamping mi, sup, tumisan, atau lalapan matang yang menyegarkan.",
    "Pantau kesehatan daun secara rutin dan beri Pupuk Organik [3] saat nutrisi menipis agar tangkai renyah."
  ));
  daftarTanaman.add(new Tanaman(
    3, "Tomat Merah", "Unggul", 52, 3.1, color(220, 58, 52),
    "Mengandung likopen, vitamin C, dan kalium yang berperan sebagai antioksidan serta mendukung kesehatan jantung dan kulit.",
    "Digunakan sebagai bahan segar salad, sambal, saus alami, jus buah-sayur, maupun bumbu masakan harian.",
    "Hindari air berlebih (>80%) agar perakaran sehat dan buah matang merata tanpa mudah busuk."
  ));
  daftarTanaman.add(new Tanaman(
    4, "Cabai Rawit", "Unggul", 62, 2.8, color(214, 42, 46),
    "Mengandung kapsaisin dan vitamin C tinggi yang membantu menghangatkan tubuh serta menambah cita rasa masakan.",
    "Dimanfaatkan sebagai bumbu penyedap, sambal, atau bahan olahan kuliner nusantara bernilai jual tinggi.",
    "Waspadai hama pada fase tunas; gunakan [4] Basmi Hama segera dan jaga nutrisi >=20% agar buah lebat."
  ));
  daftarTanaman.add(new Tanaman(
    5, "Terong Ungu", "Unggul", 56, 3.0, color(128, 64, 168),
    "Sumber serat larut, antosianin pada kulit ungu, dan kalium yang membantu menjaga kesehatan pencernaan dan pembuluh darah.",
    "Cocok untuk balado terong, sayur lodeh, panggang, atau tumisan keluarga yang mengenyangkan.",
    "Berikan Pupuk Organik [3] ketika nutrisi turun di bawah 20% dan siram [2] secara terukur."
  ));
  daftarTanaman.add(new Tanaman(
    6, "Stroberi Liar", "Langka", 95, 2.2, color(232, 48, 88),
    "Kaya vitamin C, mangan, dan polifenol antioksidan yang mendukung fungsi imun serta perlindungan sel tubuh.",
    "Bermanfaat untuk konsumsi segar, selai rumahan, campuran minuman/yogurt, serta komoditas hortikultura bernilai tinggi.",
    "Lebih sensitif terhadap kekeringan dan hama; periksa bar Air, Nutrisi, dan Kesehatan secara berkala."
  ));
  daftarTanaman.add(new Tanaman(
    7, "Bunga Matahari Emas", "Langka", 105, 2.0, color(245, 196, 34),
    "Bijinya mengandung vitamin E, lemak tak jenuh sehat, dan mineral yang mendukung kesehatan kulit serta metabolisme.",
    "Berperan sebagai tanaman hias kebun yang menarik penyerbuk alami sekaligus penghasil biji/minyak bernilai tinggi.",
    "Pertumbuhan berlangsung lebih bertahap; pertahankan kondisi ideal agar mahkota dan biji berkembang optimal."
  ));
  daftarTanaman.add(new Tanaman(
    8, "Buah Naga Ungu", "Langka", 120, 1.8, color(178, 44, 132),
    "Mengandung betalain antioksidan, serat, dan vitamin C yang membantu menyegarkan tubuh serta menjaga kesehatan pencernaan.",
    "Dikonsumsi sebagai buah segar, jus sehat, campuran hidangan penutup, dan hasil panen unggulan bernilai ekonomi tinggi.",
    "Rawat secara konsisten dengan air ideal (30-80%) dan nutrisi cukup agar hasil panen mencapai nilai jual tertinggi."
  ));

  pixelArt = new PixelArt2D();
  pixelArt.inisialisasiSemuaSprite(daftarTanaman);

  audioManager = new AudioManager();
  audioManager.inisialisasi(this);

  akunManager = new AkunManager();
  akunManager.pastikanFolderSaveAda();

  uiManager = new UIManager();
  inisialisasiLahan();
  resetKeNilaiAwal();

  if (akunManager.muatSesiTerakhir(daftarTanaman)) {
    gameState = 1;
    notifikasi = "Selamat datang kembali, " + akunManager.idUserAktif + ". Memasuki Hari ke-" + hariKe + ".";
    perbaruiEdukasiDariPetak(lahan.get(petakTerpilih));
  } else {
    gameState = 0;
  }

  if (audioManager != null) {
    audioManager.terapkanPengaturanAudio();
  }

  waktuUpdateTerakhirMs = millis();
  waktuTickTerakhirMs = millis();
}

void perbaruiSkalaLayar(boolean paksa) {
  if (!paksa && width == lastScreenW && height == lastScreenH) return;
  lastScreenW = width;
  lastScreenH = height;
  float sw = max(1.0, float(width));
  float sh = max(1.0, float(height));
  skalaLayar = min(sw / BASE_W, sh / BASE_H);
  offsetLayarX = (sw - BASE_W * skalaLayar) * 0.5;
  offsetLayarY = (sh - BASE_H * skalaLayar) * 0.5;
}

float toVirtualX(float screenX) { return (screenX - offsetLayarX) / max(0.0001, skalaLayar); }
float toVirtualY(float screenY) { return (screenY - offsetLayarY) / max(0.0001, skalaLayar); }

void kosongkanSlotTas(int idx) {
  if (idx < 0 || idx >= JUMLAH_SLOT_TAS) return;
  tasJenis[idx] = TAS_KOSONG;
  tasTipeBenih[idx] = "";
  tasJumlah[idx] = 0;
  tasTanamanId[idx] = -1;
  tasPersenPupuk[idx] = 0;
}

void resetStatusDragTas() {
  slotTasDitekan = -1;
  slotTasSedangDigeser = -1;
  dragAwalVx = 0.0;
  dragAwalVy = 0.0;
  dragCurrentVx = 0.0;
  dragCurrentVy = 0.0;
}

boolean pindahkanItemTasKeSlotKosong(int idxAsal, int idxTujuan) {
  if (idxAsal < 0 || idxAsal >= JUMLAH_SLOT_TAS) return false;
  if (idxTujuan < 0 || idxTujuan >= JUMLAH_SLOT_TAS) return false;
  if (idxAsal == idxTujuan) return false;
  if (tasJenis[idxAsal] == TAS_KOSONG) return false;
  if (tasJenis[idxTujuan] != TAS_KOSONG) return false;

  int jns = tasJenis[idxAsal];
  String tp = tasTipeBenih[idxAsal] != null ? tasTipeBenih[idxAsal] : "";
  int jml = tasJumlah[idxAsal];
  int tId = tasTanamanId[idxAsal];
  int pct = tasPersenPupuk[idxAsal];

  tasJenis[idxTujuan] = jns;
  tasTipeBenih[idxTujuan] = tp;
  tasJumlah[idxTujuan] = jml;
  tasTanamanId[idxTujuan] = tId;
  tasPersenPupuk[idxTujuan] = pct;

  kosongkanSlotTas(idxAsal);
  slotTasDipilih = idxTujuan;
  perbaruiEdukasiDariSlotTas(idxTujuan);
  simpanProgresSekarang();
  return true;
}

void inisialisasiLahan() {
  lahan = new ArrayList<Petak>();
  int cols = 3, rows = 3;
  int startX = 96, startY = 194, cellW = 224, cellH = 132, gapX = 24, gapY = 18;
  int index = 0;
  for (int r = 0; r < rows; r++) {
    for (int c = 0; c < cols; c++) {
      int x = startX + c * (cellW + gapX);
      int y = startY + r * (cellH + gapY);
      lahan.add(new Petak(index, x, y, cellW, cellH, index < jumlahPetakAktif));
      index++;
    }
  }
}

void resetKeNilaiAwal() {
  koin = 150;
  totalPanenSesi = 0;
  alatAktif = 1;
  petakTerpilih = 0;
  hariKe = 1;
  waktuSiklus = 0.08;

  for (int i = 0; i < JUMLAH_SLOT_TAS; i++) kosongkanSlotTas(i);
  tasJenis[0] = TAS_BENIH; tasTipeBenih[0] = "Umum"; tasJumlah[0] = 2;
  tasJenis[1] = TAS_PUPUK; tasJumlah[1] = 1; tasPersenPupuk[1] = 100;
  resetStatusDragTas();

  for (int i = 0; i < JUMLAH_SLOT_GUDANG; i++) {
    gudangSlotItem[i] = -1;
    gudangSlotJumlah[i] = 0;
  }

  slotTasDipilih = 0;
  slotGudangDipilih = 0;
  halamanGudang = 0;
  jumlahPetakAktif = 3;
  hargaEkspansi = 60;
  catatanRiwayatAktif = "Hari ke-1: Memulai budidaya kebun baru.";
  tokoTerbuka = false;
  tasTerbuka = false;
  gudangTerbuka = false;
  pengaturanTerbuka = false;
  tabPengaturanAktif = 0;
  konfirmasiKeluarGame = false;
  konfirmasiTipe = "";
  konfirmasiTargetPetak = -1;
  inisialisasiLahan();
}

int cariSlotTasKosong() {
  for (int i = 0; i < JUMLAH_SLOT_TAS; i++) if (tasJenis[i] == TAS_KOSONG) return i;
  return -1;
}

int cariSlotBenihStack(String tipe) {
  if (tipe == null) return -1;
  for (int i = 0; i < JUMLAH_SLOT_TAS; i++) {
    if (tasJenis[i] == TAS_BENIH && tasTipeBenih[i] != null && tasTipeBenih[i].equals(tipe) && tasJumlah[i] > 0) return i;
  }
  return -1;
}

int tambahBenihKeTasStack(String tipe, int jumlah) {
  if (jumlah <= 0 || tipe == null || tipe.length() == 0) return -1;
  int existing = cariSlotBenihStack(tipe);
  if (existing >= 0) { tasJumlah[existing] += jumlah; return existing; }
  int slotKosong = cariSlotTasKosong();
  if (slotKosong >= 0) {
    tasJenis[slotKosong] = TAS_BENIH; tasTipeBenih[slotKosong] = tipe; tasJumlah[slotKosong] = jumlah;
    tasTanamanId[slotKosong] = -1; tasPersenPupuk[slotKosong] = 0;
    return slotKosong;
  }
  return -1;
}

int tambahPupukKeTas(int persenAwal) {
  int slotKosong = cariSlotTasKosong();
  if (slotKosong < 0) return -1;
  tasJenis[slotKosong] = TAS_PUPUK; tasTipeBenih[slotKosong] = ""; tasJumlah[slotKosong] = 1;
  tasTanamanId[slotKosong] = -1; tasPersenPupuk[slotKosong] = constrain(persenAwal, 20, 100);
  return slotKosong;
}

int tambahPanenKeTasNonStack(int idTanaman) {
  if (idTanaman < 0 || idTanaman >= daftarTanaman.size()) return -1;
  int slotKosong = cariSlotTasKosong();
  if (slotKosong < 0) return -1;
  tasJenis[slotKosong] = TAS_PANEN; tasTipeBenih[slotKosong] = ""; tasJumlah[slotKosong] = 1;
  tasTanamanId[slotKosong] = idTanaman; tasPersenPupuk[slotKosong] = 0;
  return slotKosong;
}

String ambilSatuBenihDariTas() {
  int targetIdx = -1;
  if (slotTasDipilih >= 0 && slotTasDipilih < JUMLAH_SLOT_TAS &&
      tasJenis[slotTasDipilih] == TAS_BENIH && tasJumlah[slotTasDipilih] > 0) {
    targetIdx = slotTasDipilih;
  } else {
    for (int i = 0; i < JUMLAH_SLOT_TAS; i++) {
      if (tasJenis[i] == TAS_BENIH && tasJumlah[i] > 0) { targetIdx = i; break; }
    }
  }
  if (targetIdx < 0) return "";
  String tipeDiambil = tasTipeBenih[targetIdx] != null ? tasTipeBenih[targetIdx] : "Umum";
  tasJumlah[targetIdx]--;
  if (tasJumlah[targetIdx] <= 0) kosongkanSlotTas(targetIdx);
  return tipeDiambil;
}

int cariIndeksPupukAktif() {
  if (slotTasDipilih >= 0 && slotTasDipilih < JUMLAH_SLOT_TAS &&
      tasJenis[slotTasDipilih] == TAS_PUPUK && tasPersenPupuk[slotTasDipilih] > 0) {
    return slotTasDipilih;
  }
  for (int i = 0; i < JUMLAH_SLOT_TAS; i++) {
    if (tasJenis[i] == TAS_PUPUK && tasPersenPupuk[i] > 0) return i;
  }
  return -1;
}

int totalUnitBenihDiTas() {
  int total = 0;
  for (int i = 0; i < JUMLAH_SLOT_TAS; i++) if (tasJenis[i] == TAS_BENIH && tasJumlah[i] > 0) total += tasJumlah[i];
  return total;
}

int jumlahItemPupukDiTas() {
  int cnt = 0;
  for (int i = 0; i < JUMLAH_SLOT_TAS; i++) if (tasJenis[i] == TAS_PUPUK && tasPersenPupuk[i] > 0) cnt++;
  return cnt;
}

int persenPupukAktifTertinggi() {
  int idx = cariIndeksPupukAktif();
  return idx >= 0 ? tasPersenPupuk[idx] : 0;
}

int jumlahPanenDiTas() {
  int cnt = 0;
  for (int i = 0; i < JUMLAH_SLOT_TAS; i++) if (tasJenis[i] == TAS_PANEN && tasTanamanId[i] >= 0) cnt++;
  return cnt;
}

int jumlahSlotTasTerpakai() {
  int cnt = 0;
  for (int i = 0; i < JUMLAH_SLOT_TAS; i++) if (tasJenis[i] != TAS_KOSONG) cnt++;
  return cnt;
}

void perbaruiEdukasiDariPetak(Petak p) {
  if (p == null) return;
  if (!p.terbuka) judulEdukasi = "Petak #" + (p.id + 1) + " (Terkunci)";
  else if (p.tanaman == null) judulEdukasi = "Petak #" + (p.id + 1) + " (Siap Tanam)";
  else if (p.layu()) judulEdukasi = "Tanaman Layu: " + p.tanaman.nama;
  else if (p.siapPanen()) judulEdukasi = "Siap Panen: " + p.tanaman.nama;
  else judulEdukasi = p.tanaman.nama + " (Benih " + p.tanaman.tipeBenih + ")";
  isiEdukasi = p.getCatatanEdukasiKontekstual();
}

boolean adaModalTerbuka() {
  return konfirmasiKeluarGame || pengaturanTerbuka || tokoTerbuka || tasTerbuka || gudangTerbuka || konfirmasiTipe.length() > 0;
}

String getLabelWaktu5Fase() {
  if (waktuSiklus < 0.20) return "Pagi";
  if (waktuSiklus < 0.44) return "Siang";
  if (waktuSiklus < 0.62) return "Sore";
  if (waktuSiklus < 0.82) return "Malam";
  return "Tengah Malam";
}

void updateSiklusDanPerawatan() {
  int sekarang = millis();
  float dtDetik = (sekarang - waktuUpdateTerakhirMs) / 1000.0;
  waktuUpdateTerakhirMs = sekarang;

  if (dtDetik < 0.0) dtDetik = 0.0;
  if (dtDetik > 0.25) dtDetik = 0.25;

  if (gameState != 2 || adaModalTerbuka()) return;

  String faseSebelum = getLabelWaktu5Fase();
  waktuSiklus += dtDetik / DURASI_SATU_HARI_DETIK;
  if (waktuSiklus >= 1.0) {
    int tambahHari = int(waktuSiklus);
    hariKe += tambahHari;
    waktuSiklus -= tambahHari;
    if (waktuSiklus < 0.0 || waktuSiklus >= 1.0) waktuSiklus = 0.0;
    catatanRiwayatAktif = "Hari ke-" + hariKe + ": Siklus berganti ke Pagi (" + koin + " Koin, Tas " + jumlahSlotTasTerpakai() + "/12 slot, Gudang " + jumlahSlotGudangTerpakai() + "/100 slot).";
    notifikasi = "Pagi telah tiba. Memasuki Hari ke-" + hariKe + " di kebun.";
    simpanProgresSekarang();
  } else {
    String faseSesudah = getLabelWaktu5Fase();
    if (!faseSebelum.equals(faseSesudah)) {
      notifikasi = "Waktu berganti menjadi " + faseSesudah + " (Hari ke-" + hariKe + ").";
    }
  }

  if (sekarang - waktuTickTerakhirMs >= INTERVAL_TICK_PERAWATAN_MS) {
    int jumlahTick = (sekarang - waktuTickTerakhirMs) / INTERVAL_TICK_PERAWATAN_MS;
    if (jumlahTick > 5) jumlahTick = 5;
    waktuTickTerakhirMs = sekarang;
    for (int t = 0; t < jumlahTick; t++) {
      for (Petak p : lahan) {
        String eventPetak = p.updateTickPerawatan();
        if (eventPetak.length() > 0) {
          notifikasi = eventPetak;
          if (p.id == petakTerpilih) perbaruiEdukasiDariPetak(p);
        }
      }
    }
  }
}

void simpanProgresSekarang() {
  if (audioManager != null) audioManager.simpanPreferensiGlobal();
  if (akunManager != null && akunManager.sudahLogin) {
    akunManager.simpanProgres(
      koin, totalPanenSesi, hariKe, waktuSiklus,
      tasJenis, tasTipeBenih, tasJumlah, tasTanamanId, tasPersenPupuk,
      gudangSlotItem, gudangSlotJumlah, jumlahPetakAktif, hargaEkspansi, catatanRiwayatAktif, lahan
    );
    waktuAutosaveTerakhir = millis();
  }
}

int cariSlotGudangKosong() {
  for (int i = 0; i < JUMLAH_SLOT_GUDANG; i++) if (gudangSlotItem[i] < 0) return i;
  return -1;
}

int cariSlotStackGudang(int idTanaman) {
  for (int i = 0; i < JUMLAH_SLOT_GUDANG; i++) {
    if (gudangSlotItem[i] == idTanaman && gudangSlotJumlah[i] > 0) return i;
  }
  return -1;
}

int simpanKeGudangStack(int idTanaman, int jumlah) {
  if (idTanaman < 0 || idTanaman >= daftarTanaman.size() || jumlah <= 0) return -1;
  int existingSlot = cariSlotStackGudang(idTanaman);
  if (existingSlot >= 0) { gudangSlotJumlah[existingSlot] += jumlah; return existingSlot; }
  int emptySlot = cariSlotGudangKosong();
  if (emptySlot >= 0) { gudangSlotItem[emptySlot] = idTanaman; gudangSlotJumlah[emptySlot] = jumlah; return emptySlot; }
  return -1;
}

int jumlahSlotGudangTerpakai() {
  int cnt = 0;
  for (int i = 0; i < JUMLAH_SLOT_GUDANG; i++) if (gudangSlotItem[i] >= 0 && gudangSlotJumlah[i] > 0) cnt++;
  return cnt;
}

int totalItemDiGudang() {
  int total = 0;
  for (int i = 0; i < JUMLAH_SLOT_GUDANG; i++) if (gudangSlotItem[i] >= 0 && gudangSlotJumlah[i] > 0) total += gudangSlotJumlah[i];
  return total;
}

int hitungNilaiTasPanen() {
  int total = 0;
  for (int i = 0; i < JUMLAH_SLOT_TAS; i++) {
    if (tasJenis[i] == TAS_PANEN && tasTanamanId[i] >= 0 && tasTanamanId[i] < daftarTanaman.size()) {
      total += daftarTanaman.get(tasTanamanId[i]).hargaJual;
    }
  }
  return total;
}

int hitungNilaiGudang() {
  int total = 0;
  for (int i = 0; i < JUMLAH_SLOT_GUDANG; i++) {
    int idTan = gudangSlotItem[i];
    int jml = gudangSlotJumlah[i];
    if (idTan >= 0 && idTan < daftarTanaman.size() && jml > 0) total += daftarTanaman.get(idTan).hargaJual * jml;
  }
  return total;
}

String undiTipeBenihMisteri() {
  float r = random(100.0);
  if (r < 60.0) return "Umum";
  if (r < 88.0) return "Unggul";
  return "Langka";
}

Tanaman undiTanamanDariTipe(String tipe) {
  if (tipe != null && tipe.equals("Umum")) {
    float r = random(100.0);
    if (r < 45.0) return daftarTanaman.get(0);
    if (r < 80.0) return daftarTanaman.get(1);
    return daftarTanaman.get(2);
  } else if (tipe != null && tipe.equals("Unggul")) {
    float r = random(100.0);
    if (r < 45.0) return daftarTanaman.get(3);
    if (r < 80.0) return daftarTanaman.get(4);
    return daftarTanaman.get(5);
  } else {
    float r = random(100.0);
    if (r < 45.0) return daftarTanaman.get(6);
    if (r < 75.0) return daftarTanaman.get(7);
    return daftarTanaman.get(8);
  }
}

void draw() {
  perbaruiSkalaLayar(false);
  updateSiklusDanPerawatan();

  if (audioManager != null) {
    audioManager.update();
  }

  background(22, 42, 28);

  pushMatrix();
  translate(offsetLayarX, offsetLayarY);
  scale(skalaLayar);

  uiManager.gambarBackground5Fase(waktuSiklus);

  if (gameState == 0) {
    uiManager.tampilLayarAkun(fokusInput, inputIdUser, inputPassword, pesanAkun);
    uiManager.gambarLabelVersiAwal(VERSI_GAME);
  } else if (gameState == 1) {
    uiManager.tampilStartScreen(akunManager.idUserAktif, hariKe, koin);
    uiManager.gambarLabelVersiAwal(VERSI_GAME);
  } else if (gameState == 2) {
    if (akunManager.sudahLogin && millis() - waktuAutosaveTerakhir >= INTERVAL_AUTOSAVE_MS) {
      simpanProgresSekarang();
    }

    Petak petakDipantau = getPetakDipantau();

    uiManager.tampilGameplay(
      hariKe, waktuSiklus, getLabelWaktu5Fase(), koin,
      jumlahItemPupukDiTas(), persenPupukAktifTertinggi(), totalUnitBenihDiTas(), jumlahPanenDiTas(),
      jumlahSlotTasTerpakai(), JUMLAH_SLOT_TAS, jumlahSlotGudangTerpakai(), JUMLAH_SLOT_GUDANG,
      jumlahPetakAktif, MAX_PETAK, alatAktif, petakTerpilih, petakDipantau, lahan,
      judulEdukasi, isiEdukasi, notifikasi
    );

    if (tasTerbuka) {
      float vxHover = toVirtualX(mouseX);
      float vyHover = toVirtualY(mouseY);
      int slotHoverDrag = (slotTasSedangDigeser >= 0) ? uiManager.getSlotTasDiklik(vxHover, vyHover) : -1;
      uiManager.tampilModalTas12Slot(
        tasJenis, tasTipeBenih, tasJumlah, tasTanamanId, tasPersenPupuk, slotTasDipilih,
        slotTasSedangDigeser, slotHoverDrag, dragCurrentVx, dragCurrentVy, daftarTanaman
      );
    }
    if (gudangTerbuka) {
      uiManager.tampilModalGudang100Slot(gudangSlotItem, gudangSlotJumlah, JUMLAH_SLOT_GUDANG, halamanGudang, slotGudangDipilih, jumlahSlotTasTerpakai(), JUMLAH_SLOT_TAS, daftarTanaman);
    }
    if (tokoTerbuka) {
      uiManager.tampilModalTokoMisteri(
        koin, totalUnitBenihDiTas(), jumlahItemPupukDiTas(), hitungNilaiTasPanen(), hitungNilaiGudang(),
        jumlahPanenDiTas(), totalItemDiGudang(), jumlahSlotTasTerpakai(), JUMLAH_SLOT_TAS,
        hargaBenihMisteri, hargaPupuk, hargaEkspansi, jumlahPetakAktif, MAX_PETAK
      );
    }
  }

  if (pengaturanTerbuka) {
    uiManager.tampilModalPengaturanTerpisah(
      tabPengaturanAktif,
      akunManager != null && akunManager.sudahLogin,
      akunManager != null ? akunManager.idUserAktif : "",
      catatanRiwayatAktif,
      audioManager
    );
  }

  if (konfirmasiTipe.equals("KELUAR_AKUN")) {
    uiManager.tampilModalKonfirmasi(
      "Konfirmasi Keluar Akun",
      "Progres budidaya akun '" + akunManager.idUserAktif + "' akan disimpan sebelum keluar.\nLanjutkan keluar dari akun ini?",
      "Ya, Keluar Akun"
    );
  } else if (konfirmasiTipe.equals("BERSIH_LAYU") && konfirmasiTargetPetak >= 0 && konfirmasiTargetPetak < lahan.size()) {
    Petak ptL = lahan.get(konfirmasiTargetPetak);
    String namaTanLayu = (ptL.tanaman != null) ? ptL.tanaman.nama : "tanaman";
    uiManager.tampilModalKonfirmasi(
      "Bersihkan Tanaman Layu",
      "Bersihkan " + namaTanLayu + " yang sudah layu di Petak #" + (konfirmasiTargetPetak + 1) + " agar lahan siap ditanami kembali?",
      "Ya, Bersihkan"
    );
  }

  if (konfirmasiKeluarGame) {
    uiManager.tampilModalKonfirmasiKeluarGame(akunManager != null && akunManager.sudahLogin);
  }

  popMatrix();
}

void prosesBuatAkun() {
  String hasil = akunManager.buatAkun(inputIdUser, inputPassword, daftarTanaman);
  pesanAkun = hasil;
  if (akunManager.sudahLogin) {
    inputPassword = "";
    gameState = 1;
    notifikasi = "Akun " + akunManager.idUserAktif + " aktif. Siap memulai budidaya kebun.";
    perbaruiEdukasiDariPetak(lahan.get(petakTerpilih));
  }
  if (audioManager != null) audioManager.terapkanPengaturanAudio();
}

void prosesMasukAkun() {
  String hasil = akunManager.masukAkun(inputIdUser, inputPassword, daftarTanaman);
  pesanAkun = hasil;
  if (akunManager.sudahLogin) {
    inputPassword = "";
    gameState = 1;
    notifikasi = "Selamat datang kembali, " + akunManager.idUserAktif + ". Memasuki Hari ke-" + hariKe + ".";
    perbaruiEdukasiDariPetak(lahan.get(petakTerpilih));
  }
  if (audioManager != null) audioManager.terapkanPengaturanAudio();
}

void prosesGantiAkun() {
  simpanProgresSekarang();
  pengaturanTerbuka = false;
  tabPengaturanAktif = 0;
  tokoTerbuka = false;
  tasTerbuka = false;
  gudangTerbuka = false;
  resetStatusDragTas();
  konfirmasiTipe = "";
  konfirmasiTargetPetak = -1;
  inputIdUser = "";
  inputPassword = "";
  fokusInput = 0;
  pesanAkun = "Progres akun tersimpan. Silakan masuk ke akun lain atau buat akun baru.";
  gameState = 0;
  if (audioManager != null) audioManager.terapkanPengaturanAudio();
}

void prosesKeluarAkun() {
  simpanProgresSekarang();
  akunManager.keluarAkun();
  resetKeNilaiAwal();
  inputIdUser = "";
  inputPassword = "";
  fokusInput = 0;
  pesanAkun = "Progres tersimpan dan sesi akun telah diakhiri.";
  gameState = 0;
  if (audioManager != null) audioManager.terapkanPengaturanAudio();
}

void jalankanKonfirmasiYa() {
  if (konfirmasiTipe.equals("KELUAR_AKUN")) {
    konfirmasiTipe = "";
    konfirmasiTargetPetak = -1;
    prosesKeluarAkun();
  } else if (konfirmasiTipe.equals("BERSIH_LAYU")) {
    if (konfirmasiTargetPetak >= 0 && konfirmasiTargetPetak < lahan.size()) {
      Petak p = lahan.get(konfirmasiTargetPetak);
      String namaLama = (p.tanaman != null) ? p.tanaman.nama : "Tanaman";
      p.reset();
      notifikasi = namaLama + " yang layu di Petak #" + (p.id + 1) + " telah dibersihkan. Petak siap ditanami.";
      perbaruiEdukasiDariPetak(p);
      simpanProgresSekarang();
    }
    konfirmasiTipe = "";
    konfirmasiTargetPetak = -1;
    waktuUpdateTerakhirMs = millis();
    waktuTickTerakhirMs = millis();
  }
}

Petak getPetakDipantau() {
  float vx = toVirtualX(mouseX);
  float vy = toVirtualY(mouseY);
  for (Petak p : lahan) if (p.diKlik(vx, vy) && p.terbuka) return p;
  if (petakTerpilih >= 0 && petakTerpilih < lahan.size()) return lahan.get(petakTerpilih);
  return lahan.get(0);
}

void keluarDariGameAman() {
  simpanProgresSekarang();
  if (audioManager != null) {
    audioManager.hentikanSaatKeluarGame();
  }
  exit();
}

void mouseDragged() {
  if (!tasTerbuka || slotTasDitekan < 0) return;
  float vx = toVirtualX(mouseX);
  float vy = toVirtualY(mouseY);
  dragCurrentVx = vx;
  dragCurrentVy = vy;

  if (slotTasSedangDigeser < 0) {
    float jarak = dist(dragAwalVx, dragAwalVy, vx, vy);
    if (jarak >= AMBANG_DRAG_TAS) {
      slotTasSedangDigeser = slotTasDitekan;
      slotTasDipilih = slotTasDitekan;
    }
  }
}

void mouseReleased() {
  if (!tasTerbuka) {
    resetStatusDragTas();
    return;
  }

  float vx = toVirtualX(mouseX);
  float vy = toVirtualY(mouseY);

  if (slotTasSedangDigeser >= 0) {
    int idxAsal = slotTasSedangDigeser;
    int idxTujuan = uiManager.getSlotTasDiklik(vx, vy);
    String labelItem = uiManager.getNamaItemTas(idxAsal, tasJenis, tasTipeBenih, tasJumlah, tasTanamanId, tasPersenPupuk, daftarTanaman);

    if (idxTujuan >= 0 && idxTujuan != idxAsal && tasJenis[idxTujuan] == TAS_KOSONG) {
      if (pindahkanItemTasKeSlotKosong(idxAsal, idxTujuan)) {
        notifikasi = labelItem + " dipindahkan dari Slot #" + (idxAsal + 1) + " ke Slot #" + (idxTujuan + 1) + ".";
      }
    } else {
      slotTasDipilih = idxAsal;
      if (idxTujuan >= 0 && idxTujuan != idxAsal && tasJenis[idxTujuan] != TAS_KOSONG) {
        notifikasi = "Slot #" + (idxTujuan + 1) + " sudah terisi. " + labelItem + " dikembalikan ke Slot #" + (idxAsal + 1) + ".";
      } else {
        notifikasi = labelItem + " dikembalikan ke Slot #" + (idxAsal + 1) + ".";
      }
    }

    resetStatusDragTas();
    return;
  }

  if (slotTasDitekan >= 0) {
    int klikSlot = uiManager.getSlotTasDiklik(vx, vy);
    if (klikSlot == slotTasDitekan) {
      slotTasDipilih = klikSlot;
      perbaruiEdukasiDariSlotTas(klikSlot);
    }
  }

  resetStatusDragTas();
}

void mousePressed() {
  float vx = toVirtualX(mouseX);
  float vy = toVirtualY(mouseY);

  if (konfirmasiKeluarGame) {
    if (uiManager.klikKonfirmasiKeluarGameYa(vx, vy)) { keluarDariGameAman(); return; }
    if (uiManager.klikKonfirmasiKeluarGameTetap(vx, vy)) { konfirmasiKeluarGame = false; waktuUpdateTerakhirMs = millis(); waktuTickTerakhirMs = millis(); return; }
    return;
  }

  if (konfirmasiTipe.length() > 0) {
    if (uiManager.klikKonfirmasiYa(vx, vy)) { jalankanKonfirmasiYa(); return; }
    if (uiManager.klikKonfirmasiBatal(vx, vy)) { konfirmasiTipe = ""; konfirmasiTargetPetak = -1; waktuUpdateTerakhirMs = millis(); waktuTickTerakhirMs = millis(); return; }
    return;
  }

  if (pengaturanTerbuka) {
    if (uiManager.klikTutupPengaturanTerpisah(vx, vy)) { pengaturanTerbuka = false; waktuUpdateTerakhirMs = millis(); waktuTickTerakhirMs = millis(); return; }
    if (uiManager.klikTabAkunPengaturan(vx, vy)) { tabPengaturanAktif = 0; return; }
    if (uiManager.klikTabMusikPengaturan(vx, vy)) { tabPengaturanAktif = 1; return; }

    if (tabPengaturanAktif == 0) {
      if (akunManager != null && akunManager.sudahLogin) {
        if (uiManager.klikGantiAkunPengaturan(vx, vy)) { prosesGantiAkun(); return; }
        if (uiManager.klikKeluarAkunPengaturan(vx, vy)) { konfirmasiTipe = "KELUAR_AKUN"; return; }
      } else {
        if (uiManager.klikKeLayarAkunDariPengaturan(vx, vy)) { pengaturanTerbuka = false; gameState = 0; return; }
      }
    } else if (tabPengaturanAktif == 1 && audioManager != null) {
      if (uiManager.klikToggleMusikPengaturan(vx, vy)) { audioManager.setMusikAktif(!audioManager.musikAktif); notifikasi = audioManager.getStatusRingkas(); simpanProgresSekarang(); return; }
      if (uiManager.klikVolumeTurunPengaturan(vx, vy)) { audioManager.setVolumeMusik(audioManager.volumeMusik - 0.10); notifikasi = audioManager.getStatusRingkas(); simpanProgresSekarang(); return; }
      if (uiManager.klikVolumeNaikPengaturan(vx, vy)) { audioManager.setVolumeMusik(audioManager.volumeMusik + 0.10); notifikasi = audioManager.getStatusRingkas(); simpanProgresSekarang(); return; }
      float volKlik = uiManager.getVolumeBarKlikPengaturan(vx, vy);
      if (volKlik >= 0.0) { audioManager.setVolumeMusik(volKlik); notifikasi = audioManager.getStatusRingkas(); simpanProgresSekarang(); return; }
      if (uiManager.klikToggleEfekSuaraPengaturan(vx, vy)) { audioManager.setEfekSuaraAktif(!audioManager.efekSuaraAktif); notifikasi = "Efek Suara Interaksi: " + (audioManager.efekSuaraAktif ? "Aktif" : "Mati"); simpanProgresSekarang(); return; }
    }
    return;
  }

  if (gameState == 0) {
    if (uiManager.klikFieldIdUser(vx, vy)) { fokusInput = 0; return; }
    if (uiManager.klikFieldPassword(vx, vy)) { fokusInput = 1; return; }
    if (uiManager.klikTombolBuatAkun(vx, vy)) { prosesBuatAkun(); return; }
    if (uiManager.klikTombolMasukAkun(vx, vy)) { prosesMasukAkun(); return; }
    return;
  }

  if (gameState == 1) {
    if (uiManager.klikTombolMulai(vx, vy)) {
      waktuUpdateTerakhirMs = millis(); waktuTickTerakhirMs = millis(); gameState = 2;
      perbaruiEdukasiDariPetak(lahan.get(petakTerpilih));
      return;
    }
    if (uiManager.klikTombolPengaturanStart(vx, vy)) { pengaturanTerbuka = true; return; }
    return;
  }

  if (tokoTerbuka) {
    if (uiManager.klikTutupToko(vx, vy)) { tokoTerbuka = false; waktuUpdateTerakhirMs = millis(); waktuTickTerakhirMs = millis(); return; }
    if (uiManager.klikBeliBenihMisteri(vx, vy)) { beliBenihMisteri(); return; }
    if (uiManager.klikBeliPupuk(vx, vy)) { beliPupuk(); return; }
    if (uiManager.klikJualPanenToko(vx, vy)) { jualPanenTasDanGudang(); return; }
    if (uiManager.klikEkspansiLahan(vx, vy)) { perluasLahan(); return; }
    return;
  }

  if (tasTerbuka) {
    if (uiManager.klikTutupTas(vx, vy)) {
      resetStatusDragTas();
      tasTerbuka = false;
      waktuUpdateTerakhirMs = millis();
      waktuTickTerakhirMs = millis();
      return;
    }
    int klikSlot = uiManager.getSlotTasDiklik(vx, vy);
    if (klikSlot >= 0) {
      slotTasDipilih = klikSlot;
      perbaruiEdukasiDariSlotTas(klikSlot);
      if (tasJenis[klikSlot] != TAS_KOSONG) {
        slotTasDitekan = klikSlot;
        slotTasSedangDigeser = -1;
        dragAwalVx = vx;
        dragAwalVy = vy;
        dragCurrentVx = vx;
        dragCurrentVy = vy;
      } else {
        resetStatusDragTas();
      }
      return;
    }
    resetStatusDragTas();
    if (uiManager.klikPindahKeGudangDariTas(vx, vy)) { pindahkanSlotTasKeGudang(slotTasDipilih); return; }
    if (uiManager.klikSimpanSemuaTasKeGudang(vx, vy)) { pindahkanSemuaPanenTasKeGudang(); return; }
    if (uiManager.klikBukaGudangDariTas(vx, vy)) { tasTerbuka = false; gudangTerbuka = true; perbaruiEdukasiDariSlotGudang(slotGudangDipilih); return; }
    return;
  }

  if (gudangTerbuka) {
    if (uiManager.klikTutupGudang(vx, vy)) { gudangTerbuka = false; waktuUpdateTerakhirMs = millis(); waktuTickTerakhirMs = millis(); return; }
    if (uiManager.klikHalamanGudangPrev(vx, vy)) { halamanGudang = max(0, halamanGudang - 1); slotGudangDipilih = halamanGudang * 20; perbaruiEdukasiDariSlotGudang(slotGudangDipilih); return; }
    if (uiManager.klikHalamanGudangNext(vx, vy)) { halamanGudang = min(4, halamanGudang + 1); slotGudangDipilih = halamanGudang * 20; perbaruiEdukasiDariSlotGudang(slotGudangDipilih); return; }
    int klikSlotG = uiManager.getSlotGudangDiklik(vx, vy, halamanGudang);
    if (klikSlotG >= 0) { slotGudangDipilih = klikSlotG; perbaruiEdukasiDariSlotGudang(klikSlotG); return; }
    if (uiManager.klikAmbilKeTasDariGudang(vx, vy)) { pindahkanSatuDariGudangKeTas(slotGudangDipilih); return; }
    if (uiManager.klikJualSlotGudang(vx, vy)) { jualSatuItemDariGudang(slotGudangDipilih); return; }
    return;
  }

  if (uiManager.klikTombolPengaturanGameplay(vx, vy)) {
    pengaturanTerbuka = true; tokoTerbuka = false; tasTerbuka = false; gudangTerbuka = false;
    return;
  }
  if (uiManager.klikTombolBukaGudangPanel(vx, vy)) {
    gudangTerbuka = true; tokoTerbuka = false; tasTerbuka = false;
    perbaruiEdukasiDariSlotGudang(slotGudangDipilih);
    return;
  }

  if (uiManager.klikTombolBawah(0, vx, vy)) { alatAktif = 1; return; }
  if (uiManager.klikTombolBawah(1, vx, vy)) { alatAktif = 2; return; }
  if (uiManager.klikTombolBawah(2, vx, vy)) { alatAktif = 3; return; }
  if (uiManager.klikTombolBawah(3, vx, vy)) { alatAktif = 4; return; }
  if (uiManager.klikTombolBawah(4, vx, vy)) { alatAktif = 5; return; }
  if (uiManager.klikTombolBawah(5, vx, vy)) { tokoTerbuka = !tokoTerbuka; if (tokoTerbuka) { tasTerbuka = false; gudangTerbuka = false; resetStatusDragTas(); } return; }
  if (uiManager.klikTombolBawah(6, vx, vy)) { tasTerbuka = !tasTerbuka; resetStatusDragTas(); if (tasTerbuka) { tokoTerbuka = false; gudangTerbuka = false; perbaruiEdukasiDariSlotTas(slotTasDipilih); } return; }

  for (Petak p : lahan) {
    if (p.diKlik(vx, vy)) {
      petakTerpilih = p.id;
      perbaruiEdukasiDariPetak(p);

      if (!p.terbuka) {
        notifikasi = "Petak #" + (p.id + 1) + " masih terkunci. Buka petak baru melalui [T] Toko.";
        break;
      }

      if (alatAktif == 1) {
        if (p.layu()) notifikasi = "Petak #" + (p.id + 1) + " berisi tanaman layu. Bersihkan terlebih dahulu dengan [5] Panen.";
        else if (!p.kosong()) notifikasi = "Petak #" + (p.id + 1) + " sudah ditanami " + p.tanaman.nama + ". " + p.tanaman.getPemberitahuanSingkat();
        else if (totalUnitBenihDiTas() == 0) notifikasi = "Benih di Tas kosong. Beli Benih Misteri di [T] Toko terlebih dahulu.";
        else {
          String tipeBenih = ambilSatuBenihDariTas();
          if (tipeBenih.length() == 0) notifikasi = "Tidak ada benih yang tersedia di Tas untuk ditanam.";
          else {
            Tanaman t = undiTanamanDariTipe(tipeBenih);
            p.tanam(t);
            perbaruiEdukasiDariPetak(p);
            notifikasi = "Benih " + tipeBenih + " ditanam di Petak #" + (p.id + 1) + " -> " + t.nama + ". Kegunaan: " + t.kegunaanSehariHari;
            simpanProgresSekarang();
          }
        }
      } else if (alatAktif == 2) {
        if (p.kosong()) notifikasi = "Petak #" + (p.id + 1) + " masih kosong. Tanam benih [1] sebelum menyiram.";
        else if (p.layu()) notifikasi = p.tanaman.nama + " sudah layu dan tidak dapat disiram. Bersihkan dengan [5] Panen.";
        else {
          p.siram();
          String infoAir = (p.air > 80) ? " (Perhatian: kelembapan >80%, hindari menyiram berlebih)" : " (Kelembapan ideal 30-80%)";
          notifikasi = p.tanaman.nama + " disiram. Air: " + int(p.air) + "%" + infoAir + ".";
          perbaruiEdukasiDariPetak(p);
          simpanProgresSekarang();
        }
      } else if (alatAktif == 3) {
        if (p.kosong()) notifikasi = "Petak #" + (p.id + 1) + " masih kosong. Pupuk hanya diterapkan pada tanaman aktif.";
        else if (p.layu()) notifikasi = p.tanaman.nama + " sudah layu. Bersihkan petak dengan [5] Panen sebelum menanam baru.";
        else {
          int idxPupuk = cariIndeksPupukAktif();
          if (idxPupuk < 0) notifikasi = "Pupuk Organik di Tas habis. Beli Pupuk Organik di [T] Toko.";
          else {
            tasPersenPupuk[idxPupuk] -= 20;
            p.beriPupuk();
            if (tasPersenPupuk[idxPupuk] <= 0) {
              kosongkanSlotTas(idxPupuk);
              notifikasi = "Pupuk Organik digunakan (-20% -> 0%, item habis). Nutrisi " + p.tanaman.nama + ": " + int(p.nutrisi) + "%.";
            } else {
              notifikasi = "Pupuk Organik digunakan (-20%, sisa " + tasPersenPupuk[idxPupuk] + "%). Nutrisi " + p.tanaman.nama + ": " + int(p.nutrisi) + "%.";
            }
            perbaruiEdukasiDariPetak(p);
            simpanProgresSekarang();
          }
        }
      } else if (alatAktif == 4) {
        if (p.kosong()) notifikasi = "Petak #" + (p.id + 1) + " masih kosong, tidak ada tanaman terserang hama.";
        else if (p.layu()) notifikasi = p.tanaman.nama + " sudah layu. Bersihkan dengan [5] Panen.";
        else if (!p.adaHama) notifikasi = "Tidak ada hama pada " + p.tanaman.nama + " di Petak #" + (p.id + 1) + ".";
        else {
          p.basmiHama();
          notifikasi = "Hama pada " + p.tanaman.nama + " berhasil dibasmi. Kesehatan meningkat.";
          perbaruiEdukasiDariPetak(p);
          simpanProgresSekarang();
        }
      } else if (alatAktif == 5) {
        if (p.kosong()) notifikasi = "Petak #" + (p.id + 1) + " kosong, belum ada hasil panen.";
        else if (p.siapPanen()) {
          int slotKosong = tambahPanenKeTasNonStack(p.tanaman.id);
          if (slotKosong < 0) notifikasi = "Tas penuh (12/12 slot). Pindahkan panen ke Gudang (100 slot) atau jual di [T] Toko.";
          else {
            Tanaman t = p.tanaman;
            slotTasDipilih = slotKosong;
            totalPanenSesi++;
            catatanRiwayatAktif = "Hari ke-" + hariKe + ": Panen " + t.nama + " masuk ke Tas Slot #" + (slotKosong + 1) + ".";
            judulEdukasi = "Panen: " + t.nama;
            isiEdukasi = "Hasil panen " + t.nama + " tersimpan di Tas Slot #" + (slotKosong + 1) + ".\n\n" + t.getRingkasanManfaatKegunaan();
            notifikasi = "Panen " + t.nama + " masuk Tas #" + (slotKosong + 1) + ". Manfaat: " + t.manfaatGizi;
            p.reset();
            simpanProgresSekarang();
          }
        } else if (p.layu()) {
          konfirmasiTipe = "BERSIH_LAYU";
          konfirmasiTargetPetak = p.id;
        } else {
          notifikasi = p.tanaman.nama + " belum siap panen (Progres tumbuh: " + int(p.progresTumbuh) + "%).";
        }
      }
      break;
    }
  }
}

void perbaruiEdukasiDariSlotTas(int idx) {
  if (idx < 0 || idx >= JUMLAH_SLOT_TAS) return;
  if (tasJenis[idx] == TAS_PANEN && tasTanamanId[idx] >= 0 && tasTanamanId[idx] < daftarTanaman.size()) {
    Tanaman t = daftarTanaman.get(tasTanamanId[idx]);
    judulEdukasi = "Hasil Panen: " + t.nama;
    isiEdukasi = "Tersimpan di Tas Slot #" + (idx + 1) + " (Nilai jual: " + t.hargaJual + " Koin).\n\n" + t.getRingkasanManfaatKegunaan();
  } else if (tasJenis[idx] == TAS_BENIH) {
    judulEdukasi = "Benih " + tasTipeBenih[idx];
    isiEdukasi = "Jumlah tumpukan: x" + tasJumlah[idx] + " di Tas Slot #" + (idx + 1) + ".\n\n" +
                 "Tanam benih ini menggunakan alat [1] Tanam pada petak kosong untuk mengungkap jenis tanaman spesifik beserta manfaat dan kegunaannya.";
  } else if (tasJenis[idx] == TAS_PUPUK) {
    int pct = tasPersenPupuk[idx];
    judulEdukasi = "Pupuk Organik (" + pct + "%)";
    isiEdukasi = "Sisa pemakaian: " + max(1, pct / 20) + " kali (-20% setiap kali digunakan; item otomatis terhapus saat mencapai 0%).\n\n" +
                 "Gunakan alat [3] Pupuk pada tanaman aktif yang nutrisinya rendah (<20%) untuk mempercepat pertumbuhan.";
  }
}

void perbaruiEdukasiDariSlotGudang(int idx) {
  if (idx < 0 || idx >= JUMLAH_SLOT_GUDANG) return;
  int idTan = gudangSlotItem[idx];
  int jml = gudangSlotJumlah[idx];
  if (idTan >= 0 && idTan < daftarTanaman.size() && jml > 0) {
    Tanaman t = daftarTanaman.get(idTan);
    judulEdukasi = "Gudang: " + t.nama + " (x" + jml + ")";
    isiEdukasi = "Tersimpan di Gudang Slot #" + (idx + 1) + " (Nilai satuan: " + t.hargaJual + " Koin, Total: " + (t.hargaJual * jml) + " Koin).\n\n" +
                 t.getRingkasanManfaatKegunaan();
  }
}

void beliBenihMisteri() {
  if (koin < hargaBenihMisteri) { notifikasi = "Koin belum cukup untuk membeli Benih Misteri (" + hargaBenihMisteri + " Koin)."; return; }
  String tipeTerungkap = undiTipeBenihMisteri();
  boolean bisaStack = (cariSlotBenihStack(tipeTerungkap) >= 0);
  if (!bisaStack && cariSlotTasKosong() < 0) {
    notifikasi = "Tas penuh (12/12 slot). Pindahkan hasil panen ke Gudang (100 slot) atau jual di Toko.";
    return;
  }
  koin -= hargaBenihMisteri;
  int slotTujuan = tambahBenihKeTasStack(tipeTerungkap, 1);
  slotTasDipilih = slotTujuan;
  catatanRiwayatAktif = "Hari ke-" + hariKe + ": Membeli Benih Misteri -> Benih " + tipeTerungkap + " di Tas Slot #" + (slotTujuan + 1) + " (x" + tasJumlah[slotTujuan] + ").";
  judulEdukasi = "Benih Misteri: Tipe " + tipeTerungkap;
  isiEdukasi = "Benih misteri terungkap sebagai Benih " + tipeTerungkap + " (jumlah tumpukan: x" + tasJumlah[slotTujuan] + " di Tas Slot #" + (slotTujuan + 1) + ").\n\n" +
               "Jenis tanaman spesifik beserta manfaat dan kegunaannya akan terungkap saat benih ditanam [1] pada petak kosong.";
  notifikasi = "Benih " + tipeTerungkap + " masuk ke Tas Slot #" + (slotTujuan + 1) + " (x" + tasJumlah[slotTujuan] + ").";
  simpanProgresSekarang();
}

void beliPupuk() {
  if (koin < hargaPupuk) { notifikasi = "Koin belum cukup untuk membeli Pupuk Organik (" + hargaPupuk + " Koin)."; return; }
  int slotKosong = cariSlotTasKosong();
  if (slotKosong < 0) { notifikasi = "Tas penuh (12/12 slot). Tidak ada slot kosong untuk Pupuk Organik baru."; return; }
  koin -= hargaPupuk;
  int slotPupuk = tambahPupukKeTas(100);
  slotTasDipilih = slotPupuk;
  notifikasi = "Pupuk Organik (100%, 5 kali pakai) masuk ke Tas Slot #" + (slotPupuk + 1) + " (-" + hargaPupuk + " Koin).";
  simpanProgresSekarang();
}

void pindahkanSlotTasKeGudang(int idxTas) {
  if (idxTas < 0 || idxTas >= JUMLAH_SLOT_TAS) return;
  if (tasJenis[idxTas] != TAS_PANEN || tasTanamanId[idxTas] < 0) {
    notifikasi = "Hanya hasil panen yang dapat disimpan ke Gudang (Benih dan Pupuk tetap berada di Tas).";
    return;
  }
  int idTan = tasTanamanId[idxTas];
  int slotTujuan = simpanKeGudangStack(idTan, 1);
  if (slotTujuan < 0) { notifikasi = "Gudang penuh (100/100 slot). Jual sebagian hasil panen di [T] Toko atau dari Gudang."; return; }
  kosongkanSlotTas(idxTas);
  slotGudangDipilih = slotTujuan;
  halamanGudang = slotTujuan / 20;
  Tanaman t = daftarTanaman.get(idTan);
  int jmlStack = gudangSlotJumlah[slotTujuan];
  catatanRiwayatAktif = "Hari ke-" + hariKe + ": Menyimpan " + t.nama + " ke Gudang Slot #" + (slotTujuan + 1) + " (x" + jmlStack + ").";
  perbaruiEdukasiDariSlotGudang(slotTujuan);
  notifikasi = t.nama + " disimpan ke Gudang Slot #" + (slotTujuan + 1) + " (x" + jmlStack + "). Kegunaan: " + t.kegunaanSehariHari;
  simpanProgresSekarang();
}

void pindahkanSemuaPanenTasKeGudang() {
  int dipindah = 0, tertahan = 0;
  for (int i = 0; i < JUMLAH_SLOT_TAS; i++) {
    if (tasJenis[i] == TAS_PANEN && tasTanamanId[i] >= 0) {
      int idTan = tasTanamanId[i];
      int slotTujuan = simpanKeGudangStack(idTan, 1);
      if (slotTujuan >= 0) { kosongkanSlotTas(i); slotGudangDipilih = slotTujuan; halamanGudang = slotTujuan / 20; dipindah++; }
      else { tertahan++; }
    }
  }
  if (dipindah == 0 && tertahan == 0) { notifikasi = "Tidak ada hasil panen di Tas untuk dipindahkan ke Gudang."; return; }
  if (tertahan > 0) notifikasi = dipindah + " hasil panen dipindahkan ke Gudang; " + tertahan + " tertahan (Gudang penuh 100/100 slot).";
  else notifikasi = "Seluruh " + dipindah + " hasil panen di Tas berhasil ditumpuk ke Gudang.";
  catatanRiwayatAktif = "Hari ke-" + hariKe + ": Memindahkan " + dipindah + " hasil panen Tas ke Gudang.";
  simpanProgresSekarang();
}

void pindahkanSatuDariGudangKeTas(int idxGudang) {
  if (idxGudang < 0 || idxGudang >= JUMLAH_SLOT_GUDANG) return;
  int idTan = gudangSlotItem[idxGudang];
  int jml = gudangSlotJumlah[idxGudang];
  if (idTan < 0 || idTan >= daftarTanaman.size() || jml <= 0) { notifikasi = "Slot Gudang #" + (idxGudang + 1) + " masih kosong."; return; }
  int slotTKosong = cariSlotTasKosong();
  if (slotTKosong < 0) { notifikasi = "Tas penuh (12/12 slot). Kosongkan 1 slot Tas terlebih dahulu."; return; }
  tambahPanenKeTasNonStack(idTan);
  gudangSlotJumlah[idxGudang]--;
  if (gudangSlotJumlah[idxGudang] <= 0) { gudangSlotItem[idxGudang] = -1; gudangSlotJumlah[idxGudang] = 0; }
  slotTasDipilih = slotTKosong;
  Tanaman t = daftarTanaman.get(idTan);
  catatanRiwayatAktif = "Hari ke-" + hariKe + ": Mengambil 1 " + t.nama + " dari Gudang #" + (idxGudang + 1) + " ke Tas #" + (slotTKosong + 1) + ".";
  perbaruiEdukasiDariSlotTas(slotTKosong);
  notifikasi = "1 " + t.nama + " dipindahkan ke Tas Slot #" + (slotTKosong + 1) + ". Manfaat: " + t.manfaatGizi;
  simpanProgresSekarang();
}

void jualSatuItemDariGudang(int idxGudang) {
  if (idxGudang < 0 || idxGudang >= JUMLAH_SLOT_GUDANG) return;
  int idTan = gudangSlotItem[idxGudang];
  int jml = gudangSlotJumlah[idxGudang];
  if (idTan < 0 || idTan >= daftarTanaman.size() || jml <= 0) { notifikasi = "Slot Gudang #" + (idxGudang + 1) + " masih kosong."; return; }
  Tanaman t = daftarTanaman.get(idTan);
  gudangSlotJumlah[idxGudang]--;
  if (gudangSlotJumlah[idxGudang] <= 0) { gudangSlotItem[idxGudang] = -1; gudangSlotJumlah[idxGudang] = 0; }
  koin += t.hargaJual;
  catatanRiwayatAktif = "Hari ke-" + hariKe + ": Menjual 1 " + t.nama + " dari Gudang #" + (idxGudang + 1) + " (+" + t.hargaJual + " Koin).";
  notifikasi = "1 " + t.nama + " terjual (+ " + t.hargaJual + " Koin). Kegunaan: " + t.kegunaanSehariHari;
  simpanProgresSekarang();
}

void jualPanenTasDanGudang() {
  int jmlTasPanen = jumlahPanenDiTas();
  int jmlGudangItem = totalItemDiGudang();
  int totalItem = jmlTasPanen + jmlGudangItem;
  if (totalItem == 0) { notifikasi = "Belum ada hasil panen di Tas maupun Gudang untuk dijual."; return; }
  int pendapatan = hitungNilaiTasPanen() + hitungNilaiGudang();
  for (int i = 0; i < JUMLAH_SLOT_TAS; i++) if (tasJenis[i] == TAS_PANEN) kosongkanSlotTas(i);
  for (int i = 0; i < JUMLAH_SLOT_GUDANG; i++) { gudangSlotItem[i] = -1; gudangSlotJumlah[i] = 0; }
  koin += pendapatan;
  catatanRiwayatAktif = "Hari ke-" + hariKe + ": Menjual " + totalItem + " hasil panen Tas & Gudang (+" + pendapatan + " Koin).";
  notifikasi = totalItem + " hasil panen terjual (+ " + pendapatan + " Koin).";
  simpanProgresSekarang();
}

void perluasLahan() {
  if (jumlahPetakAktif >= MAX_PETAK) { notifikasi = "Seluruh 9 petak lahan sudah terbuka."; return; }
  if (koin < hargaEkspansi) { notifikasi = "Koin belum cukup untuk membuka petak baru (" + hargaEkspansi + " Koin)."; return; }
  koin -= hargaEkspansi;
  lahan.get(jumlahPetakAktif).terbuka = true;
  jumlahPetakAktif++;
  hargaEkspansi += 25;
  catatanRiwayatAktif = "Hari ke-" + hariKe + ": Membuka petak lahan ke-" + jumlahPetakAktif + ".";
  notifikasi = "Petak lahan bertambah menjadi " + jumlahPetakAktif + "/" + MAX_PETAK + " petak aktif.";
  simpanProgresSekarang();
}

void keyPressed() {
  if (key == ESC) {
    key = 0;
    resetStatusDragTas();
    if (konfirmasiKeluarGame) { konfirmasiKeluarGame = false; waktuUpdateTerakhirMs = millis(); waktuTickTerakhirMs = millis(); }
    else if (konfirmasiTipe.length() > 0) { konfirmasiTipe = ""; konfirmasiTargetPetak = -1; waktuUpdateTerakhirMs = millis(); waktuTickTerakhirMs = millis(); }
    else if (pengaturanTerbuka) { pengaturanTerbuka = false; waktuUpdateTerakhirMs = millis(); waktuTickTerakhirMs = millis(); }
    else if (tokoTerbuka || tasTerbuka || gudangTerbuka) { tokoTerbuka = false; tasTerbuka = false; gudangTerbuka = false; waktuUpdateTerakhirMs = millis(); waktuTickTerakhirMs = millis(); }
    else { konfirmasiKeluarGame = true; }
    return;
  }

  if (konfirmasiKeluarGame) return;
  if (konfirmasiTipe.length() > 0) { if (key == ENTER || key == RETURN) jalankanKonfirmasiYa(); return; }

  if (gameState == 0) {
    if (key == TAB) { fokusInput = (fokusInput == 0) ? 1 : 0; return; }
    if (key == ENTER || key == RETURN) { if (akunManager.akunSudahAda(inputIdUser)) prosesMasukAkun(); else prosesBuatAkun(); return; }
    if (key == BACKSPACE) {
      if (fokusInput == 0 && inputIdUser.length() > 0) inputIdUser = inputIdUser.substring(0, inputIdUser.length() - 1);
      else if (fokusInput == 1 && inputPassword.length() > 0) inputPassword = inputPassword.substring(0, inputPassword.length() - 1);
      return;
    }
    if (key >= 32 && key <= 126) {
      if (fokusInput == 0 && inputIdUser.length() < 18) inputIdUser += key;
      else if (fokusInput == 1 && inputPassword.length() < 18) inputPassword += key;
    }
    return;
  }

  if (gameState == 1 && !pengaturanTerbuka && (key == ENTER || key == RETURN)) {
    waktuUpdateTerakhirMs = millis(); waktuTickTerakhirMs = millis(); gameState = 2;
    perbaruiEdukasiDariPetak(lahan.get(petakTerpilih));
  } else if (gameState == 2 && !pengaturanTerbuka) {
    if (key == '1') { alatAktif = 1; tokoTerbuka = false; tasTerbuka = false; gudangTerbuka = false; resetStatusDragTas(); }
    if (key == '2') { alatAktif = 2; tokoTerbuka = false; tasTerbuka = false; gudangTerbuka = false; resetStatusDragTas(); }
    if (key == '3') { alatAktif = 3; tokoTerbuka = false; tasTerbuka = false; gudangTerbuka = false; resetStatusDragTas(); }
    if (key == '4') { alatAktif = 4; tokoTerbuka = false; tasTerbuka = false; gudangTerbuka = false; resetStatusDragTas(); }
    if (key == '5') { alatAktif = 5; tokoTerbuka = false; tasTerbuka = false; gudangTerbuka = false; resetStatusDragTas(); }
    if (key == 't' || key == 'T') { tokoTerbuka = !tokoTerbuka; resetStatusDragTas(); if (tokoTerbuka) { tasTerbuka = false; gudangTerbuka = false; } }
    if (key == 'i' || key == 'I') { tasTerbuka = !tasTerbuka; resetStatusDragTas(); if (tasTerbuka) { tokoTerbuka = false; gudangTerbuka = false; perbaruiEdukasiDariSlotTas(slotTasDipilih); } }
    if (key == 'g' || key == 'G') { gudangTerbuka = !gudangTerbuka; resetStatusDragTas(); if (gudangTerbuka) { tokoTerbuka = false; tasTerbuka = false; perbaruiEdukasiDariSlotGudang(slotGudangDipilih); } }
  }
}

void exit() {
  simpanProgresSekarang();
  if (audioManager != null) {
    audioManager.hentikanSaatKeluarGame();
  }
  super.exit();
}
