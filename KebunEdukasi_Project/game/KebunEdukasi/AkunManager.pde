// AkunManager.pde (v1.0.0)
class AkunManager {
  String idUserAktif = "";
  String passwordAktif = "";
  boolean sudahLogin = false;

  String namaFileBersih(String idUser) {
    String bersih = idUser.trim().replaceAll("[^a-zA-Z0-9_-]", "_");
    return "saves/akun_" + bersih + ".json";
  }

  String namaFileBackup(String idUser) {
    String bersih = idUser.trim().replaceAll("[^a-zA-Z0-9_-]", "_");
    return "saves/akun_" + bersih + ".bak.json";
  }

  File getSaveFile(String idUser) { return new File(dataPath(namaFileBersih(idUser))); }
  File getBackupFile(String idUser) { return new File(dataPath(namaFileBackup(idUser))); }
  File getSessionFile() { return new File(dataPath("saves/session_aktif.json")); }

  void pastikanFolderSaveAda() {
    File folder = new File(dataPath("saves"));
    if (!folder.exists()) folder.mkdirs();
  }

  boolean akunSudahAda(String idUser) {
    if (idUser == null || idUser.trim().length() == 0) return false;
    return getSaveFile(idUser).exists() || getBackupFile(idUser).exists();
  }

  JSONObject bacaJsonAman(String idUser) {
    File utama = getSaveFile(idUser);
    File cadangan = getBackupFile(idUser);
    if (utama.exists()) {
      try {
        JSONObject obj = loadJSONObject(utama.getAbsolutePath());
        if (obj != null && obj.hasKey("iduser")) return obj;
      } catch (Exception e) {
      }
    }
    if (cadangan.exists()) {
      try {
        JSONObject bak = loadJSONObject(cadangan.getAbsolutePath());
        if (bak != null && bak.hasKey("iduser")) {
          saveJSONObject(bak, utama.getAbsolutePath());
          return bak;
        }
      } catch (Exception e) {
      }
    }
    return null;
  }

  void simpanSesiAktif(String idUser) {
    pastikanFolderSaveAda();
    JSONObject s = new JSONObject();
    s.setString("versi", VERSI_GAME);
    s.setString("iduser", idUser);
    s.setString("terakhir_login", year() + "-" + nf(month(), 2) + "-" + nf(day(), 2) + " " + nf(hour(), 2) + ":" + nf(minute(), 2));
    saveJSONObject(s, getSessionFile().getAbsolutePath());
  }

  void hapusSesiAktif() {
    File f = getSessionFile();
    if (f.exists()) f.delete();
  }

  boolean muatSesiTerakhir(ArrayList<Tanaman> daftarTanaman) {
    File f = getSessionFile();
    if (!f.exists()) return false;
    JSONObject s = null;
    try {
      s = loadJSONObject(f.getAbsolutePath());
    } catch (Exception e) {
      s = null;
    }
    if (s == null) return false;
    String u = s.getString("iduser", "").trim();
    if (u.length() == 0 || !akunSudahAda(u)) {
      hapusSesiAktif();
      sudahLogin = false;
      idUserAktif = "";
      return false;
    }
    JSONObject root = bacaJsonAman(u);
    if (root == null) {
      sudahLogin = false;
      idUserAktif = "";
      return false;
    }
    idUserAktif = root.getString("iduser", u);
    passwordAktif = root.getString("password", "");
    sudahLogin = true;
    terapkanDataKeGame(root, daftarTanaman);
    return true;
  }

  String buatAkun(String idUser, String password, ArrayList<Tanaman> daftarTanaman) {
    String u = idUser != null ? idUser.trim() : "";
    String p = password != null ? password.trim() : "";
    if (u.length() < 3) return "ID User minimal 3 karakter.";
    if (p.length() < 3) return "Password minimal 3 karakter.";
    if (akunSudahAda(u)) return "ID User '" + u + "' sudah terdaftar. Silakan klik tombol Masuk.";
    pastikanFolderSaveAda();
    resetKeNilaiAwal();
    idUserAktif = u;
    passwordAktif = p;
    sudahLogin = true;
    catatanRiwayatAktif = "Hari ke-1: Akun dibuat. Tas 12 slot & Gudang 100 slot siap digunakan.";
    simpanProgresSekarang();
    simpanSesiAktif(u);
    return "Akun '" + u + "' berhasil dibuat.";
  }

  String masukAkun(String idUser, String password, ArrayList<Tanaman> daftarTanaman) {
    String u = idUser != null ? idUser.trim() : "";
    String p = password != null ? password.trim() : "";
    if (u.length() == 0 || p.length() == 0) return "Mohon isi ID User dan Password terlebih dahulu.";
    if (!akunSudahAda(u)) return "Akun '" + u + "' belum ditemukan. Silakan klik Buat Akun.";
    JSONObject root = bacaJsonAman(u);
    if (root == null) return "Gagal membaca data progres akun.";
    String passTersimpan = root.getString("password", "");
    if (!passTersimpan.equals(p)) return "Password kurang tepat untuk ID User '" + u + "'.";
    idUserAktif = root.getString("iduser", u);
    passwordAktif = p;
    sudahLogin = true;
    terapkanDataKeGame(root, daftarTanaman);
    simpanSesiAktif(idUserAktif);
    return "Selamat datang kembali, " + idUserAktif + ".";
  }

