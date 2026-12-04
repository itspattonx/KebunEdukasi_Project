// UIManager.pde (v1.0.0)
class UIManager {
  PGraphics langitCache = null;
  int langitCacheBucket = -999;

  PGraphics medanCache = null;
  int medanCacheBucket = -999;

  float smoothMatahariX = 340.0;
  float smoothMatahariY = 136.0;
  float smoothMatahariAlpha = 0.0;
  boolean inisialisasiMatahariSmooth = false;

  float smoothBulanX = 340.0;
  float smoothBulanY = 128.0;
  float smoothBulanAlpha = 0.0;
  boolean inisialisasiBulanSmooth = false;

  int lastAnimMillis = -1;

  float smoothstep01(float x) {
    float t = constrain(x, 0.0, 1.0);
    return t * t * (3.0 - 2.0 * t);
  }

  float dampFactor(float dtSec, float lambda) {
    return 1.0 - exp(-lambda * max(0.0, dtSec));
  }

  void gambarBackground5Fase(float waktuSiklus) {
    float s = constrain(waktuSiklus, 0.0, 0.9999);
    int nowMs = millis();
    float dtSec = (lastAnimMillis < 0) ? 0.016 : constrain((nowMs - lastAnimMillis) / 1000.0, 0.0, 0.1);
    lastAnimMillis = nowMs;

    int skyBucket = int(s * 720.0);
    if (langitCache == null || langitCacheBucket != skyBucket) {
      if (langitCache == null) {
        langitCache = createGraphics(1280, 275);
      }
      langitCache.beginDraw();
      langitCache.noStroke();

      color langitAtas, langitBawah;
      if (s < 0.20) {
        float t = smoothstep01(map(s, 0.0, 0.20, 0.0, 1.0));
        langitAtas = lerpColor(color(116, 178, 236), color(124, 204, 250), t);
        langitBawah = lerpColor(color(250, 224, 180), color(220, 244, 255), t);
      } else if (s < 0.44) {
        langitAtas = color(124, 204, 250);
        langitBawah = color(220, 244, 255);
      } else if (s < 0.62) {
        float t = smoothstep01(map(s, 0.44, 0.62, 0.0, 1.0));
        langitAtas = lerpColor(color(124, 204, 250), color(72, 76, 138), t);
        langitBawah = lerpColor(color(220, 244, 255), color(248, 152, 92), t);
      } else if (s < 0.82) {
        float t = smoothstep01(map(s, 0.62, 0.82, 0.0, 1.0));
        langitAtas = lerpColor(color(72, 76, 138), color(26, 38, 76), t);
        langitBawah = lerpColor(color(248, 152, 92), color(52, 72, 122), t);
      } else {
        float t = smoothstep01(map(s, 0.82, 1.0, 0.0, 1.0));
        langitAtas = lerpColor(color(26, 38, 76), color(14, 20, 44), t);
        langitBawah = lerpColor(color(52, 72, 122), color(28, 38, 72), t);
      }

      for (int y = 0; y < 275; y++) {
        float ty = y / 274.0;
        langitCache.stroke(lerpColor(langitAtas, langitBawah, ty));
        langitCache.line(0, y, 1280, y);
      }
      langitCache.noStroke();

      if (s >= 0.56) {
        float starAlpha = smoothstep01(map(s, 0.56, 0.80, 0.0, 1.0)) * 235.0;
        if (starAlpha > 1.0) {
          langitCache.fill(255, 252, 224, starAlpha);
          langitCache.ellipse(380, 40, 5, 5);
          langitCache.ellipse(520, 70, 6, 6);
          langitCache.ellipse(680, 36, 5, 5);
          langitCache.ellipse(850, 62, 6, 6);
          langitCache.ellipse(1010, 38, 5, 5);
          langitCache.ellipse(1170, 68, 5, 5);
        }
      }

      langitCache.endDraw();
      langitCacheBucket = skyBucket;
    }

    image(langitCache, 0, 0);

    // Animasi Matahari yang halus (smooth) tanpa loncatan kaku
    float progMatahari = smoothstep01(constrain(s / 0.66, 0.0, 1.0));
    float targetSunX = lerp(340.0, 1210.0, progMatahari);
    float targetSunY = 148.0 - sin(progMatahari * PI) * 96.0;
    float targetSunAlpha = 1.0;
    if (s > 0.54) {
      targetSunAlpha = 1.0 - smoothstep01(map(s, 0.54, 0.68, 0.0, 1.0));
    } else if (s < 0.05) {
      targetSunAlpha = smoothstep01(map(s, 0.0, 0.05, 0.35, 1.0));
    }

    if (!inisialisasiMatahariSmooth) {
      smoothMatahariX = targetSunX;
      smoothMatahariY = targetSunY;
      smoothMatahariAlpha = targetSunAlpha;
      inisialisasiMatahariSmooth = true;
    } else {
      float kPos = dampFactor(dtSec, 14.0);
      float kAlp = dampFactor(dtSec, 8.0);
      smoothMatahariX = lerp(smoothMatahariX, targetSunX, kPos);
      smoothMatahariY = lerp(smoothMatahariY, targetSunY, kPos);
      smoothMatahariAlpha = lerp(smoothMatahariAlpha, targetSunAlpha, kAlp);
    }

    if (smoothMatahariAlpha > 0.01) {
      noStroke();
      float sunR = (s > 0.44) ? 255.0 : 255.0;
      float sunG = (s > 0.44) ? lerp(230.0, 152.0, smoothstep01(map(s, 0.44, 0.64, 0.0, 1.0))) : 230.0;
      float sunB = (s > 0.44) ? lerp(118.0, 68.0, smoothstep01(map(s, 0.44, 0.64, 0.0, 1.0))) : 118.0;
      fill(sunR, sunG, sunB, 68.0 * smoothMatahariAlpha);
      ellipse(smoothMatahariX, smoothMatahariY, 92, 92);
      fill(sunR, sunG, sunB, 242.0 * smoothMatahariAlpha);
      ellipse(smoothMatahariX, smoothMatahariY, 68, 68);
    }

    // Animasi Bulan yang halus (smooth) dengan transisi masuk/keluar tanpa patah
    float progBulan = smoothstep01(constrain((s - 0.56) / 0.44, 0.0, 1.0));
    float targetMoonX = lerp(340.0, 1210.0, progBulan);
    float targetMoonY = 140.0 - sin(progBulan * PI) * 82.0;
    float targetMoonAlpha = 0.0;
    if (s >= 0.56 && s <= 0.98) {
      float fadeIn = smoothstep01(map(s, 0.56, 0.68, 0.0, 1.0));
      float fadeOut = 1.0 - smoothstep01(map(s, 0.90, 0.98, 0.0, 1.0));
      targetMoonAlpha = min(fadeIn, fadeOut);
    }

    if (!inisialisasiBulanSmooth) {
      smoothBulanX = targetMoonX;
      smoothBulanY = targetMoonY;
      smoothBulanAlpha = targetMoonAlpha;
      inisialisasiBulanSmooth = true;
    } else {
      float kPosM = dampFactor(dtSec, 14.0);
      float kAlpM = dampFactor(dtSec, 8.0);
      smoothBulanX = lerp(smoothBulanX, targetMoonX, kPosM);
      smoothBulanY = lerp(smoothBulanY, targetMoonY, kPosM);
      smoothBulanAlpha = lerp(smoothBulanAlpha, targetMoonAlpha, kAlpM);
    }

    if (smoothBulanAlpha > 0.01) {
      noStroke();
      fill(210, 224, 255, 58.0 * smoothBulanAlpha);
      ellipse(smoothBulanX, smoothBulanY, 76, 76);
      fill(244, 246, 226, 242.0 * smoothBulanAlpha);
      ellipse(smoothBulanX, smoothBulanY, 56, 56);
      // Sabit halus selaras warna langit saat ini
      color sabitCol = getWarnaLangitSaatIni(s);
      fill(red(sabitCol), green(sabitCol), blue(sabitCol), 242.0 * smoothBulanAlpha);
      ellipse(smoothBulanX + 13, smoothBulanY - 6, 48, 48);
    }

    float drift = (s * 42.0) % 1280.0;
    float alphaAwan = (s >= 0.65) ? 75.0 : 210.0;
    gambarAwanSmooth((440.0 + drift * 0.45) % 1360.0 - 40.0, 88.0, 1.0, alphaAwan);
    gambarAwanSmooth((730.0 + drift * 0.35) % 1360.0 - 40.0, 72.0, 0.95, alphaAwan);
    gambarAwanSmooth((1020.0 + drift * 0.28) % 1360.0 - 40.0, 108.0, 0.85, alphaAwan);

    int terrainBucket = int(s * 240.0);
    if (medanCache == null || medanCacheBucket != terrainBucket) {
      if (medanCache == null) {
        medanCache = createGraphics(1280, 720);
      }
      medanCache.beginDraw();
      medanCache.clear();
      medanCache.noStroke();

      color warnaBukit1, warnaBukit2, warnaRumput;
      if (s < 0.20) {
        float t = smoothstep01(map(s, 0.0, 0.20, 0.0, 1.0));
        warnaBukit1 = lerpColor(color(118, 184, 110), color(130, 196, 118), t);
        warnaBukit2 = lerpColor(color(100, 168, 94), color(112, 180, 102), t);
        warnaRumput = lerpColor(color(138, 196, 116), color(150, 206, 124), t);
      } else if (s < 0.44) {
        warnaBukit1 = color(130, 196, 118);
        warnaBukit2 = color(112, 180, 102);
        warnaRumput = color(150, 206, 124);
      } else if (s < 0.62) {
        float t = smoothstep01(map(s, 0.44, 0.62, 0.0, 1.0));
        warnaBukit1 = lerpColor(color(130, 196, 118), color(86, 128, 84), t);
        warnaBukit2 = lerpColor(color(112, 180, 102), color(72, 110, 72), t);
        warnaRumput = lerpColor(color(150, 206, 124), color(98, 142, 88), t);
      } else if (s < 0.82) {
        float t = smoothstep01(map(s, 0.62, 0.82, 0.0, 1.0));
        warnaBukit1 = lerpColor(color(86, 128, 84), color(52, 86, 62), t);
        warnaBukit2 = lerpColor(color(72, 110, 72), color(42, 72, 52), t);
        warnaRumput = lerpColor(color(98, 142, 88), color(62, 98, 66), t);
      } else {
        float t = smoothstep01(map(s, 0.82, 1.0, 0.0, 1.0));
        warnaBukit1 = lerpColor(color(52, 86, 62), color(36, 62, 46), t);
        warnaBukit2 = lerpColor(color(42, 72, 52), color(30, 52, 38), t);
        warnaRumput = lerpColor(color(62, 98, 66), color(44, 72, 50), t);
      }

      medanCache.fill(warnaBukit1); medanCache.ellipse(300, 260, 820, 195);
      medanCache.fill(warnaBukit2); medanCache.ellipse(980, 265, 840, 205);
      medanCache.fill(warnaRumput); medanCache.rect(0, 220, 1280, 500);

      medanCache.fill(176, 128, 84);
      medanCache.rect(72, 172, 768, 9, 4);
      for (int px = 86; px <= 822; px += 46) medanCache.rect(px, 160, 11, 29, 3);

      medanCache.endDraw();
      medanCacheBucket = terrainBucket;
    }

    image(medanCache, 0, 0);
  }

