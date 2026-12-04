// Petak.pde (v1.0.0)
class Petak {
  int id;
  int x, y, w, h;
  boolean terbuka;
  Tanaman tanaman = null;

  float air = 65.0;
  float nutrisi = 60.0;
  float kesehatan = 100.0;
  float progresTumbuh = 0.0;
  boolean adaHama = false;
  int fase = 0;

  Petak(int id, int x, int y, int w, int h, boolean terbuka) {
    this.id = id;
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
    this.terbuka = terbuka;
  }

  boolean kosong() { return terbuka && tanaman == null; }
  boolean siapPanen() { return terbuka && tanaman != null && fase == 2 && progresTumbuh >= 100.0; }
  boolean layu() { return terbuka && tanaman != null && fase == -1; }

  void tanam(Tanaman t) {
    if (t == null) return;
    tanaman = t;
    air = 65.0;
    nutrisi = 60.0;
    kesehatan = 100.0;
    progresTumbuh = 0.0;
    adaHama = false;
    fase = 0;
  }

  void siram() { if (tanaman != null && fase != -1) air = min(100.0, air + 35.0); }
  void beriPupuk() { if (tanaman != null && fase != -1) nutrisi = min(100.0, nutrisi + 45.0); }
  void basmiHama() { if (tanaman != null && fase != -1) { adaHama = false; kesehatan = min(100.0, kesehatan + 10.0); } }

  void reset() {
    tanaman = null;
    air = 65.0;
    nutrisi = 60.0;
    kesehatan = 100.0;
    progresTumbuh = 0.0;
    adaHama = false;
    fase = 0;
  }

  String getNamaFase() {
    if (tanaman == null) return "Kosong";
    if (fase == -1) return "Layu / Mati";
    if (fase == 0) return "Fase Benih";
    if (fase == 1) return "Fase Tunas";
    return progresTumbuh >= 100.0 ? "Siap Panen" : "Fase Dewasa";
  }

  String getStatusCepatKode() {
    if (!terbuka || tanaman == null) return "";
    if (fase == -1) return "LAYU";
    if (siapPanen()) return "PANEN";
    if (adaHama) return "HAMA!";
    if (air < 30.0) return "HAUS!";
    if (air > 80.0) return "BASAH!";
    if (nutrisi < 20.0) return "LAPAR!";
    return "";
  }

  color getStatusCepatWarna() {
    String kode = getStatusCepatKode();
    if (kode.equals("PANEN")) return color(42, 168, 74);
    if (kode.equals("HAMA!")) return color(222, 46, 46);
    if (kode.equals("LAYU")) return color(135, 62, 62);
    if (kode.equals("HAUS!") || kode.equals("BASAH!")) return color(36, 138, 212);
    if (kode.equals("LAPAR!")) return color(222, 134, 28);
    return color(60, 120, 70);
  }

  String getCatatanEdukasiKontekstual() {
    if (!terbuka) {
      return "Petak ini masih terkunci. Buka petak baru di [T] Toko untuk memperluas area budidaya, melakukan rotasi tanaman, dan meningkatkan hasil panen.";
    }
    if (tanaman == null) {
      return "Petak siap tanam. Pilih alat [1] Tanam untuk menanam benih dari Tas (tipe benih terlihat saat dibeli, sedangkan jenis tanaman spesifik terungkap saat ditanam).";
    }
    if (fase == -1) {
      return tanaman.nama + " mengalami layu akibat kondisi lingkungan yang kurang optimal atau serangan hama berkepanjangan. Gunakan [5] Panen untuk membersihkan petak sebelum menanam kembali.\n\n" +
             "Kegunaan Tanaman: " + tanaman.kegunaanSehariHari;
    }
    if (siapPanen()) {
      return tanaman.nama + " telah matang sempurna (100%) dan siap dipanen dengan [5] Panen agar masuk ke Tas (12 slot non-stacking panen).\n\n" +
             tanaman.getRingkasanManfaatKegunaan();
    }
    if (adaHama) {
      return "Hama terdeteksi pada " + tanaman.nama + " dan dapat menurunkan kesehatan tanaman bila dibiarkan. Segera gunakan [4] Basmi Hama.\n\n" +
             "Manfaat Gizi: " + tanaman.manfaatGizi + "\nKegunaan: " + tanaman.kegunaanSehariHari;
    }
    if (air < 30.0) {
      return "Kelembapan tanah rendah (<30%). " + tanaman.nama + " memerlukan penyiraman [2] agar penyerapan unsur hara dan fotosintesis berjalan baik.\n\n" +
             "Manfaat & Kegunaan: " + tanaman.manfaatGizi + " " + tanaman.kegunaanSehariHari;
    }
    if (air > 80.0) {
      return "Kelembapan tanah terlalu tinggi (>80%). Kelebihan air berisiko mengganggu pernapasan akar " + tanaman.nama + "; tunggu hingga tanah mengering sebelum menyiram lagi.\n\n" +
             "Kegunaan: " + tanaman.kegunaanSehariHari;
    }
    if (nutrisi < 20.0) {
      return "Kadar nutrisi tanah rendah (<20%). Berikan [3] Pupuk Organik dari Tas (100% = 5 kali pakai, berkurang 20% tiap pemakaian) untuk mendukung pertumbuhan.\n\n" +
             "Manfaat Gizi: " + tanaman.manfaatGizi;
    }
    return tanaman.getRingkasanManfaatKegunaan();
  }