  void keluarAkun() {
    idUserAktif = "";
    passwordAktif = "";
    sudahLogin = false;
    hapusSesiAktif();
  }

  JSONArray serializeIntArray(int[] arr) {
    JSONArray ja = new JSONArray();
    for (int i = 0; i < arr.length; i++) ja.setInt(i, arr[i]);
    return ja;
  }

  void simpanProgres(
    int koinVal, int panenSesiVal, int hariVal, float siklusVal,
    int[] tasJenisArr, String[] tasTipeBenihArr, int[] tasJumlahArr, int[] tasTanamanIdArr, int[] tasPersenPupukArr,
    int[] gudangItemArr, int[] gudangJumlahArr, int petakAktifVal, int hargaEkspansiVal, String riwayatStr, ArrayList<Petak> lahanList
  ) {
    if (!sudahLogin || idUserAktif.length() == 0) return;
    pastikanFolderSaveAda();

    JSONObject root = new JSONObject();
    root.setString("versi", VERSI_GAME);
    root.setString("iduser", idUserAktif);
    root.setString("password", passwordAktif);
    root.setString("waktu_simpan", year() + "-" + nf(month(), 2) + "-" + nf(day(), 2) + " " + nf(hour(), 2) + ":" + nf(minute(), 2) + ":" + nf(second(), 2));
    root.setInt("koin", max(0, koinVal));
    root.setInt("totalPanenSesi", max(0, panenSesiVal));
    root.setInt("hariKe", max(1, hariVal));
    root.setFloat("waktuSiklus", constrain(siklusVal, 0.0, 0.999));
    root.setInt("jumlahPetakAktif", constrain(petakAktifVal, 1, MAX_PETAK));
    root.setInt("hargaEkspansi", max(10, hargaEkspansiVal));
    root.setString("riwayatProgres", riwayatStr != null ? riwayatStr : "");

    if (audioManager != null) {
      JSONObject audObj = new JSONObject();
      audObj.setBoolean("musikAktif", audioManager.musikAktif);
      audObj.setFloat("volumeMusik", audioManager.volumeMusik);
      audObj.setBoolean("efekSuaraAktif", audioManager.efekSuaraAktif);
      root.setJSONObject("pengaturanAudio", audObj);
    }

    JSONArray arrTas = new JSONArray();
    for (int i = 0; i < JUMLAH_SLOT_TAS; i++) {
      JSONObject slotObj = new JSONObject();
      slotObj.setInt("slotIndex", i);
      slotObj.setInt("jenis", tasJenisArr[i]);
      slotObj.setString("tipeBenih", tasTipeBenihArr[i] != null ? tasTipeBenihArr[i] : "");
      slotObj.setInt("jumlah", tasJumlahArr[i]);
      slotObj.setInt("tanamanId", tasTanamanIdArr[i]);
      slotObj.setInt("persenPupuk", tasPersenPupukArr[i]);
      arrTas.setJSONObject(i, slotObj);
    }
    root.setJSONArray("tasSlots12", arrTas);
    root.setJSONArray("gudangSlotItem", serializeIntArray(gudangItemArr));
    root.setJSONArray("gudangSlotJumlah", serializeIntArray(gudangJumlahArr));

    JSONArray arrPetak = new JSONArray();
    for (int i = 0; i < lahanList.size(); i++) {
      Petak pt = lahanList.get(i);
      JSONObject po = new JSONObject();
      po.setInt("id", pt.id);
      po.setBoolean("terbuka", pt.terbuka);
      po.setInt("fase", pt.fase);
      po.setFloat("air", pt.air);
      po.setFloat("nutrisi", pt.nutrisi);
      po.setFloat("kesehatan", pt.kesehatan);
      po.setFloat("progresTumbuh", pt.progresTumbuh);
      po.setBoolean("adaHama", pt.adaHama);
      po.setInt("tanamanId", pt.tanaman != null ? pt.tanaman.id : -1);
      arrPetak.setJSONObject(i, po);
    }
    root.setJSONArray("petakList", arrPetak);

    saveJSONObject(root, getBackupFile(idUserAktif).getAbsolutePath());
    saveJSONObject(root, getSaveFile(idUserAktif).getAbsolutePath());
  }