  color getWarnaLangitSaatIni(float s) {
    if (s < 0.20) {
      float t = smoothstep01(map(s, 0.0, 0.20, 0.0, 1.0));
      return lerpColor(color(116, 178, 236), color(124, 204, 250), t);
    } else if (s < 0.44) {
      return color(124, 204, 250);
    } else if (s < 0.62) {
      float t = smoothstep01(map(s, 0.44, 0.62, 0.0, 1.0));
      return lerpColor(color(124, 204, 250), color(72, 76, 138), t);
    } else if (s < 0.82) {
      float t = smoothstep01(map(s, 0.62, 0.82, 0.0, 1.0));
      return lerpColor(color(72, 76, 138), color(26, 38, 76), t);
    } else {
      float t = smoothstep01(map(s, 0.82, 1.0, 0.0, 1.0));
      return lerpColor(color(26, 38, 76), color(14, 20, 44), t);
    }
  }

  void gambarAwanSmooth(float x, float y, float s, float alphaVal) {
    noStroke();
    fill(255, 255, 255, alphaVal);
    ellipse(x, y, 60 * s, 36 * s);
    ellipse(x + 28 * s, y - 7 * s, 52 * s, 38 * s);
    ellipse(x + 54 * s, y + 2 * s, 48 * s, 32 * s);
  }

  void gambarLabelVersiAwal(String versiStr) {
    int padW = 86, padH = 28;
    int vx = 1280 - padW - 22;
    int vy = 720 - padH - 20;
    noStroke();
    fill(22, 48, 30, 190);
    rect(vx, vy, padW, padH, 14);
    fill(238, 250, 240, 238);
    textAlign(CENTER, CENTER);
    textSize(13);
    text(versiStr, vx + padW / 2.0, vy + padH / 2.0 - 1);
    textAlign(LEFT, TOP);
  }

  void tampilModalKonfirmasiKeluarGame(boolean sudahLogin) {
    fill(12, 24, 16, 195); noStroke(); rect(0, 0, 1280, 720);
    int mw = 480, mh = 236, mx = (1280 - mw) / 2, my = (720 - mh) / 2;
    fill(255, 250, 238); stroke(214, 156, 72); strokeWeight(2.5); rect(mx, my, mw, mh, 20); noStroke();
    fill(42, 118, 62); rect(mx, my, mw, 48, 20, 20, 0, 0);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_keluar_akun", mx + 24, my + 24, 22);
    fill(255); textSize(17.5); text("Konfirmasi Keluar Game", mx + 44, my + 14);
    fill(48, 62, 50); textSize(14);
    text(sudahLogin ? "Apakah kamu yakin ingin keluar dari Kebun Edukasi?\nProgres budidaya akunmu akan disimpan otomatis sebelum keluar." : "Apakah kamu yakin ingin keluar dari Kebun Edukasi?", mx + 24, my + 66, mw - 48, 76);

    fill(54, 156, 82); rect(mx + 24, my + 162, 206, 46, 12);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_ya", mx + 52, my + 185, 20);
    fill(255); textAlign(CENTER, CENTER); textSize(14.5); text("Tetap di Game", mx + 138, my + 185);
    fill(214, 72, 62); rect(mx + 250, my + 162, 206, 46, 12);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_keluar_akun", mx + 286, my + 185, 20);
    fill(255); text("Keluar", mx + 362, my + 185); textAlign(LEFT, TOP);
  }

  boolean klikKonfirmasiKeluarGameTetap(float vx, float vy) {
    int mx = (1280 - 480) / 2, my = (720 - 236) / 2;
    return vx >= mx + 24 && vx <= mx + 230 && vy >= my + 162 && vy <= my + 208;
  }

  boolean klikKonfirmasiKeluarGameYa(float vx, float vy) {
    int mx = (1280 - 480) / 2, my = (720 - 236) / 2;
    return vx >= mx + 250 && vx <= mx + 456 && vy >= my + 162 && vy <= my + 208;
  }

  void tampilModalKonfirmasi(String judul, String pesan, String labelYa) {
    fill(15, 28, 18, 185); noStroke(); rect(0, 0, 1280, 720);
    int mw = 460, mh = 226, mx = (1280 - mw) / 2, my = (720 - mh) / 2;
    fill(255, 250, 238); stroke(214, 156, 72); strokeWeight(2.5); rect(mx, my, mw, mh, 18); noStroke();
    fill(198, 92, 46); rect(mx, my, mw, 46, 18, 18, 0, 0);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_pengaturan", mx + 22, my + 23, 20);
    fill(255); textSize(17); text(judul, mx + 40, my + 13);
    fill(54, 66, 56); textSize(13.5); text(pesan, mx + 24, my + 64, mw - 48, 76);

    fill(218, 224, 218); rect(mx + 24, my + 156, 196, 44, 11);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_batal", mx + 64, my + 178, 18);
    fill(48, 58, 50); textAlign(CENTER, CENTER); textSize(14); text("Batal", mx + 132, my + 178);
    fill(214, 72, 62); rect(mx + 240, my + 156, 196, 44, 11);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_ya", mx + 266, my + 178, 18);
    fill(255); text(labelYa, mx + 346, my + 178); textAlign(LEFT, TOP);
  }

  boolean klikKonfirmasiBatal(float vx, float vy) {
    int bx = (1280 - 460) / 2 + 24, by = (720 - 226) / 2 + 156;
    return vx >= bx && vx <= bx + 196 && vy >= by && vy <= by + 44;
  }

  boolean klikKonfirmasiYa(float vx, float vy) {
    int bx = (1280 - 460) / 2 + 240, by = (720 - 226) / 2 + 156;
    return vx >= bx && vx <= bx + 196 && vy >= by && vy <= by + 44;
  }

  void tampilLayarAkun(int fokusInput, String inputIdUser, String inputPassword, String pesanAkun) {
    textAlign(CENTER, CENTER);
    fill(32, 76, 42, 60); textSize(48); text("KEBUN EDUKASI", 643, 83);
    fill(255); stroke(36, 98, 48); textSize(48); text("KEBUN EDUKASI", 640, 80);
    fill(38, 92, 48); textSize(16.5); text("Buat Akun atau Masuk untuk Memulai Budidaya & Edukasi Kebun", 640, 126);
    textAlign(LEFT, TOP);

    int cardW = 480, cardH = 350, cardX = (1280 - cardW) / 2, cardY = 172;
    noStroke(); fill(28, 52, 34, 48); rect(cardX + 4, cardY + 6, cardW, cardH, 22);
    fill(252, 244, 220, 248); stroke(214, 168, 92); strokeWeight(2.5); rect(cardX, cardY, cardW, cardH, 22); noStroke();

    if (pixelArt != null) pixelArt.gambarUi2D("ui_akun", cardX + 42, cardY + 33, 22);
    fill(92, 66, 36); textSize(21); text("Akun Pemain", cardX + 62, cardY + 22);
    fill(112, 82, 46); textSize(13); text("ID User", cardX + 32, cardY + 62);

    stroke(fokusInput == 0 ? color(52, 168, 82) : color(214, 188, 140)); strokeWeight(2); fill(255, 252, 240);
    rect(cardX + 32, cardY + 82, cardW - 64, 44, 12); noStroke();
    fill(inputIdUser.length() > 0 ? color(58, 44, 28) : color(158, 142, 118)); textSize(15);
    text(inputIdUser.length() > 0 ? inputIdUser : "Ketik ID User (minimal 3 karakter)...", cardX + 46, cardY + 95);

    fill(112, 82, 46); textSize(13); text("Password", cardX + 32, cardY + 140);
    stroke(fokusInput == 1 ? color(52, 168, 82) : color(214, 188, 140)); strokeWeight(2); fill(255, 252, 240);
    rect(cardX + 32, cardY + 160, cardW - 64, 44, 12); noStroke();

    String masked = "";
    for (int i = 0; i < inputPassword.length(); i++) masked += "*";
    fill(masked.length() > 0 ? color(58, 44, 28) : color(158, 142, 118)); textSize(15);
    text(masked.length() > 0 ? masked : "Ketik Password (minimal 3 karakter)...", cardX + 46, cardY + 173);

    fill(110, 78, 42); textSize(13.5); text(pesanAkun, cardX + 32, cardY + 218, cardW - 64, 40);

    fill(242, 152, 44); rect(cardX + 32, cardY + 272, 198, 48, 13);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_akun", cardX + 66, cardY + 296, 20);
    fill(255); textAlign(CENTER, CENTER); textSize(15.5); text("Buat Akun", cardX + 140, cardY + 296);

    fill(44, 174, 88); rect(cardX + 250, cardY + 272, 198, 48, 13);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_ya", cardX + 290, cardY + 296, 20);
    fill(255); text("Masuk", cardX + 358, cardY + 296); textAlign(LEFT, TOP);
  }

