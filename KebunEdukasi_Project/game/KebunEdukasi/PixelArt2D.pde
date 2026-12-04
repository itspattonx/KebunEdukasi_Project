// PixelArt2D.pde (v1.0.0)
// Generator & cache sprite 2D pixel (16x16 grid) untuk seluruh item dan simbol tombol UI.
import java.util.HashMap;

class PixelArt2D {
  HashMap<String, PImage> cacheSprite = new HashMap<String, PImage>();

  void inisialisasiSemuaSprite(ArrayList<Tanaman> daftarTanaman) {
    getSpriteItem("koin");
    getSpriteItem("pupuk");
    getSpriteItem("benih_misteri");
    getSpriteItem("benih_umum");
    getSpriteItem("benih_unggul");
    getSpriteItem("benih_langka");
    getSpriteItem("hama");
    getSpriteItem("layu");

    if (daftarTanaman != null) {
      for (int i = 0; i < daftarTanaman.size(); i++) {
        Tanaman t = daftarTanaman.get(i);
        if (t != null) {
          getSpriteTanamanById(t.id);
        }
      }
    }

    String[] icons = {
      "ui_tanam", "ui_siram", "ui_pupuk", "ui_hama", "ui_panen",
      "ui_toko", "ui_tas", "ui_gudang", "ui_pengaturan",
      "ui_akun", "ui_musik", "ui_ganti_akun", "ui_keluar_akun",
      "ui_ya", "ui_batal", "ui_tutup", "ui_prev", "ui_next",
      "ui_beli", "ui_jual", "ui_lahan", "ui_simpan", "ui_ambil",
      "ui_vol_up", "ui_vol_down", "ui_suara"
    };
    for (int i = 0; i < icons.length; i++) {
      getSpriteUi(icons[i]);
    }
  }

  PImage getSpriteTanamanById(int idTanaman) {
    if (idTanaman == 0) return getSpriteItem("bayam");
    if (idTanaman == 1) return getSpriteItem("kangkung");
    if (idTanaman == 2) return getSpriteItem("sawi");
    if (idTanaman == 3) return getSpriteItem("tomat");
    if (idTanaman == 4) return getSpriteItem("cabai");
    if (idTanaman == 5) return getSpriteItem("terong");
    if (idTanaman == 6) return getSpriteItem("stroberi");
    if (idTanaman == 7) return getSpriteItem("matahari");
    if (idTanaman == 8) return getSpriteItem("buah_naga");
    return getSpriteItem("bayam");
  }

  PImage getSpriteBenihByTipe(String tipe) {
    if (tipe == null || tipe.length() == 0) return getSpriteItem("benih_misteri");
    String low = tipe.toLowerCase();
    if (low.equals("unggul")) return getSpriteItem("benih_unggul");
    if (low.equals("langka")) return getSpriteItem("benih_langka");
    if (low.equals("misteri")) return getSpriteItem("benih_misteri");
    return getSpriteItem("benih_umum");
  }

  PImage getSpriteItem(String key) {
    if (key == null) key = "benih_misteri";
    PImage cached = cacheSprite.get("item_" + key);
    if (cached != null) return cached;

    String[] grid = getGridItem16(key);
    PImage img = renderGrid16KePImage(grid);
    cacheSprite.put("item_" + key, img);
    return img;
  }

  PImage getSpriteUi(String key) {
    if (key == null) key = "ui_pengaturan";
    PImage cached = cacheSprite.get("ui_" + key);
    if (cached != null) return cached;

    String[] grid = getGridUi16(key);
    PImage img = renderGrid16KePImage(grid);
    cacheSprite.put("ui_" + key, img);
    return img;
  }

  void gambarItem2D(String key, float cx, float cy, float ukuran) {
    PImage img = getSpriteItem(key);
    if (img == null) return;
    pushStyle();
    imageMode(CENTER);
    noSmooth();
    image(img, cx, cy, ukuran, ukuran);
    popStyle();
  }