  void terapkanDataKeGame(JSONObject root, ArrayList<Tanaman> daftarTanaman) {
    int maxTanamanId = daftarTanaman.size();
    koin = max(0, root.getInt("koin", 150));
    totalPanenSesi = max(0, root.getInt("totalPanenSesi", 0));
    hariKe = max(1, root.getInt("hariKe", 1));
    waktuSiklus = constrain(root.getFloat("waktuSiklus", 0.08), 0.0, 0.999);
    jumlahPetakAktif = constrain(root.getInt("jumlahPetakAktif", 3), 1, MAX_PETAK);
    hargaEkspansi = max(10, root.getInt("hargaEkspansi", 60));
    catatanRiwayatAktif = root.getString("riwayatProgres", "Hari ke-" + hariKe + ": Progres budidaya kebun aktif.");

    if (audioManager != null) {
      audioManager.terapkanPengaturanAudio();
      audioManager.simpanPreferensiGlobal();
    }

    for (int i = 0; i < JUMLAH_SLOT_TAS; i++) kosongkanSlotTas(i);

    JSONArray arrTas = root.getJSONArray("tasSlots12");
    if (arrTas != null) {
      for (int i = 0; i < min(arrTas.size(), JUMLAH_SLOT_TAS); i++) {
        JSONObject so = arrTas.getJSONObject(i);
        if (so == null) continue;
        int idxTujuan = so.getInt("slotIndex", i);
        if (idxTujuan < 0 || idxTujuan >= JUMLAH_SLOT_TAS || tasJenis[idxTujuan] != TAS_KOSONG) {
          idxTujuan = i;
        }
        if (tasJenis[idxTujuan] != TAS_KOSONG) continue;

        int jns = so.getInt("jenis", TAS_KOSONG);
        String tp = so.getString("tipeBenih", "");
        int jml = so.getInt("jumlah", 0);
        int tId = so.getInt("tanamanId", -1);
        int pct = so.getInt("persenPupuk", 0);

        if (jns == TAS_BENIH && (tp.equals("Umum") || tp.equals("Unggul") || tp.equals("Langka")) && jml > 0) {
          tasJenis[idxTujuan] = TAS_BENIH; tasTipeBenih[idxTujuan] = tp; tasJumlah[idxTujuan] = jml; tasTanamanId[idxTujuan] = -1; tasPersenPupuk[idxTujuan] = 0;
        } else if (jns == TAS_PUPUK && pct > 0) {
          tasJenis[idxTujuan] = TAS_PUPUK; tasTipeBenih[idxTujuan] = ""; tasJumlah[idxTujuan] = 1; tasTanamanId[idxTujuan] = -1; tasPersenPupuk[idxTujuan] = constrain(pct, 20, 100);
        } else if (jns == TAS_PANEN && tId >= 0 && tId < maxTanamanId) {
          tasJenis[idxTujuan] = TAS_PANEN; tasTipeBenih[idxTujuan] = ""; tasJumlah[idxTujuan] = 1; tasTanamanId[idxTujuan] = tId; tasPersenPupuk[idxTujuan] = 0;
        } else {
          kosongkanSlotTas(idxTujuan);
        }
      }
    }

    for (int i = 0; i < JUMLAH_SLOT_GUDANG; i++) {
      gudangSlotItem[i] = -1;
      gudangSlotJumlah[i] = 0;
    }

    JSONArray gItemArr = root.getJSONArray("gudangSlotItem");
    JSONArray gJmlArr = root.getJSONArray("gudangSlotJumlah");
    if (gItemArr != null) {
      int batas = min(gItemArr.size(), JUMLAH_SLOT_GUDANG);
      for (int i = 0; i < batas; i++) {
        int idT = gItemArr.getInt(i, -1);
        int jml = (gJmlArr != null && i < gJmlArr.size()) ? gJmlArr.getInt(i, 0) : (idT >= 0 ? 1 : 0);
        if (idT >= 0 && idT < maxTanamanId && jml > 0) simpanKeGudangStack(idT, jml);
      }
    }

    slotTasDipilih = 0;
    slotGudangDipilih = 0;
    halamanGudang = 0;
    petakTerpilih = 0;
    resetStatusDragTas();
    konfirmasiTipe = "";
    konfirmasiTargetPetak = -1;
    konfirmasiKeluarGame = false;
    pengaturanTerbuka = false;
    tabPengaturanAktif = 0;

    inisialisasiLahan();

    JSONArray arrPetak = root.getJSONArray("petakList");
    if (arrPetak != null) {
      for (int i = 0; i < min(arrPetak.size(), lahan.size()); i++) {
        JSONObject po = arrPetak.getJSONObject(i);
        if (po == null) continue;
        Petak pt = lahan.get(i);
        pt.terbuka = po.getBoolean("terbuka", i < jumlahPetakAktif);
        int tId = po.getInt("tanamanId", -1);
        if (tId >= 0 && tId < maxTanamanId) {
          pt.tanaman = daftarTanaman.get(tId);
          pt.fase = po.getInt("fase", 0);
          pt.air = constrain(po.getFloat("air", 65.0), 0.0, 100.0);
          pt.nutrisi = constrain(po.getFloat("nutrisi", 60.0), 0.0, 100.0);
          pt.kesehatan = constrain(po.getFloat("kesehatan", 100.0), 0.0, 100.0);
          pt.progresTumbuh = constrain(po.getFloat("progresTumbuh", 0.0), 0.0, 100.0);
          pt.adaHama = po.getBoolean("adaHama", false);
        } else {
          pt.reset();
        }
      }
    }
  }
}