  String updateTickPerawatan() {
    if (!terbuka || tanaman == null || fase == -1) return "";
    String pesanEvent = "";
    air = max(0.0, air - 2.2);
    nutrisi = max(0.0, nutrisi - 1.4);

    float peluangHama = 0.032;
    if (tanaman.tipeBenih.equals("Unggul")) peluangHama = 0.038;
    else if (tanaman.tipeBenih.equals("Langka")) peluangHama = 0.045;

    if (!adaHama && progresTumbuh < 100.0 && random(1.0) < peluangHama) {
      adaHama = true;
      pesanEvent = "Peringatan: Hama muncul pada " + tanaman.nama + " di Petak #" + (id + 1) + ". Gunakan [4] Basmi Hama.";
    }

    boolean airIdeal = (air >= 30.0 && air <= 80.0);
    boolean nutrisiCukup = (nutrisi >= 20.0);

    if (airIdeal && nutrisiCukup && !adaHama) {
      if (progresTumbuh < 100.0) progresTumbuh = min(100.0, progresTumbuh + tanaman.lajuTumbuhPerTick);
      if (kesehatan < 100.0) kesehatan = min(100.0, kesehatan + 1.5);
    } else {
      float penaltiKesehatan = 0.0;
      if (air < 30.0) penaltiKesehatan += 3.2;
      else if (air > 80.0) penaltiKesehatan += 2.6;
      if (!nutrisiCukup) penaltiKesehatan += 1.8;
      if (adaHama) penaltiKesehatan += 3.5;
      kesehatan = max(0.0, kesehatan - penaltiKesehatan);
      if (progresTumbuh < 100.0 && !adaHama && air > 15.0 && air < 90.0) {
        progresTumbuh = min(100.0, progresTumbuh + tanaman.lajuTumbuhPerTick * 0.25);
      }
    }

    if (kesehatan <= 0.0) {
      kesehatan = 0.0;
      fase = -1;
      adaHama = false;
      return tanaman.nama + " di Petak #" + (id + 1) + " layu. Bersihkan petak dengan [5] Panen.";
    }

    int faseSebelumnya = fase;
    if (progresTumbuh >= 80.0) fase = 2;
    else if (progresTumbuh >= 35.0) fase = 1;
    else fase = 0;

    if (fase == 2 && faseSebelumnya < 2 && progresTumbuh >= 100.0) {
      pesanEvent = tanaman.nama + " di Petak #" + (id + 1) + " siap dipanen! " + tanaman.kegunaanSehariHari;
    }
    return pesanEvent;
  }

  boolean diKlik(float vx, float vy) {
    return vx >= x && vx <= x + w && vy >= y && vy <= y + h;
  }