  boolean klikFieldIdUser(float vx, float vy) { return vx >= 432 && vx <= 848 && vy >= 254 && vy <= 298; }
  boolean klikFieldPassword(float vx, float vy) { return vx >= 432 && vx <= 848 && vy >= 332 && vy <= 376; }
  boolean klikTombolBuatAkun(float vx, float vy) { return vx >= 432 && vx <= 630 && vy >= 444 && vy <= 492; }
  boolean klikTombolMasukAkun(float vx, float vy) { return vx >= 650 && vx <= 848 && vy >= 444 && vy <= 492; }

  void gambarTombolPengaturanKananAtas() {
    int setW = 152, setH = 42, setX = 1280 - setW - 26, setY = 22;
    noStroke(); fill(20, 42, 26, 55); rect(setX + 2, setY + 3, setW, setH, 21);
    fill(255, 250, 235, 242); stroke(180, 198, 176); strokeWeight(1.5); rect(setX, setY, setW, setH, 21); noStroke();
    if (pixelArt != null) pixelArt.gambarUi2D("ui_pengaturan", setX + 24, setY + setH / 2.0, 20);
    fill(38, 68, 44); textAlign(CENTER, CENTER); textSize(14); text("Pengaturan", setX + setW / 2.0 + 10, setY + setH / 2.0 - 1); textAlign(LEFT, TOP);
  }

  boolean klikTombolPengaturanStart(float vx, float vy) {
    int setX = 1280 - 152 - 26, setY = 22;
    return vx >= setX && vx <= setX + 152 && vy >= setY && vy <= setY + 42;
  }

  boolean klikTombolPengaturanGameplay(float vx, float vy) {
    int setX = 1280 - 152 - 26, setY = 22;
    return vx >= setX && vx <= setX + 152 && vy >= setY && vy <= setY + 42;
  }

  void tampilStartScreen(String idUserAktif, int hariKeVal, int koinVal) {
    noStroke(); fill(32, 62, 40, 228); rect(26, 22, 340, 42, 21);
    if (pixelArt != null) {
      pixelArt.gambarUi2D("ui_akun", 44, 43, 18);
      pixelArt.gambarItem2D("koin", 268, 43, 18);
    }
    fill(255); textSize(13.5); text("Profil: " + idUserAktif + " | Hari " + hariKeVal + " | " + koinVal + " Koin", 58, 35);

    gambarTombolPengaturanKananAtas();

    textAlign(CENTER, CENTER);
    fill(32, 76, 42, 60); textSize(56); text("KEBUN EDUKASI", 643, 243);
    fill(255); stroke(36, 98, 48); textSize(56); text("KEBUN EDUKASI", 640, 240);
    fill(38, 92, 48); textSize(19); text("Simulasi Budidaya, Manfaat Tanaman & Edukasi Pertanian", 640, 296);

    // Tombol "Mulai" dipertahankan bersih sesuai desain awalnya tanpa penambahan simbol
    int btnW = 280, btnH = 72, btnX = (1280 - btnW) / 2, btnY = 374;
    noStroke(); fill(28, 72, 38, 70); rect(btnX + 4, btnY + 6, btnW, btnH, 20);
    fill(46, 168, 78); stroke(255, 250, 235); strokeWeight(3); rect(btnX, btnY, btnW, btnH, 20); noStroke();
    fill(255); textSize(27); text("Mulai", 640, btnY + btnH / 2.0 - 2); textAlign(LEFT, TOP);
  }

  boolean klikTombolMulai(float vx, float vy) {
    int btnX = (1280 - 280) / 2, btnY = 374;
    return vx >= btnX && vx <= btnX + 280 && vy >= btnY && vy <= btnY + 72;
  }

  void tampilModalPengaturanTerpisah(int tabAktif, boolean sudahLogin, String idUserAktif, String riwayatStr, AudioManager aud) {
    fill(15, 28, 18, 180); noStroke(); rect(0, 0, 1280, 720);
    int mw = 540, mh = 420, mx = (1280 - mw) / 2, my = (720 - mh) / 2;

    fill(255, 250, 238); stroke(204, 172, 112); strokeWeight(2.5); rect(mx, my, mw, mh, 20); noStroke();
    fill(38, 118, 58); rect(mx, my, mw, 52, 20, 20, 0, 0);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_pengaturan", mx + 26, my + 26, 22);
    fill(255); textSize(19); text("PENGATURAN", mx + 44, my + 16);

    fill(220, 72, 68); rect(mx + mw - 50, my + 10, 34, 32, 8);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_tutup", mx + mw - 33, my + 26, 18);

    int tabW = 240, tabH = 38, tabY = my + 66, tab1X = mx + 26, tab2X = mx + 274;
    fill(tabAktif == 0 ? color(46, 156, 76) : color(226, 232, 224));
    rect(tab1X, tabY, tabW, tabH, 10);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_akun", tab1X + 86, tabY + tabH / 2.0, 18);
    fill(tabAktif == 0 ? color(255) : color(52, 68, 56));
    textAlign(CENTER, CENTER); textSize(14.5); text("Akun", tab1X + tabW / 2.0 + 10, tabY + tabH / 2.0 - 1);

    fill(tabAktif == 1 ? color(56, 126, 198) : color(226, 232, 224));
    rect(tab2X, tabY, tabW, tabH, 10);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_musik", tab2X + 82, tabY + tabH / 2.0, 18);
    fill(tabAktif == 1 ? color(255) : color(52, 68, 56));
    text("Musik", tab2X + tabW / 2.0 + 10, tabY + tabH / 2.0 - 1);
    textAlign(LEFT, TOP);

    if (tabAktif == 0) {
      fill(245, 240, 226); stroke(218, 202, 172); strokeWeight(1); rect(mx + 26, my + 116, mw - 52, 86, 12); noStroke();
      fill(42, 64, 46); textSize(14.5);
      text("Status Profil: " + (sudahLogin && idUserAktif.length() > 0 ? idUserAktif + " (Aktif)" : "Belum Masuk Akun"), mx + 40, my + 126);
      fill(85, 95, 85); textSize(12);
      text("Riwayat: " + riwayatStr, mx + 40, my + 152, mw - 80, 42);

      if (sudahLogin) {
        fill(242, 152, 44); rect(mx + 26, my + 216, mw - 52, 46, 12);
        if (pixelArt != null) pixelArt.gambarUi2D("ui_ganti_akun", mx + 206, my + 239, 20);
        fill(255); textAlign(CENTER, CENTER); textSize(15); text("Ganti Akun", mx + mw / 2.0 + 12, my + 239);

        fill(214, 72, 66); rect(mx + 26, my + 272, mw - 52, 46, 12);
        if (pixelArt != null) pixelArt.gambarUi2D("ui_keluar_akun", mx + 202, my + 295, 20);
        fill(255); text("Keluar Akun", mx + mw / 2.0 + 12, my + 295); textAlign(LEFT, TOP);
      } else {
        fill(44, 174, 88); rect(mx + 26, my + 216, mw - 52, 50, 12);
        if (pixelArt != null) pixelArt.gambarUi2D("ui_akun", mx + 144, my + 241, 20);
        fill(255); textAlign(CENTER, CENTER); textSize(15); text("Buka Layar Buat / Masuk Akun", mx + mw / 2.0 + 12, my + 241); textAlign(LEFT, TOP);
      }
    } else {
      boolean mAktif = (aud != null) ? aud.musikAktif : true;
      float vol = (aud != null) ? aud.volumeMusik : 0.65;
      boolean sfxAktif = (aud != null) ? aud.efekSuaraAktif : true;

      fill(242, 248, 255); stroke(194, 214, 236); strokeWeight(1); rect(mx + 26, my + 116, mw - 52, 58, 12); noStroke();
      if (pixelArt != null) pixelArt.gambarUi2D("ui_musik", mx + 52, my + 136, 18);
      fill(38, 66, 92); textSize(14); text("Musik Latar Kebun", mx + 66, my + 126);
      fill(95, 110, 124); textSize(12); text(aud != null ? aud.getStatusRingkas() : "Musik Latar Aktif", mx + 42, my + 147);

      fill(mAktif ? color(46, 162, 82) : color(152, 160, 168));
      rect(mx + mw - 148, my + 126, 108, 38, 10);
      fill(255); textAlign(CENTER, CENTER); textSize(13.5); text(mAktif ? "Nyala" : "Mati", mx + mw - 94, my + 145); textAlign(LEFT, TOP);

      fill(252, 248, 238); stroke(218, 202, 172); strokeWeight(1); rect(mx + 26, my + 184, mw - 52, 74, 12); noStroke();
      fill(58, 48, 34); textSize(14); text("Volume Musik: " + int(vol * 100) + "%", mx + 42, my + 194);

      fill(218, 224, 230); rect(mx + 42, my + 222, 34, 26, 7);
      if (pixelArt != null) pixelArt.gambarUi2D("ui_vol_down", mx + 59, my + 235, 18);

      int barX = mx + 86, barY = my + 227, barW = 312, barH = 16;
      fill(215, 222, 228); rect(barX, barY, barW, barH, 8);
      fill(mAktif ? color(66, 146, 220) : color(155, 162, 170));
      rect(barX, barY, barW * constrain(vol, 0.0, 1.0), barH, 8);

      fill(218, 224, 230); rect(mx + 408, my + 222, 34, 26, 7);
      if (pixelArt != null) pixelArt.gambarUi2D("ui_vol_up", mx + 425, my + 235, 18);

      fill(245, 248, 245); stroke(204, 214, 204); strokeWeight(1); rect(mx + 26, my + 268, mw - 52, 50, 12); noStroke();
      if (pixelArt != null) pixelArt.gambarUi2D("ui_suara", mx + 52, my + 293, 18);
      fill(42, 64, 46); textSize(13.5); text("Efek Suara Interaksi", mx + 66, my + 285);

      fill(sfxAktif ? color(56, 142, 206) : color(152, 160, 168));
      rect(mx + mw - 148, my + 274, 108, 38, 10);
      fill(255); textAlign(CENTER, CENTER); textSize(13.5); text(sfxAktif ? "Nyala" : "Mati", mx + mw - 94, my + 293); textAlign(LEFT, TOP);
    }

    fill(226, 232, 226); rect(mx + 26, my + 344, mw - 52, 46, 12);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_prev", mx + 222, my + 367, 18);
    fill(45, 58, 48); textAlign(CENTER, CENTER); textSize(14.5); text("Kembali", mx + mw / 2.0 + 10, my + 367); textAlign(LEFT, TOP);
  }