  void gambarTanaman2D(int idTanaman, float cx, float cy, float ukuran) {
    PImage img = getSpriteTanamanById(idTanaman);
    if (img == null) return;
    pushStyle();
    imageMode(CENTER);
    noSmooth();
    image(img, cx, cy, ukuran, ukuran);
    popStyle();
  }

  void gambarBenih2D(String tipe, float cx, float cy, float ukuran) {
    PImage img = getSpriteBenihByTipe(tipe);
    if (img == null) return;
    pushStyle();
    imageMode(CENTER);
    noSmooth();
    image(img, cx, cy, ukuran, ukuran);
    popStyle();
  }

  void gambarUi2D(String key, float cx, float cy, float ukuran) {
    PImage img = getSpriteUi(key);
    if (img == null) return;
    pushStyle();
    imageMode(CENTER);
    noSmooth();
    image(img, cx, cy, ukuran, ukuran);
    popStyle();
  }

  PImage renderGrid16KePImage(String[] grid) {
    PImage img = createImage(16, 16, ARGB);
    img.loadPixels();
    for (int y = 0; y < 16; y++) {
      String row = (grid != null && y < grid.length) ? grid[y] : "................";
      for (int x = 0; x < 16; x++) {
        char ch = (x < row.length()) ? row.charAt(x) : '.';
        img.pixels[y * 16 + x] = charToPixelColor(ch);
      }
    }
    img.updatePixels();
    return img;
  }

  color charToPixelColor(char ch) {
    switch (ch) {
      case '.': return color(0, 0, 0, 0);
      case 'K': return color(28, 34, 28);       // Outline gelap pixel
      case 'W': return color(252, 252, 248);    // Putih terang
      case 'G': return color(46, 158, 68);      // Hijau daun utama
      case 'g': return color(118, 214, 102);    // Hijau daun muda / highlight
      case 'D': return color(26, 102, 46);      // Hijau tua / bayangan daun
      case 'R': return color(224, 52, 56);      // Merah cerah (tomat/stroberi/cabai)
      case 'r': return color(255, 118, 118);    // Highlight merah
      case 'O': return color(242, 148, 34);     // Oranye / emas
      case 'o': return color(255, 206, 78);     // Kuning emas terang
      case 'Y': return color(252, 214, 56);     // Kuning koin / matahari
      case 'B': return color(54, 154, 232);     // Biru air
      case 'b': return color(146, 212, 255);    // Biru muda highlight
      case 'P': return color(152, 56, 186);     // Ungu (terong / buah naga / langka)
      case 'p': return color(214, 126, 238);    // Ungu muda
      case 'S': return color(136, 88, 46);      // Coklat tanah / batang
      case 's': return color(184, 132, 82);     // Coklat muda
      case 'M': return color(92, 64, 118);      // Ungu gelap / layu
      case 'X': return color(218, 64, 58);      // Merah peringatan / tutup
      default:  return color(0, 0, 0, 0);
    }
  }