  void tampil(boolean dipilih) {
    noStroke();
    fill(30, 55, 30, 45);
    rect(x + 4, y + 6, w, h, 16);

    if (!terbuka) {
      stroke(dipilih ? color(255, 220, 90) : color(140, 155, 140));
      strokeWeight(dipilih ? 3 : 2);
      fill(215, 224, 212, 210);
      rect(x, y, w, h, 16);
      noStroke();
      if (pixelArt != null) {
        pixelArt.gambarUi2D("ui_lahan", x + w * 0.5, y + h * 0.30, 22);
      }
      fill(105, 118, 105);
      textAlign(CENTER, CENTER);
      textSize(13);
      text("Petak #" + (id + 1) + "\n[Terkunci] - Toko", x + w/2.0, y + h * 0.66);
      textAlign(LEFT, TOP);
      return;
    }

    stroke(dipilih ? color(255, 224, 96) : color(110, 74, 44));
    strokeWeight(dipilih ? 3.5 : 2);
    if (tanaman == null) fill(168, 118, 74);
    else if (fase == -1) fill(118, 98, 80);
    else if (air > 80) fill(86, 68, 52);
    else if (air >= 30) fill(118, 78, 45);
    else fill(176, 128, 78);
    rect(x, y, w, h, 16);

    noStroke();
    fill(0, 0, 0, 22);
    rect(x + 14, y + 38, w - 28, 7, 3);
    rect(x + 14, y + 66, w - 28, 7, 3);
    rect(x + 14, y + 94, w - 28, 7, 3);

    if (tanaman == null) {
      if (pixelArt != null) {
        pixelArt.gambarBenih2D("Umum", x + w * 0.5, y + h * 0.54, 28);
      }
      fill(245, 236, 224, 210);
      textSize(13);
      text("Petak #" + (id + 1) + " - Kosong", x + 14, y + 12);
      return;
    }

    gambarVisualTanaman();

    fill(255);
    textSize(12);
    if (fase == -1) {
      fill(255, 185, 185);
      text(tanaman.nama, x + 12, y + 8, w - 74, 20);
    } else {
      text(tanaman.nama + " (" + int(progresTumbuh) + "%)", x + 12, y + 8, w - 74, 20);
    }

    String kodeStatus = getStatusCepatKode();
    if (kodeStatus.length() > 0) {
      fill(getStatusCepatWarna());
      rect(x + w - 62, y + 7, 52, 19, 6);
      fill(255);
      textAlign(CENTER, CENTER);
      textSize(10.5);
      text(kodeStatus, x + w - 36, y + 16);
      textAlign(LEFT, TOP);
    }

    float barTotalW = w - 24;
    float subBarW = (barTotalW - 10) / 3.0;
    float barY = y + h - 16;

    color cAir = (air < 30 || air > 80) ? color(245, 95, 85) : color(64, 185, 245);
    color cNut = (nutrisi < 20) ? color(245, 95, 85) : color(245, 176, 54);
    color cKes = (kesehatan < 40) ? color(235, 68, 68) : color(76, 206, 98);

    gambarMiniBar(x + 12, barY, subBarW, 8, air / 100.0, cAir);
    gambarMiniBar(x + 12 + subBarW + 5, barY, subBarW, 8, nutrisi / 100.0, cNut);
    gambarMiniBar(x + 12 + (subBarW + 5) * 2, barY, subBarW, 8, kesehatan / 100.0, cKes);

    if (dipilih) {
      fill(22, 42, 28, 220);
      rect(x + 10, y + h - 38, w - 20, 18, 6);
      fill(245, 252, 245);
      textAlign(CENTER, CENTER);
      textSize(10.5);
      text("Air:" + int(air) + "%  Nutrisi:" + int(nutrisi) + "%  Kesehatan:" + int(kesehatan) + "%", x + w / 2.0, y + h - 29);
      textAlign(LEFT, TOP);
    }
  }

  void gambarMiniBar(float bx, float by, float bw, float bh, float rasio, color warnaIsi) {
    fill(32, 24, 16, 155);
    rect(bx, by, bw, bh, 3);
    fill(warnaIsi);
    rect(bx, by, bw * constrain(rasio, 0, 1), bh, 3);
  }

  void gambarVisualTanaman() {
    float cx = x + w * 0.5;
    float cy = y + h * 0.53;

    if (fase == -1) {
      if (pixelArt != null) {
        pixelArt.gambarItem2D("layu", cx, cy, 34);
      } else {
        stroke(115, 95, 65);
        strokeWeight(3.5);
        line(cx, cy + 14, cx + 13, cy - 2);
      }
      return;
    }

    if (fase == 0) {
      if (pixelArt != null) {
        pixelArt.gambarBenih2D(tanaman.tipeBenih, cx, cy, 26);
      }
    } else if (fase == 1) {
      if (pixelArt != null) {
        pixelArt.gambarBenih2D(tanaman.tipeBenih, cx - 10, cy + 4, 20);
        pixelArt.gambarTanaman2D(tanaman.id, cx + 6, cy - 2, 32);
      }
    } else {
      float uk = (progresTumbuh >= 100.0) ? 44 : 36;
      if (pixelArt != null) {
        pixelArt.gambarTanaman2D(tanaman.id, cx, cy - 2, uk);
      }
    }

    if (adaHama && pixelArt != null) {
      pixelArt.gambarItem2D("hama", cx + 22, cy - 12, 22);
    }
  }
}