  boolean klikTutupPengaturanTerpisah(float vx, float vy) {
    int mx = (1280 - 540) / 2, my = (720 - 420) / 2;
    return (vx >= mx + 490 && vx <= mx + 524 && vy >= my + 10 && vy <= my + 42) ||
           (vx >= mx + 26 && vx <= mx + 514 && vy >= my + 344 && vy <= my + 390);
  }

  boolean klikTabAkunPengaturan(float vx, float vy) {
    int mx = (1280 - 540) / 2, my = (720 - 420) / 2;
    return vx >= mx + 26 && vx <= mx + 266 && vy >= my + 66 && vy <= my + 104;
  }

  boolean klikTabMusikPengaturan(float vx, float vy) {
    int mx = (1280 - 540) / 2, my = (720 - 420) / 2;
    return vx >= mx + 274 && vx <= mx + 514 && vy >= my + 66 && vy <= my + 104;
  }

  boolean klikGantiAkunPengaturan(float vx, float vy) {
    int mx = (1280 - 540) / 2, my = (720 - 420) / 2;
    return vx >= mx + 26 && vx <= mx + 514 && vy >= my + 216 && vy <= my + 262;
  }

  boolean klikKeluarAkunPengaturan(float vx, float vy) {
    int mx = (1280 - 540) / 2, my = (720 - 420) / 2;
    return vx >= mx + 26 && vx <= mx + 514 && vy >= my + 272 && vy <= my + 318;
  }

  boolean klikKeLayarAkunDariPengaturan(float vx, float vy) {
    int mx = (1280 - 540) / 2, my = (720 - 420) / 2;
    return vx >= mx + 26 && vx <= mx + 514 && vy >= my + 216 && vy <= my + 266;
  }

  boolean klikToggleMusikPengaturan(float vx, float vy) {
    int mx = (1280 - 540) / 2, my = (720 - 420) / 2;
    return vx >= mx + 392 && vx <= mx + 500 && vy >= my + 126 && vy <= my + 164;
  }

  boolean klikVolumeTurunPengaturan(float vx, float vy) {
    int mx = (1280 - 540) / 2, my = (720 - 420) / 2;
    return vx >= mx + 42 && vx <= mx + 76 && vy >= my + 222 && vy <= my + 248;
  }

  boolean klikVolumeNaikPengaturan(float vx, float vy) {
    int mx = (1280 - 540) / 2, my = (720 - 420) / 2;
    return vx >= mx + 408 && vx <= mx + 442 && vy >= my + 222 && vy <= my + 248;
  }

  float getVolumeBarKlikPengaturan(float vx, float vy) {
    int mx = (1280 - 540) / 2, my = (720 - 420) / 2;
    int barX = mx + 86, barY = my + 227, barW = 312, barH = 16;
    if (vx >= barX && vx <= barX + barW && vy >= barY - 6 && vy <= barY + barH + 6) {
      return constrain((vx - barX) / float(barW), 0.0, 1.0);
    }
    return -1.0;
  }

  boolean klikToggleEfekSuaraPengaturan(float vx, float vy) {
    int mx = (1280 - 540) / 2, my = (720 - 420) / 2;
    return vx >= mx + 392 && vx <= mx + 500 && vy >= my + 274 && vy <= my + 312;
  }

  void gambarHudMinimalisKiriAtas(int hariKeVal, float siklusVal, String labelWaktu, int koinVal, int petakAktif, int maxPetak) {
    int hudX = 28, hudY = 16, hudW = 300, hudH = 76;
    noStroke(); fill(18, 36, 22, 55); rect(hudX + 3, hudY + 4, hudW, hudH, 38);
    fill(32, 62, 40, 238); stroke(255, 255, 255, 45); strokeWeight(1.5); rect(hudX, hudY, hudW, hudH, 38); noStroke();

    float cx = hudX + 40, cy = hudY + hudH / 2.0, dia = 60;
    fill(22, 44, 28); ellipse(cx, cy, dia, dia);
    noFill(); strokeWeight(4.5);
    stroke(siklusVal >= 0.62 ? color(132, 168, 255) : color(248, 202, 68));
    arc(cx, cy, dia - 6, dia - 6, -HALF_PI, -HALF_PI + TWO_PI * siklusVal); noStroke();

    textAlign(CENTER, CENTER);
    fill(200, 228, 204); textSize(10); text("HARI", cx, cy - 13);
    fill(255); textSize(21); text(str(hariKeVal), cx, cy + 5);
    textAlign(LEFT, TOP);

    int kananX = hudX + 82;
    if (pixelArt != null) {
      pixelArt.gambarItem2D("koin", kananX + 8, hudY + 21, 18);
      pixelArt.gambarUi2D("ui_lahan", kananX + 8, hudY + 54, 18);
    }
    fill(255); textSize(15); text(koinVal + " Koin", kananX + 22, hudY + 13);

    stroke(255, 255, 255, 35); strokeWeight(1); line(kananX, hudY + 38, hudX + hudW - 18, hudY + 38); noStroke();
    fill(230, 245, 234); textSize(13.5); text("Lahan " + petakAktif + "/" + maxPetak + " - " + labelWaktu, kananX + 22, hudY + 46);
  }

  void gambarIndikatorPupukLuarTas(int x, int y, int w, int h, int jmlPupuk, int persenAktif) {
    noStroke(); fill(255, 252, 240, 238); stroke(188, 162, 106); strokeWeight(1.5); rect(x, y, w, h, 12); noStroke();
    if (pixelArt != null) {
      pixelArt.gambarItem2D("pupuk", x + 17, y + h * 0.5, 20);
    }
    fill(54, 44, 28); textSize(12.5);
    if (jmlPupuk > 0) {
      int sisaPakai = max(1, persenAktif / 20);
      text("Pupuk Organik: " + jmlPupuk + " item (" + persenAktif + "% / sisa " + sisaPakai + "x pakai)", x + 32, y + 7);
    } else {
      text("Pupuk Organik: 0 (Habis)", x + 32, y + 7);
    }
  }