  String[] getGridItem16(String key) {
    if (key.equals("koin")) {
      return new String[] {
        ".....KKKKKK.....",
        "...KKYYYYYYKK...",
        "..KYYooooooYYK..",
        ".KYooYYYYYYooYK.",
        ".KYooYYKKYYooYK.",
        "KYYooYYKKYYooYYK",
        "KYYooYYKKYYooYYK",
        "KYYooYYKKYYooYYK",
        "KYYooYYYYYYooYYK",
        "KYYooYYYYYYooYYK",
        ".KYooYYYYYYooYK.",
        ".KYooYYYYYYooYK.",
        "..KYYooooooYYK..",
        "...KKYYYYYYKK...",
        ".....KKKKKK.....",
        "................"
      };
    }
    if (key.equals("pupuk")) {
      return new String[] {
        "....KKKKKKKK....",
        "...KSSSSSSSSK...",
        "...KsggggggSK...",
        "....KSSSSSSK....",
        "...KSSSSSSSSK...",
        "..KSSggggggSSK..",
        "..KSSgGGGGgSSK..",
        "..KSSgGGGGgSSK..",
        "..KSSggggggSSK..",
        "..KSSSSSSSSSSK..",
        "..KSSSSSSSSSSK..",
        "..KSSSSSSSSSSK..",
        "..KSSSSSSSSSSK..",
        "...KssssssssK...",
        "....KKKKKKKK....",
        "................"
      };
    }
    if (key.equals("benih_misteri")) {
      return new String[] {
        ".....KKKKKK.....",
        "...KKppppppKK...",
        "..KPppppppppPK..",
        ".KPppKKKKKKppPK.",
        ".KPpK......KpPK.",
        "KPPpK......KpPPK",
        "KPPpK.....KKpPPK",
        "KPPpp....KKppPPK",
        "KPPppppKKKpppPPK",
        "KPPppppppppppPPK",
        ".KPPppppppppPPK.",
        ".KPPppppppppPPK.",
        "..KPppppppppPK..",
        "...KKppppppKK...",
        ".....KKKKKK.....",
        "................"
      };
    }
    if (key.equals("benih_umum")) {
      return new String[] {
        ".......KK.......",
        "......KggK......",
        ".....KggGGK.....",
        "....KggGGggK....",
        "...KggGGGGGGK...",
        "..KggGGGGGGGGK..",
        "..KGGGGGGGGGGK..",
        "..KGGGGGGGGGGK..",
        "..KGGGGDDDDDDK..",
        "...KGGGDDDDDDK..",
        "....KGGDDDDDK...",
        ".....KDDDDDDK...",
        "......KKKKKK....",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("benih_unggul")) {
      return new String[] {
        ".......KK.......",
        "......KooK......",
        ".....KooOOK.....",
        "....KooOOooK....",
        "...KooOOOOOOK...",
        "..KooOOOOOOOK...",
        "..KOOOOOOOOOK...",
        "..KOOOOOOOOOK...",
        "..KOOOOOODDDK...",
        "...KOOOODDDDK...",
        "....KOOODDDK....",
        ".....KDDDDDK....",
        "......KKKKKK....",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("benih_langka")) {
      return new String[] {
        ".......KK.......",
        "......KppK......",
        ".....KppPPK.....",
        "....KppPPppK....",
        "...KppPPPPPPK...",
        "..KppPPPPPPPK...",
        "..KPPPPPPPPPK...",
        "..KPPPPPPPPPK...",
        "..KPPPPPPDDDK...",
        "...KPPPPDDDDK...",
        "....KPPPDDDK....",
        ".....KDDDDDK....",
        "......KKKKKK....",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("bayam")) {
      return new String[] {
        ".......KK.......",
        "......KSSK......",
        "....KKKSSKKK....",
        "..KKggggggggKK..",
        ".KgggGGGGGGgggK.",
        "KgggGGGGGGGGgggK",
        "KggGGGGWWGGGGggK",
        "KggGGGGWWGGGGggK",
        "KggGGGGGGGGGGggK",
        ".KggGGGGGGGGggK.",
        "..KKgDDDDDDgKK..",
        "....KKDDDDKK....",
        "......KSSK......",
        "......KSSK......",
        ".......KK.......",
        "................"
      };
    }
    if (key.equals("kangkung")) {
      return new String[] {
        ".........KKKK...",
        ".......KKggggK..",
        ".....KKggGGGGgK.",
        "...KKggGGGGGGgK.",
        "..KggGGGGGGGGgK.",
        ".KggGGggGGGGggK.",
        ".KggGGggGGGGggK.",
        "..KggGGggGGGGK..",
        "...KKggGGggKK...",
        ".....KgggKK.....",
        ".....KgggK......",
        "....KgggK.......",
        "...KgggK........",
        "..KgggK.........",
        "...KKK..........",
        "................"
      };
    }
    if (key.equals("sawi")) {
      return new String[] {
        "....KKKKKKKK....",
        "...KggggggggK...",
        "..KggGGGGGGggK..",
        "..KggGGGGGGggK..",
        "..KggGGGGGGggK..",
        "...KggGGGGggK...",
        "....KggGGggK....",
        ".....KWWWWK.....",
        ".....KWWWWK.....",
        ".....KWWWWK.....",
        ".....KWWWWK.....",
        ".....KWWWWK.....",
        ".....KWWWWK.....",
        "......KKKK......",
        "................",
        "................"
      };
    }
    if (key.equals("tomat")) {
      return new String[] {
        "......KKKKKK....",
        "....KKgGGGGgKK..",
        "...KggGGGGGGggK.",
        "....KKgKKKKgKK..",
        "...KKRRRRRRRRKK.",
        "..KRrrRRRRRRRRRK",
        "..KRrrRRRRRRRRRK",
        ".KRRRRRRRRRRRRRRK",
        ".KRRRRRRRRRRRRRRK",
        ".KRRRRRRRRRRRRRRK",
        ".KRRRRRRRRRRRRRRK",
        "..KRRRRRRRRRRRRK",
        "..KRRRRRRRRRRRRK",
        "...KKRRRRRRRRKK.",
        ".....KKKKKKKK...",
        "................"
      };
    }
    if (key.equals("cabai")) {
      return new String[] {
        "..........KKKK..",
        ".........KGGGGK.",
        "........KGGGGgK.",
        ".......KRRKGGGK.",
        "......KRRrrKK...",
        ".....KRRrrRRK...",
        "....KRRrrRRRK...",
        "...KRRrrRRRRK...",
        "..KRRrrRRRRRK...",
        "..KRRRRRRRRRK...",
        ".KRRRRRRRRRRK...",
        ".KRRRRRRRRRK....",
        ".KRRRRRRRRK.....",
        "..KRRRRRRK......",
        "...KKKKKK.......",
        "................"
      };
    }
    if (key.equals("terong")) {
      return new String[] {
        "..........KKKK..",
        "........KKgGGgK.",
        ".......KggGGGGgK",
        "........KKgKKgK.",
        ".......KppPPPPPK",
        "......KppPPPPPPK",
        ".....KppPPPPPPPK",
        "....KppPPPPPPPK.",
        "...KppPPPPPPPK..",
        "..KppPPPPPPPK...",
        "..KPPPPPPPPPK...",
        "..KPPPPPPPK.....",
        "...KPPPPPK......",
        "....KKKKK.......",
        "................",
        "................"
      };
    }
    if (key.equals("stroberi")) {
      return new String[] {
        "....KKKKKKKK....",
        "..KKgGGGGGGgKK..",
        "...KKgKKKKgKK...",
        "..KRRRRRRRRRRK..",
        ".KRRrrRRRRRRrrRK",
        ".KRRRRoRRRRRoRRK",
        ".KRRRRRRRRRRRRRK",
        ".KRRRoRRRRRRRoRK",
        ".KRRRRRRRRRRRRRK",
        "..KRRRoRRRRRoRK.",
        "..KRRRRRRRRRRRK.",
        "...KRRRRRRRRRK..",
        "....KRRRRRRRK...",
        ".....KRRRRRK....",
        "......KRRRK.....",
        ".......KKK......"
      };
    }
    if (key.equals("matahari")) {
      return new String[] {
        ".....KKKKKKKK...",
        "...KKooooooooKK.",
        "..KooYYYYYYYYooK",
        ".KooYYSSSSSSYYooK",
        ".KooYSSSSSSSSYooK",
        "KooYYSSSSSSSSYYooK",
        "KooYYSSSSSSSSYYooK",
        "KooYYSSSSSSSSYYooK",
        ".KooYYSSSSSSYYooK",
        ".KooYYYYYYYYYYooK",
        "..KooYYYYYYYYooK",
        "...KKooooooooKK.",
        ".....KKKKKKKK...",
        ".......KSSK.....",
        "......KGGSSK....",
        ".......KKKK....."
      };
    }
    if (key.equals("buah_naga")) {
      return new String[] {
        ".....KKKKKKKK...",
        "...KKppPPPPppKK.",
        "..KppPPPPPPPPppK",
        ".KppPPggPPggPPppK",
        ".KPPPPPPPPPPPPPPK",
        "KPPPPPPPPPPPPPPPK",
        "KPPPppPPPPPPppPPK",
        "KPPPppPPPPPPppPPK",
        "KPPPPPPPPPPPPPPPK",
        ".KPPPPPPPPPPPPPPK",
        ".KppPPggPPggPPppK",
        "..KppPPPPPPPPppK",
        "...KKppPPPPppKK.",
        ".....KKKKKKKK...",
        "................",
        "................"
      };
    }
    return getGridItem16("benih_misteri");
  }

  String[] getGridUi16(String key) {
    if (key.equals("ui_tanam")) {
      return new String[] {
        ".......KK.......",
        "......KggK......",
        ".....KggGGK.....",
        "....KggGGggK....",
        "...KggGGGGGGK...",
        "..KggGGGGGGGGK..",
        "..KGGGGGGGGGGK..",
        "..KGGGGDDDDDDK..",
        "...KGGGDDDDDDK..",
        "....KGGDDDDDK...",
        ".....KDDDDDDK...",
        "......KKKKKK....",
        "................",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_siram")) {
      return new String[] {
        ".......KK.......",
        "......KbbK......",
        ".....KbbBBK.....",
        "....KbbBBbbK....",
        "...KbbBBBBBBK...",
        "..KbbBBBBBBBBK..",
        "..KBBBBBBBBBBK..",
        "..KBBBBBBDDDDK..",
        "..KBBBBBBDDDDK..",
        "...KBBBBDDDDK...",
        "....KBBDDDDK....",
        ".....KDDDDK.....",
        "......KKKK......",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_pupuk")) {
      return getGridItem16("pupuk");
    }
    if (key.equals("ui_hama")) {
      return new String[] {
        "....KK....KK....",
        ".....KK..KK.....",
        "......KKKK......",
        "....KKKKKKKK....",
        "...KSSSSSSSSK...",
        "..KSSKKKKKKSSK..",
        ".KSSSSSSSSSSSSK.",
        "..KSSSSSSSSSSK..",
        ".KSSKSSSSSSKSSK.",
        "KSS.KSSSSSSK.SSK",
        "....KSSSSSSK....",
        "...KSSK..KSSK...",
        "..KSSK....KSSK..",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_panen")) {
      return new String[] {
        "................",
        "......KKKKKK....",
        "....KKSSSSSSKK..",
        "...KSSK....KSSK.",
        "..KSSK......KSSK",
        ".KKKKKKKKKKKKKKKK",
        ".KssssssssssssssK",
        ".KSSoSSoSSoSSoSSK",
        ".KssssssssssssssK",
        "..KSSSSSSSSSSSSK",
        "..KSSSSSSSSSSSSK",
        "...KssssssssssK.",
        "....KKKKKKKKKK..",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_toko")) {
      return new String[] {
        "................",
        "..KKKKKKKKKKKK..",
        ".KRRRRRRRRRRRRK.",
        "KRRWWKKWWKKWWWRK",
        "KRRWWKKWWKKWWWRK",
        "KRRRRRRRRRRRRRRK",
        ".KKKKKKKKKKKKKK.",
        "..KSSSSSSSSSSK..",
        "..KSSYYYYYYSSK..",
        "..KSSYYKKYYSSK..",
        "..KSSYYYYYYSSK..",
        "..KSSSSSSSSSSK..",
        "..KKKKKKKKKKKK..",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_tas")) {
      return new String[] {
        ".....KKKKKK.....",
        "....KSS..SSK....",
        "....KSS..SSK....",
        "..KKKKKKKKKKKK..",
        ".KSSSSSSSSSSSSK.",
        ".KSSssssssssSSK.",
        ".KSSssYYYYssSSK.",
        ".KSSssssssssSSK.",
        ".KSSSSSSSSSSSSK.",
        ".KSSSSSSSSSSSSK.",
        ".KSSSSSSSSSSSSK.",
        ".KSSSSSSSSSSSSK.",
        "..KKKKKKKKKKKK..",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_gudang")) {
      return new String[] {
        ".......KK.......",
        ".....KKRRKK.....",
        "...KKRRRRRRKK...",
        ".KKRRRRRRRRRRKK.",
        "KRRRRRRRRRRRRRRK",
        "KSSKKKKKKKKKKSSK",
        "KSSKssssssssKSSK",
        "KSSKssssssssKSSK",
        "KSSKssssssssKSSK",
        "KSSKssssssssKSSK",
        "KSSKssssssssKSSK",
        "KSSKKKKKKKKKKSSK",
        ".KKKKKKKKKKKKKK.",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_pengaturan")) {
      return new String[] {
        "......KKKK......",
        ".....KWWWWK.....",
        "...KKWKKKKWKK...",
        "..KWWK....KWWK..",
        ".KWWK......KWWK.",
        "KWWK........KWWK",
        "KWWK........KWWK",
        ".KWWK......KWWK.",
        "..KWWK....KWWK..",
        "...KKWKKKKWKK...",
        ".....KWWWWK.....",
        "......KKKK......",
        "................",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_akun")) {
      return new String[] {
        ".....KKKKKK.....",
        "....KbbbbbbK....",
        "....KbbbbbbK....",
        ".....KKKKKK.....",
        "...KKKKKKKKKK...",
        "..KbbbbbbbbbbK..",
        "..KbbbbbbbbbbK..",
        "..KbbbbbbbbbbK..",
        "..KbbbbbbbbbbK..",
        "...KKKKKKKKKK...",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_musik")) {
      return new String[] {
        ".......KKKKKK...",
        ".......KbbbbK...",
        ".......KbbbbK...",
        ".......KbbbbK...",
        ".......KbbbbK...",
        ".......KbbbbK...",
        ".......KbbbbK...",
        ".....KKKKbbbK...",
        "...KKbbbbbbbK...",
        "...KbbbbbbbbK...",
        "...KKbbbbbbKK...",
        ".....KKKKKK.....",
        "................",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_ganti_akun")) {
      return new String[] {
        "....KKKKKK......",
        "..KKooooooKK....",
        ".KooK....KooK...",
        ".KooK......KK...",
        "..KK......KooK..",
        ".........KooK...",
        "........KooK....",
        ".......KooK.....",
        "......KooK......",
        ".....KooK.......",
        "....KooK........",
        "....KKKK........",
        "................",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_keluar_akun")) {
      return new String[] {
        "...KKKKKKKKKK...",
        "...KSSSSSSSSK...",
        "...KSS....SSK...",
        "...KSS.KK.SSK...",
        "...KSS.KK.SSK...",
        "...KSS.KK.SSK...",
        "...KSS.KK.SSK...",
        "...KSS....SSK...",
        "...KSSSSSSSSK...",
        "...KKKKKKKKKK...",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_ya")) {
      return new String[] {
        "................",
        ".............KK.",
        "............KggK",
        "...........KggGK",
        "..........KggGGK",
        ".........KggGGGK",
        "...KK...KggGGGK.",
        "..KggK.KggGGGK..",
        "...KggKggGGGK...",
        "....KggGGGK.....",
        ".....KGGGK......",
        "......KKK.......",
        "................",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_batal") || key.equals("ui_tutup")) {
      return new String[] {
        "................",
        "...KK........KK.",
        "....KXX....XXK..",
        ".....KXX..XXK...",
        "......KXXXXK....",
        ".......KXXK.....",
        "......KXXXXK....",
        ".....KXX..XXK...",
        "....KXX....XXK..",
        "...KK........KK.",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_prev")) {
      return new String[] {
        "........KK......",
        ".......KbbK.....",
        "......KbbBK.....",
        ".....KbbBBK.....",
        "....KbbBBBK.....",
        "...KbbBBBBK.....",
        "....KbbBBBK.....",
        ".....KbbBBK.....",
        "......KbbBK.....",
        ".......KbbK.....",
        "........KK......",
        "................",
        "................",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_next")) {
      return new String[] {
        "......KK........",
        ".....KbbK.......",
        ".....KBBbbK.....",
        ".....KBBBbbK....",
        ".....KBBBBbbK...",
        ".....KBBBBbbK...",
        ".....KBBBbbK....",
        ".....KBBbbK.....",
        ".....KbbK.......",
        "......KK........",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_beli")) {
      return getGridItem16("koin");
    }
    if (key.equals("ui_jual")) {
      return new String[] {
        "....KKKKKKKK....",
        "...KooooooooK...",
        "..KooYYYYYYooK..",
        "..KooYYooYYooK..",
        "..KooYYooYYooK..",
        "..KooYYYYYYooK..",
        "..KooYYYYYYooK..",
        "..KooYYYYYYooK..",
        "...KooooooooK...",
        "....KKKKKKKK....",
        ".....KggggK.....",
        "......KKKK......",
        "................",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_lahan")) {
      return new String[] {
        "................",
        "..KKKKKKKKKKKK..",
        ".KggggggggggggK.",
        ".KggGGGGGGGGggK.",
        "..KKKKKKKKKKKK..",
        "..KSSSSSSSSSSK..",
        "..KSSssssssSSK..",
        "..KSSSSSSSSSSK..",
        "..KSSssssssSSK..",
        "..KSSSSSSSSSSK..",
        "..KKKKKKKKKKKK..",
        "................",
        "................",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_simpan")) {
      return new String[] {
        "..KKKKKKKKKKKK..",
        ".KbbbbbbbbbbbbK.",
        ".KbbWWWWWWWWbbK.",
        ".KbbWWWWWWWWbbK.",
        ".KbbbbbbbbbbbbK.",
        ".KbbbbbbbbbbbbK.",
        ".KbbbbKKKKbbbbK.",
        ".KbbbbKWWKbbbbK.",
        ".KbbbbKWWKbbbbK.",
        ".KbbbbKWWKbbbbK.",
        "..KKKKKKKKKKKK..",
        "................",
        "................",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_ambil")) {
      return new String[] {
        "......KKKK......",
        "......KggK......",
        "......KggK......",
        "......KggK......",
        "....KKKggKKK....",
        ".....KgggGK.....",
        "......KggK......",
        ".......KK.......",
        "..KKKKKKKKKKKK..",
        "..KssssssssssK..",
        "..KKKKKKKKKKKK..",
        "................",
        "................",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_vol_up")) {
      return new String[] {
        "......KK...KK...",
        ".....KbbK..KK...",
        "...KKbbbK.KKKK..",
        "..KbbbbbbK.KK...",
        "..KbbbbbbK.KK...",
        "...KKbbbK.......",
        ".....KbbK.......",
        "......KK........",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_vol_down")) {
      return new String[] {
        "......KK........",
        ".....KbbK.......",
        "...KKbbbK.......",
        "..KbbbbbbK.KKKK.",
        "..KbbbbbbK......",
        "...KKbbbK.......",
        ".....KbbK.......",
        "......KK........",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................"
      };
    }
    if (key.equals("ui_suara")) {
      return new String[] {
        "......KK...KK...",
        ".....KbbK.KooK..",
        "...KKbbbK.KooK..",
        "..KbbbbbbKKooK..",
        "..KbbbbbbKKooK..",
        "...KKbbbK.KooK..",
        ".....KbbK.KooK..",
        "......KK...KK...",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................"
      };
    }
    return getGridUi16("ui_pengaturan");
  }
}