  void tampilGameplay(
    int hariKeVal, float siklusVal, String labelWaktu, int koinVal,
    int jmlPupukItem, int persenPupukAktif, int totalBenihUnit, int panenTasVal,
    int tasSlotTerpakai, int tasKapasitas, int gudangSlotTerpakai, int gudangKapasitas,
    int petakAktif, int maxPetak, int alatAktifVal, int petakDipilihIdx, Petak petakDipantau,
    ArrayList<Petak> lahanList, String judulEdu, String isiEdu, String notif
  ) {
    gambarHudMinimalisKiriAtas(hariKeVal, siklusVal, labelWaktu, koinVal, petakAktif, maxPetak);
    gambarTombolPengaturanKananAtas();

    int notifX = 342, notifY = 16, notifW = 500;
    fill(255, 255, 255, 234); noStroke(); rect(notifX, notifY, notifW, 44, 13);
    fill(42, 72, 48); textLeading(14.5); textSize(12); text(notif, notifX + 12, notifY + 7, notifW - 24, 32);

    gambarIndikatorPupukLuarTas(notifX, 65, notifW, 28, jmlPupukItem, persenPupukAktif);

    fill(222, 194, 154, 215); rect(72, 178, 768, 468, 22);
    for (Petak p : lahanList) p.tampil(p.id == petakDipilihIdx);

    int ex = 868, ey = 78, ew = 384, eh = 568;
    fill(255, 255, 255, 246); stroke(195, 220, 190); strokeWeight(2); rect(ex, ey, ew, eh, 22); noStroke();
    fill(44, 132, 64); rect(ex, ey, ew, 46, 22, 22, 0, 0);
    fill(255); textSize(17.5); text("Ensiklopedia Mini", ex + 20, ey + 13);

    int gbW = 126, gbH = 28, gbX = ex + ew - gbW - 18, gbY = ey + 56;
    fill(142, 98, 44); rect(gbX, gbY, gbW, gbH, 8);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_gudang", gbX + 14, gbY + gbH / 2.0, 16);
    fill(255); textAlign(CENTER, CENTER); textSize(11.5);
    text("Gudang (" + gudangSlotTerpakai + "/" + gudangKapasitas + ")", gbX + gbW / 2.0 + 8, gbY + gbH / 2.0 - 1);
    textAlign(LEFT, TOP);

    fill(35, 85, 45); textSize(14); text(judulEdu, ex + 20, ey + 58, ew - gbW - 44, 26);
    fill(62, 76, 65); textLeading(16.0); textSize(12); text(isiEdu, ex + 20, ey + 90, ew - 40, 180);
    textLeading(14.0);

    gambarMonitorPetakDiPanelKanan(ex + 20, ey + 278, ew - 40, eh - 296, petakDipantau);
    gambarBarTombolBawah(alatAktifVal, totalBenihUnit, jmlPupukItem, panenTasVal, tasSlotTerpakai, tasKapasitas);
  }

  boolean klikTombolBukaGudangPanel(float vx, float vy) {
    int ex = 868, ey = 78, ew = 384, gbW = 126, gbX = ex + ew - gbW - 18, gbY = ey + 56;
    return vx >= gbX && vx <= gbX + gbW && vy >= gbY && vy <= gbY + 28;
  }

  void gambarMonitorPetakDiPanelKanan(int x, int y, int w, int h, Petak pt) {
    fill(244, 249, 244); stroke(198, 222, 198); strokeWeight(1.5); rect(x, y, w, h, 16); noStroke();
    fill(36, 88, 46); textSize(14.5); text("Status Petak #" + (pt.id + 1), x + 16, y + 12);

    if (!pt.terbuka) { fill(110); textSize(12.5); text("Petak masih terkunci.\nBuka melalui [T] Toko.", x + 16, y + 40); return; }
    if (pt.tanaman == null) { fill(105); textSize(12.5); text("Tanah kosong.\nGunakan [1] Tanam untuk menanam benih dan mengungkap tanaman.", x + 16, y + 40, w - 32, 68); return; }

    if (pixelArt != null) pixelArt.gambarTanaman2D(pt.tanaman.id, x + 26, y + 44, 20);
    fill(45); textSize(13); text(pt.tanaman.nama + " (Benih " + pt.tanaman.tipeBenih + ") - " + pt.getNamaFase(), x + 40, y + 34, w - 56, 22);

    if (pt.layu()) {
      fill(205, 52, 52); textLeading(15.5); textSize(12.5);
      text("Tanaman layu.\nGunakan [5] Panen untuk membersihkan petak.\nKegunaan: " + pt.tanaman.kegunaanSehariHari, x + 16, y + 58, w - 32, 110);
      textLeading(14.0);
      return;
    }

    if (pt.adaHama) {
      fill(218, 48, 48); rect(x + 16, y + 56, w - 32, 22, 7);
      if (pixelArt != null) pixelArt.gambarUi2D("ui_hama", x + 28, y + 67, 15);
      fill(255); textAlign(CENTER, CENTER); textSize(11.5); text("ADA HAMA! Gunakan [4] Basmi Hama", x + w / 2.0 + 6, y + 67); textAlign(LEFT, TOP);
    } else {
      String infoIdeal = "Kondisi seimbang; pertumbuhan berlangsung aktif.";
      color warnaInfo = color(42, 134, 62);
      if (pt.air < 30) { infoIdeal = "Tanah kurang air (<30%). Gunakan [2] Siram."; warnaInfo = color(196, 98, 24); }
      else if (pt.air > 80) { infoIdeal = "Air berlebih (>80%). Tunggu tanah mengering."; warnaInfo = color(196, 98, 24); }
      else if (pt.nutrisi < 20) { infoIdeal = "Nutrisi rendah (<20%). Beri [3] Pupuk Organik."; warnaInfo = color(196, 98, 24); }
      fill(warnaInfo); textSize(12); text(infoIdeal, x + 16, y + 58, w - 32, 24);
    }

    int rowY = y + 86;
    color warnaAir = (pt.air < 30 || pt.air > 80) ? color(235, 82, 74) : color(56, 178, 238);
    color warnaNutrisi = (pt.nutrisi < 20) ? color(235, 82, 74) : color(242, 168, 44);
    color warnaKesehatan = (pt.kesehatan < 40) ? color(235, 68, 68) : color(64, 192, 86);

    gambarBarStatusDetail(x + 16, rowY, w - 32, "Air (Ideal 30-80%)", pt.air, warnaAir);
    gambarBarStatusDetail(x + 16, rowY + 38, w - 32, "Nutrisi (Ideal >=20%)", pt.nutrisi, warnaNutrisi);
    gambarBarStatusDetail(x + 16, rowY + 76, w - 32, "Kesehatan Tanaman", pt.kesehatan, warnaKesehatan);
    gambarBarStatusDetail(x + 16, rowY + 114, w - 32, "Progres Tumbuh", pt.progresTumbuh, color(82, 152, 232));
  }

  void gambarBarStatusDetail(int x, int y, int w, String label, float nilai, color warna) {
    fill(65); textSize(11.5); text(label, x, y);
    textAlign(RIGHT, TOP); text(int(nilai) + "%", x + w, y); textAlign(LEFT, TOP);
    fill(222, 230, 222); rect(x, y + 16, w, 10, 5);
    fill(warna); rect(x, y + 16, w * constrain(nilai / 100.0, 0, 1), 10, 5);
  }

  int getTombolBawahX(int idx) { return 40 + idx * 174; }
  int getTombolBawahW() { return 160; }
  int getTombolBawahY() { return 660; }
  int getTombolBawahH() { return 44; }

  void gambarBarTombolBawah(int alatAktifVal, int jmlBenih, int pupukVal, int panenTasVal, int slotTerpakai, int slotKapasitas) {
    String[] labels = { "[1] Tanam", "[2] Siram", "[3] Pupuk", "[4] Hama", "[5] Panen", "[T] Toko", "[I] Tas (" + slotTerpakai + "/" + slotKapasitas + ")" };
    String[] iconKeys = { "ui_tanam", "ui_siram", "ui_pupuk", "ui_hama", "ui_panen", "ui_toko", "ui_tas" };
    int y = getTombolBawahY(), w = getTombolBawahW(), h = getTombolBawahH();

    for (int i = 0; i < labels.length; i++) {
      int x = getTombolBawahX(i);
      boolean aktif = (i < 5) && (alatAktifVal == i + 1);
      noStroke(); fill(24, 44, 28, 45); rect(x + 2, y + 3, w, h, 12);

      if (aktif) { fill(46, 158, 72); stroke(255); strokeWeight(2); }
      else if (i == 5) { fill(245, 168, 42); stroke(255, 246, 220); strokeWeight(1.5); }
      else if (i == 6) { fill(54, 146, 86); stroke(255, 248, 232); strokeWeight(1.5); }
      else { fill(255, 255, 255, 238); stroke(174, 198, 174); strokeWeight(1.5); }
      rect(x, y, w, h, 12); noStroke();

      if (pixelArt != null) {
        pixelArt.gambarUi2D(iconKeys[i], x + 19, y + h * 0.5, 18);
      }

      if (aktif || i == 6) fill(255);
      else if (i == 5) fill(45, 30, 10);
      else fill(42, 56, 44);

      textAlign(CENTER, CENTER); textSize(13); text(labels[i], x + w * 0.5 + 9, y + h / 2.0 - 1); textAlign(LEFT, TOP);
    }
  }

  boolean klikTombolBawah(int idx, float vx, float vy) {
    int x = getTombolBawahX(idx), y = getTombolBawahY();
    return vx >= x && vx <= x + getTombolBawahW() && vy >= y && vy <= y + getTombolBawahH();
  }

  int getGridSlotX(int boxX, int col) { return boxX + 30 + col * 194; }
  int getGridSlotY(int boxY, int row) { return boxY + 126 + row * 92; }
  int getGridSlotW() { return 180; }
  int getGridSlotH() { return 78; }

  String getNamaItemTas(int idx, int[] jenisArr, String[] tipeBenihArr, int[] jumlahArr, int[] tanamanIdArr, int[] persenPupukArr, ArrayList<Tanaman> daftarTanaman) {
    if (idx < 0 || idx >= jenisArr.length) return "Item";
    int jns = jenisArr[idx];
    if (jns == 1) return "Benih " + tipeBenihArr[idx] + " (x" + jumlahArr[idx] + ")";
    if (jns == 2) return "Pupuk Organik (" + persenPupukArr[idx] + "%)";
    if (jns == 3 && tanamanIdArr[idx] >= 0 && tanamanIdArr[idx] < daftarTanaman.size()) {
      return daftarTanaman.get(tanamanIdArr[idx]).nama;
    }
    return "Kosong";
  }

  void gambarSpriteItemTas(int idx, int[] jenisArr, String[] tipeBenihArr, int[] tanamanIdArr, float cx, float cy, float ukuran) {
    if (pixelArt == null || idx < 0 || idx >= jenisArr.length) return;
    int jns = jenisArr[idx];
    if (jns == 1) {
      pixelArt.gambarBenih2D(tipeBenihArr[idx], cx, cy, ukuran);
    } else if (jns == 2) {
      pixelArt.gambarItem2D("pupuk", cx, cy, ukuran);
    } else if (jns == 3 && tanamanIdArr[idx] >= 0) {
      pixelArt.gambarTanaman2D(tanamanIdArr[idx], cx, cy, ukuran);
    }
  }

  void tampilModalTas12Slot(
    int[] jenisArr, String[] tipeBenihArr, int[] jumlahArr, int[] tanamanIdArr, int[] persenPupukArr,
    int slotDipilih, int slotSedangDigeser, int slotHoverDrag, float dragVx, float dragVy,
    ArrayList<Tanaman> daftarTanaman
  ) {
    fill(15, 28, 18, 175); noStroke(); rect(0, 0, 1280, 720);
    int mw = 824, mh = 590, mx = (1280 - mw) / 2, my = (720 - mh) / 2;

    fill(236, 224, 198); stroke(178, 116, 52); strokeWeight(3.5); rect(mx, my, mw, mh, 20); noStroke();
    fill(44, 128, 66); rect(mx, my, mw, 52, 20, 20, 0, 0);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_tas", mx + 26, my + 26, 22);
    fill(255); textSize(19); text("TAS (12 SLOT: GESER ITEM KE SLOT KOSONG)", mx + 44, my + 15);

    fill(222, 64, 58); rect(mx + mw - 54, my + 10, 36, 32, 8);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_tutup", mx + mw - 36, my + 26, 18);

    fill(252, 248, 238); stroke(196, 178, 146); strokeWeight(1.5); rect(mx + 26, my + 64, mw - 52, 50, 11); noStroke();
    fill(52, 68, 54); textSize(12.5);
    text("Geser (drag) item ke slot kosong untuk memindahkannya; lepas di slot terisi/luar slot akan mengembalikan ke slot asal.", mx + 40, my + 72);
    fill(132, 84, 24);
    text("Benih stack per tipe | Pupuk 100% (5x pakai, -20%/pakai) | Panen non-stacking (pindah ke Gudang 100 slot untuk stacking).", mx + 40, my + 92);

    int terisi = 0, panenTerisi = 0;
    for (int i = 0; i < 12; i++) {
      int sx = getGridSlotX(mx, i % 4), sy = getGridSlotY(my, i / 4), sw = getGridSlotW(), sh = getGridSlotH();
      int jns = jenisArr[i];
      if (jns != 0) terisi++;
      if (jns == 3) panenTerisi++;

      boolean terpilih = (i == slotDipilih);
      boolean sedangAsalDrag = (i == slotSedangDigeser);
      boolean targetDrag = (slotSedangDigeser >= 0 && i == slotHoverDrag && i != slotSedangDigeser);

      color isiSlot;
      color garisSlot;
      float tebalGaris = terpilih ? 3.0 : 2.0;

      if (targetDrag && jns == 0) {
        isiSlot = color(214, 248, 222);
        garisSlot = color(38, 168, 76);
        tebalGaris = 3.0;
      } else if (targetDrag && jns != 0) {
        isiSlot = color(252, 222, 218);
        garisSlot = color(212, 72, 62);
        tebalGaris = 2.5;
      } else if (sedangAsalDrag) {
        isiSlot = color(226, 222, 206);
        garisSlot = color(158, 142, 102);
      } else if (terpilih) {
        isiSlot = color(255, 250, 224);
        garisSlot = color(238, 148, 32);
      } else if (jns != 0) {
        isiSlot = color(246, 252, 246);
        garisSlot = color(132, 142, 132);
      } else {
        isiSlot = color(206, 212, 206);
        garisSlot = color(132, 142, 132);
      }

      fill(isiSlot);
      stroke(garisSlot); strokeWeight(tebalGaris);
      rect(sx, sy, sw, sh, 11); noStroke();

      fill(110, 120, 110); textSize(10.5); text("Slot #" + (i + 1), sx + 10, sy + 6);

      if (sedangAsalDrag) {
        fill(130, 122, 102); textAlign(CENTER, CENTER); textSize(11.5);
        text("Digeser...", sx + sw / 2.0, sy + sh / 2.0 + 4); textAlign(LEFT, TOP);
      } else if (jns == 1) {
        gambarSpriteItemTas(i, jenisArr, tipeBenihArr, tanamanIdArr, sx + 22, sy + 46, 24);
        fill(36, 48, 38); textSize(12.5); text("Benih " + tipeBenihArr[i], sx + 38, sy + 26, sw - 44, 20);
        fill(120, 72, 18); textSize(12); text("Stack: x" + jumlahArr[i], sx + 38, sy + 46);
      } else if (jns == 2) {
        int pct = persenPupukArr[i], sisaPakai = max(1, pct / 20);
        gambarSpriteItemTas(i, jenisArr, tipeBenihArr, tanamanIdArr, sx + 22, sy + 46, 24);
        fill(36, 48, 38); textSize(12.5); text("Pupuk Organik", sx + 38, sy + 26, sw - 44, 20);
        fill(132, 78, 18); textSize(11.5); text(pct + "% (" + sisaPakai + "x pakai)", sx + 38, sy + 46);
      } else if (jns == 3 && tanamanIdArr[i] >= 0 && tanamanIdArr[i] < daftarTanaman.size()) {
        Tanaman t = daftarTanaman.get(tanamanIdArr[i]);
        gambarSpriteItemTas(i, jenisArr, tipeBenihArr, tanamanIdArr, sx + 22, sy + 46, 24);
        fill(36, 48, 38); textSize(12.5); text(t.nama, sx + 38, sy + 26, sw - 44, 20);
        fill(92, 102, 92); textSize(11.5); text("Panen (" + t.hargaJual + " Koin)", sx + 38, sy + 46);
      } else {
        fill(targetDrag ? color(34, 128, 62) : color(125, 132, 125));
        textAlign(CENTER, CENTER); textSize(12);
        text(targetDrag ? "Lepas di Sini" : "Kosong", sx + sw / 2.0, sy + sh / 2.0 + 4);
        textAlign(LEFT, TOP);
      }
    }

    fill(255, 252, 244); stroke(196, 178, 146); strokeWeight(1.5); rect(mx + 26, my + 408, mw - 52, 158, 13); noStroke();
    fill(42, 64, 46); textSize(12.5);
    String infoSlot = "Slot Terpakai: " + terisi + "/12  |  ";
    String detailManfaatSlot = "Pilih slot berisi hasil panen untuk melihat manfaat gizi dan kegunaan tanaman.";
    if (slotDipilih >= 0 && slotDipilih < 12) {
      if (jenisArr[slotDipilih] == 1) {
        infoSlot += "Slot #" + (slotDipilih + 1) + ": Benih " + tipeBenihArr[slotDipilih] + " (Stack x" + jumlahArr[slotDipilih] + ")";
        detailManfaatSlot = "Tanam benih ini dengan alat [1] Tanam pada petak kosong untuk mengungkap jenis tanaman spesifik serta manfaat dan kegunaannya.";
      } else if (jenisArr[slotDipilih] == 2) {
        int pct = persenPupukArr[slotDipilih];
        infoSlot += "Slot #" + (slotDipilih + 1) + ": Pupuk Organik (" + pct + "%, sisa " + max(1, pct / 20) + "x pakai)";
        detailManfaatSlot = "Gunakan alat [3] Pupuk pada tanaman aktif saat nutrisi rendah (<20%) untuk menunjang pertumbuhan sehat.";
      } else if (jenisArr[slotDipilih] == 3 && tanamanIdArr[slotDipilih] >= 0) {
        Tanaman td = daftarTanaman.get(tanamanIdArr[slotDipilih]);
        infoSlot += "Slot #" + (slotDipilih + 1) + ": Panen " + td.nama + " (" + td.hargaJual + " Koin)";
        detailManfaatSlot = td.getPemberitahuanSingkat();
      } else {
        infoSlot += "Slot #" + (slotDipilih + 1) + ": Kosong";
      }
    }
    text(infoSlot, mx + 42, my + 418, mw - 84, 22);
    fill(72, 86, 74); textLeading(14.5); textSize(11.5);
    text(detailManfaatSlot, mx + 42, my + 441, mw - 84, 38);
    textLeading(14.0);

    fill(142, 98, 44); rect(mx + 42, my + 484, 232, 46, 11);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_simpan", mx + 58, my + 507, 18);
    fill(255); textAlign(CENTER, CENTER); textSize(13.5); text("Simpan 1 ke Gudang", mx + 166, my + 507);

    fill(186, 118, 38); rect(mx + 296, my + 484, 232, 46, 11);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_simpan", mx + 312, my + 507, 18);
    fill(255); text("Simpan Panen (" + panenTerisi + ")", mx + 420, my + 507);

    fill(54, 138, 78); rect(mx + 550, my + 484, 232, 46, 11);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_gudang", mx + 568, my + 507, 18);
    fill(255); text("Buka Gudang (100)", mx + 674, my + 507); textAlign(LEFT, TOP);

    if (slotSedangDigeser >= 0 && slotSedangDigeser < 12 && jenisArr[slotSedangDigeser] != 0) {
      float gw = 176, gh = 48;
      float gx = constrain(dragVx - gw * 0.5, 12, 1280 - gw - 12);
      float gy = constrain(dragVy - gh * 0.5, 12, 720 - gh - 12);
      fill(24, 38, 28, 70); noStroke(); rect(gx + 3, gy + 4, gw, gh, 10);
      fill(255, 253, 242, 248); stroke(46, 158, 76); strokeWeight(2); rect(gx, gy, gw, gh, 10); noStroke();
      gambarSpriteItemTas(slotSedangDigeser, jenisArr, tipeBenihArr, tanamanIdArr, gx + 20, gy + gh * 0.5, 24);
      fill(32, 46, 36); textSize(12);
      text(getNamaItemTas(slotSedangDigeser, jenisArr, tipeBenihArr, jumlahArr, tanamanIdArr, persenPupukArr, daftarTanaman), gx + 36, gy + 16, gw - 44, 22);
    }
  }

  boolean klikTutupTas(float vx, float vy) { int mx = (1280 - 824) / 2, my = (720 - 590) / 2; return vx >= mx + 770 && vx <= mx + 806 && vy >= my + 10 && vy <= my + 42; }
  int getSlotTasDiklik(float vx, float vy) {
    int mx = (1280 - 824) / 2, my = (720 - 590) / 2;
    for (int i = 0; i < 12; i++) {
      int sx = getGridSlotX(mx, i % 4), sy = getGridSlotY(my, i / 4);
      if (vx >= sx && vx <= sx + getGridSlotW() && vy >= sy && vy <= sy + getGridSlotH()) return i;
    }
    return -1;
  }
  boolean klikPindahKeGudangDariTas(float vx, float vy) { int mx = (1280 - 824) / 2, my = (720 - 590) / 2; return vx >= mx + 42 && vx <= mx + 274 && vy >= my + 484 && vy <= my + 530; }
  boolean klikSimpanSemuaTasKeGudang(float vx, float vy) { int mx = (1280 - 824) / 2, my = (720 - 590) / 2; return vx >= mx + 296 && vx <= mx + 528 && vy >= my + 484 && vy <= my + 530; }
  boolean klikBukaGudangDariTas(float vx, float vy) { int mx = (1280 - 824) / 2, my = (720 - 590) / 2; return vx >= mx + 550 && vx <= mx + 782 && vy >= my + 484 && vy <= my + 530; }

  int getGudangSlotX(int boxX, int col) { return boxX + 28 + col * 176; }
  int getGudangSlotY(int boxY, int row) { return boxY + 116 + row * 72; }
  int getGudangSlotW() { return 164; }
  int getGudangSlotH() { return 62; }

  void tampilModalGudang100Slot(int[] gItemArr, int[] gJmlArr, int kapasitasTotal, int halAktif, int slotDipilih, int tasTerpakai, int tasKapasitas, ArrayList<Tanaman> daftarTanaman) {
    fill(15, 28, 18, 175); noStroke(); rect(0, 0, 1280, 720);
    int mw = 924, mh = 610, mx = (1280 - mw) / 2, my = (720 - mh) / 2;

    fill(236, 224, 198); stroke(136, 94, 48); strokeWeight(3.5); rect(mx, my, mw, mh, 20); noStroke();
    fill(128, 84, 38); rect(mx, my, mw, 50, 20, 20, 0, 0);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_gudang", mx + 26, my + 25, 22);
    fill(255); textSize(19); text("GUDANG 100 SLOT (STACKING ITEM SEJENIS)", mx + 44, my + 14);

    fill(222, 64, 58); rect(mx + mw - 52, my + 9, 36, 32, 8);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_tutup", mx + mw - 34, my + 25, 18);

    int terisiSlot = 0, totalUnit = 0;
    for (int i = 0; i < kapasitasTotal; i++) if (gItemArr[i] >= 0 && gJmlArr[i] > 0) { terisiSlot++; totalUnit += gJmlArr[i]; }

    fill(252, 248, 238); stroke(196, 178, 146); strokeWeight(1.5); rect(mx + 24, my + 60, mw - 48, 48, 11); noStroke();
    fill(52, 68, 54); textSize(13);
    text("Slot Terpakai: " + terisiSlot + " / " + kapasitasTotal + " slot  |  Total Item Menumpuk: " + totalUnit + " unit  |  Tas: " + tasTerpakai + "/" + tasKapasitas, mx + 38, my + 68);
    fill(128, 82, 24);
    text("Item sejenis menumpuk (x2, x5, dst.) pada slot yang sama. Halaman " + (halAktif + 1) + " dari 5 (Slot #" + (halAktif * 20 + 1) + "-" + ((halAktif + 1) * 20) + ")", mx + 38, my + 87);

    fill(halAktif > 0 ? color(88, 118, 158) : color(185, 190, 195)); rect(mx + mw - 186, my + 68, 74, 32, 8);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_prev", mx + mw - 172, my + 84, 15);
    fill(255); textAlign(CENTER, CENTER); textSize(12); text("Prev", mx + mw - 144, my + 84);

    fill(halAktif < 4 ? color(88, 118, 158) : color(185, 190, 195)); rect(mx + mw - 104, my + 68, 74, 32, 8);
    fill(255); text("Next", mx + mw - 74, my + 84);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_next", mx + mw - 44, my + 84, 15);
    textAlign(LEFT, TOP);

    int startIdx = halAktif * 20;
    for (int k = 0; k < 20; k++) {
      int idxGlobal = startIdx + k;
      int sx = getGudangSlotX(mx, k % 5), sy = getGudangSlotY(my, k / 5), sw = getGudangSlotW(), sh = getGudangSlotH();
      int idTan = gItemArr[idxGlobal], jml = gJmlArr[idxGlobal];
      boolean terpilih = (idxGlobal == slotDipilih);

      fill(terpilih ? color(255, 250, 224) : (idTan >= 0 && jml > 0 ? color(252, 246, 234) : color(206, 212, 206)));
      stroke(terpilih ? color(238, 148, 32) : color(132, 142, 132)); strokeWeight(terpilih ? 2.5 : 1.5);
      rect(sx, sy, sw, sh, 9); noStroke();

      fill(110, 120, 110); textSize(10.5); text("#" + (idxGlobal + 1), sx + 8, sy + 5);

      if (idTan >= 0 && idTan < daftarTanaman.size() && jml > 0) {
        Tanaman t = daftarTanaman.get(idTan);
        if (pixelArt != null) pixelArt.gambarTanaman2D(idTan, sx + 20, sy + 39, 22);
        fill(36, 48, 38); textSize(12); text(t.nama, sx + 34, sy + 21, sw - 40, 18);
        fill(132, 74, 18); textSize(11.5); text("Stack: x" + jml + " (" + (t.hargaJual * jml) + " Koin)", sx + 34, sy + 40);
      } else {
        fill(125, 132, 125); textAlign(CENTER, CENTER); textSize(11.5); text("Kosong", sx + sw / 2.0, sy + sh / 2.0 + 3); textAlign(LEFT, TOP);
      }
    }

    fill(255, 252, 244); stroke(196, 178, 146); strokeWeight(1.5); rect(mx + 24, my + 412, mw - 48, 174, 13); noStroke();
    int idDipilihG = (slotDipilih >= 0 && slotDipilih < kapasitasTotal) ? gItemArr[slotDipilih] : -1;
    int jmlDipilihG = (slotDipilih >= 0 && slotDipilih < kapasitasTotal) ? gJmlArr[slotDipilih] : 0;

    fill(42, 64, 46); textSize(13);
    if (idDipilihG >= 0 && jmlDipilihG > 0) {
      Tanaman tdG = daftarTanaman.get(idDipilihG);
      if (pixelArt != null) pixelArt.gambarTanaman2D(idDipilihG, mx + 50, my + 431, 20);
      text("Terpilih: Gudang Slot #" + (slotDipilih + 1) + " - " + tdG.nama + " (x" + jmlDipilihG + ", Nilai Total: " + (tdG.hargaJual * jmlDipilihG) + " Koin)", mx + 64, my + 422);
      fill(72, 86, 74); textLeading(14.5); textSize(11.5);
      text(tdG.getPemberitahuanSingkat(), mx + 40, my + 446, mw - 80, 38);
      textLeading(14.0);
    } else {
      text("Terpilih: Gudang Slot #" + (slotDipilih + 1) + " (Kosong)", mx + 40, my + 422);
      fill(100); textSize(12);
      text("Pilih slot terisi untuk melihat manfaat gizi, kegunaan sehari-hari, atau mengambil item ke Tas.", mx + 40, my + 448);
    }

    fill(54, 146, 86); rect(mx + 40, my + 490, 404, 48, 11);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_ambil", mx + 86, my + 514, 18);
    fill(255); textAlign(CENTER, CENTER); textSize(14); text("Ambil 1 ke Tas (" + tasTerpakai + "/" + tasKapasitas + ")", mx + 250, my + 514);

    fill(235, 146, 38); rect(mx + 480, my + 490, 404, 48, 11);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_jual", mx + 576, my + 514, 18);
    fill(255); text("Jual 1 Item Terpilih", mx + 690, my + 514); textAlign(LEFT, TOP);
  }

  boolean klikTutupGudang(float vx, float vy) { int mx = (1280 - 924) / 2, my = (720 - 610) / 2; return vx >= mx + 872 && vx <= mx + 908 && vy >= my + 9 && vy <= my + 41; }
  boolean klikHalamanGudangPrev(float vx, float vy) { int mx = (1280 - 924) / 2, my = (720 - 610) / 2; return vx >= mx + 738 && vx <= mx + 812 && vy >= my + 68 && vy <= my + 100; }
  boolean klikHalamanGudangNext(float vx, float vy) { int mx = (1280 - 924) / 2, my = (720 - 610) / 2; return vx >= mx + 820 && vx <= mx + 894 && vy >= my + 68 && vy <= my + 100; }
  int getSlotGudangDiklik(float vx, float vy, int halAktif) {
    int mx = (1280 - 924) / 2, my = (720 - 610) / 2, startIdx = halAktif * 20;
    for (int k = 0; k < 20; k++) {
      int sx = getGudangSlotX(mx, k % 5), sy = getGudangSlotY(my, k / 5);
      if (vx >= sx && vx <= sx + getGudangSlotW() && vy >= sy && vy <= sy + getGudangSlotH()) return startIdx + k;
    }
    return -1;
  }
  boolean klikAmbilKeTasDariGudang(float vx, float vy) { int mx = (1280 - 924) / 2, my = (720 - 610) / 2; return vx >= mx + 40 && vx <= mx + 444 && vy >= my + 490 && vy <= my + 538; }
  boolean klikJualSlotGudang(float vx, float vy) { int mx = (1280 - 924) / 2, my = (720 - 610) / 2; return vx >= mx + 480 && vx <= mx + 884 && vy >= my + 490 && vy <= my + 538; }

  void tampilModalTokoMisteri(
    int koinVal, int totalBenihUnit, int jmlPupukItem, int nilaiTasPanen, int nilaiGudang,
    int jmlTasPanen, int totalUnitGudang, int tasTerpakai, int tasKapasitas,
    int hargaMisteriVal, int hargaPupukVal, int hargaEkspansiVal, int petakAktif, int maxPetak
  ) {
    fill(15, 28, 18, 175); noStroke(); rect(0, 0, 1280, 720);
    int mw = 740, mh = 576, mx = (1280 - mw) / 2, my = (720 - mh) / 2;

    fill(255); rect(mx, my, mw, mh, 22);
    fill(42, 126, 62); rect(mx, my, mw, 54, 22, 22, 0, 0);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_toko", mx + 36, my + 27, 22);
    fill(255); textSize(19); text("TOKO PERTANIAN - BENIH MISTERI, PUPUK & LAHAN", mx + 54, my + 16);

    fill(222, 64, 58); rect(mx + mw - 56, my + 11, 36, 32, 8);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_tutup", mx + mw - 38, my + 27, 18);

    if (pixelArt != null) pixelArt.gambarItem2D("koin", mx + 36, my + 78, 20);
    fill(42, 74, 48); textSize(15);
    text("Koin: " + koinVal + "  |  Tas: " + tasTerpakai + "/" + tasKapasitas + " (Benih: x" + totalBenihUnit + ", Pupuk: " + jmlPupukItem + ")  |  Gudang: x" + totalUnitGudang, mx + 50, my + 68);

    fill(245, 248, 255); stroke(195, 212, 232); strokeWeight(1.5); rect(mx + 28, my + 100, mw - 56, 102, 14); noStroke();
    if (pixelArt != null) pixelArt.gambarItem2D("benih_misteri", mx + 56, my + 136, 26);
    fill(38, 68, 98); textSize(15.5); text("Benih Misteri (" + hargaMisteriVal + " Koin)", mx + 74, my + 110);
    fill(75, 90, 105); textSize(12);
    text("Tipe benih (Umum / Unggul / Langka) terungkap saat dibeli & ditumpuk di Tas. Jenis tanaman terungkap saat ditanam [1].", mx + 44, my + 133, mw - 235, 36);
    fill(42, 132, 62); textSize(11.5); text("Peluang: Umum 60% | Unggul 28% | Langka 12%", mx + 44, my + 174);
    fill(48, 152, 78); rect(mx + mw - 182, my + 124, 138, 46, 11);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_beli", mx + mw - 166, my + 147, 18);
    fill(255); textAlign(CENTER, CENTER); textSize(13.5); text("Beli Misteri", mx + mw - 104, my + 147); textAlign(LEFT, TOP);

    fill(248, 252, 244); stroke(202, 220, 188); strokeWeight(1.5); rect(mx + 28, my + 212, mw - 56, 94, 14); noStroke();
    if (pixelArt != null) pixelArt.gambarItem2D("pupuk", mx + 56, my + 246, 26);
    fill(46, 86, 42); textSize(15.5); text("Pupuk Organik (" + hargaPupukVal + " Koin)", mx + 74, my + 222);
    fill(78, 92, 76); textSize(12);
    text("Masuk ke 12 slot Tas dengan kapasitas 100% (5 kali pakai, berkurang 20% per pakai; terhapus otomatis saat 0%).", mx + 44, my + 245, mw - 235, 36);
    fill(54, 138, 92); textSize(11.5); text("Menambah Nutrisi tanah +45% pada tanaman aktif", mx + 44, my + 282);
    fill(62, 156, 92); rect(mx + mw - 182, my + 236, 138, 46, 11);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_beli", mx + mw - 166, my + 259, 18);
    fill(255); textAlign(CENTER, CENTER); textSize(13.5); text("Beli Pupuk", mx + mw - 104, my + 259); textAlign(LEFT, TOP);

    fill(255, 250, 236); stroke(232, 206, 152); strokeWeight(1.5); rect(mx + 28, my + 316, mw - 56, 94, 14); noStroke();
    if (pixelArt != null) pixelArt.gambarUi2D("ui_jual", mx + 56, my + 350, 24);
    fill(128, 78, 24); textSize(15.5); text("Jual Seluruh Hasil Panen (Tas + Gudang)", mx + 72, my + 326);
    fill(95, 82, 62); textSize(12.5);
    text("Panen Tas: " + jmlTasPanen + " item (" + nilaiTasPanen + " Koin)  |  Gudang: " + totalUnitGudang + " unit (" + nilaiGudang + " Koin)", mx + 44, my + 352);
    fill(42, 128, 62); textSize(13); text("Total Nilai Jual: " + (nilaiTasPanen + nilaiGudang) + " Koin", mx + 44, my + 378);
    fill(235, 148, 38); rect(mx + mw - 182, my + 340, 138, 46, 11);
    if (pixelArt != null) pixelArt.gambarUi2D("ui_jual", mx + mw - 166, my + 363, 18);
    fill(255); textAlign(CENTER, CENTER); textSize(13.5); text("Jual Semua", mx + mw - 104, my + 363); textAlign(LEFT, TOP);

    fill(245, 250, 245); stroke(196, 220, 196); strokeWeight(1.5); rect(mx + 28, my + 420, mw - 56, 128, 14); noStroke();
    if (pixelArt != null) pixelArt.gambarUi2D("ui_lahan", mx + 56, my + 454, 24);
    fill(38, 86, 48); textSize(15.5); text("Buka Petak Lahan Baru (" + petakAktif + "/" + maxPetak + " Aktif)", mx + 72, my + 430);
    fill(75, 92, 78); textSize(12.5);
    text(petakAktif < maxPetak ? "Membuka Petak #" + (petakAktif + 1) + " dengan biaya " + hargaEkspansiVal + " Koin." : "Seluruh 9 petak lahan sudah terbuka sepenuhnya.", mx + 44, my + 458, mw - 235, 34);
    if (petakAktif < maxPetak) {
      fill(54, 142, 206); rect(mx + mw - 182, my + 444, 138, 46, 11);
      if (pixelArt != null) pixelArt.gambarUi2D("ui_lahan", mx + mw - 166, my + 467, 18);
      fill(255); textAlign(CENTER, CENTER); textSize(13.5); text("Buka Petak", mx + mw - 104, my + 467); textAlign(LEFT, TOP);
    }
  }

  boolean klikTutupToko(float vx, float vy) { int mx = (1280 - 740) / 2, my = (720 - 576) / 2; return vx >= mx + 684 && vx <= mx + 720 && vy >= my + 11 && vy <= my + 43; }
  boolean klikBeliBenihMisteri(float vx, float vy) { int mx = (1280 - 740) / 2, my = (720 - 576) / 2; return vx >= mx + 558 && vx <= mx + 696 && vy >= my + 124 && vy <= my + 170; }
  boolean klikBeliPupuk(float vx, float vy) { int mx = (1280 - 740) / 2, my = (720 - 576) / 2; return vx >= mx + 558 && vx <= mx + 696 && vy >= my + 236 && vy <= my + 282; }
  boolean klikJualPanenToko(float vx, float vy) { int mx = (1280 - 740) / 2, my = (720 - 576) / 2; return vx >= mx + 558 && vx <= mx + 696 && vy >= my + 340 && vy <= my + 386; }
  boolean klikEkspansiLahan(float vx, float vy) { int mx = (1280 - 740) / 2, my = (720 - 576) / 2; return vx >= mx + 558 && vx <= mx + 696 && vy >= my + 444 && vy <= my + 490; }
}
