# Riwayat Update & Changelog Kebun Edukasi

Dokumen ini mencatat perjalanan pengembangan **Kebun Edukasi** (game simulasi pertumbuhan tanaman 2D berbasis Processing / `.pde`) mulai dari fondasi awal hingga rilis stabil saat ini, serta rencana pembaruan berikutnya.

> **Catatan Standar Paket Rilis:** Setiap pembaruan/iterasi proyek disusun sebagai paket arsip `.zip` lengkap siap ekstrak beserta struktur direktori dan asetnya.

---

## [Rencana Berikutnya / v1.0.0] - Rilis Major Visual & Animasi Langit
- **Penggantian Simbol Tombol UI (Kecuali Tombol "Mulai")**:
  - Seluruh simbol/ikon tombol antarmuka diganti dengan simbol visual yang lebih konsisten dan jelas, dengan pengecualian khusus pada tombol **"Mulai"** agar tetap mempertahankan identitas utama layar awal.
- **Sprite Item 2D Pixel Art Menyeluruh**:
  - Seluruh item (benih, pupuk, hasil panen, maupun item pendukung lainnya) menggunakan sprite 2D pixel art yang lengkap tanpa pengecualian.
- **Animasi Matahari & Bulan Lebih Halus**:
  - Penyempurnaan interpolasi dan transisi pergerakan matahari serta bulan melintasi langit sepanjang siklus waktu agar terasa lebih mulus.

---

## [Rencana Berikutnya / v0.9.9] - Penataan Tas Drag-and-Drop, Audit Kode & Optimasi Performa
- **Drag-and-Drop Item di Tas (12 Slot)**:
  - Memungkinkan pemain menggeser dan mengatur ulang posisi item secara langsung menggunakan *drag-and-drop* di dalam inventaris Tas 12 slot.
- **Audit Error Kode & Optimasi Performa**:
  - Pemeriksaan menyeluruh terhadap potensi bug, *edge case*, alur *state*, serta pengoptimalan performa *rendering* dan manajemen memori agar *frame rate* tetap stabil saat bermain dalam durasi panjang.

---

## [Tahap 11 / v0.9.6] - Musik Latar Kebun, Tombol Pengaturan Gameplay & Pemisahan Tab Akun/Musik
- **Musik & Suara Latar Bertema Kebun**:
  - Menambahkan sistem audio latar (`AudioManager.pde`) bertema kebun yang lembut dan menenangkan (`data/audio/kebun_ambient.wav`) dengan *fallback* sintesis nada pentatonik lembut apabila perangkat audio eksternal tidak tersedia atau memicu *error*.
  - Berjalan mulus di mode layar penuh maupun saat perpindahan layar tanpa mengganggu performa atau memicu *crash*.
- **Tombol Pengaturan di Kanan Atas Layar Gameplay**:
  - Menambahkan tombol **"Pengaturan"** di pojok kanan atas layar *gameplay* dengan gaya visual dan penskalaan proporsional yang selaras dengan tombol **"Pengaturan"** di layar awal, serta ditempatkan rapi di atas panel Ensiklopedia Mini tanpa menabrak notifikasi.
- **Pemisahan Bagian Akun & Musik di Dalam Menu Pengaturan**:
  - Memisahkan secara jelas tab/bagian **"Akun"** dan **"Musik"** di dalam modal Pengaturan.
  - Bagian **"Akun"** memuat informasi profil aktif, riwayat progres, serta tombol **"Ganti Akun"** dan **"Keluar Akun"**.
  - Bagian **"Musik"** memuat tombol/toggle **Nyala / Mati** musik latar, kontrol **Volume Musik** (`0% - 100%`), serta toggle **Efek Suara** yang merespons langsung secara *real-time*.
- **Kompatibilitas, Persistensi & Aturan Versi v0.9.6**:
  - Menyimpan preferensi musik/suara (`data/saves/audio_prefs.json` serta sinkron dengan data akun) agar konsisten saat berpindah layar maupun sesi berikutnya.
  - Label versi `v0.9.6` tetap hanya tampil di pojok kanan bawah pada UI awal sebelum masuk ke *gameplay*.

---

## [Tahap 10 / v0.9.5] - Fullscreen Penuh, Skala UI Otomatis & Konfirmasi ESC
- **Layar Penuh Tanpa Bingkai OS**: Mode *borderless fullscreen* penuh tanpa *title bar* maupun *taskbar* sejak game dibuka.
- **Responsivitas & Skala UI**: Penyesuaian ukuran layar otomatis dengan resolusi monitor pengguna serta penskalaan seluruh elemen UI (panel, tombol, dan penghitung sumber daya di layar) sejak awal permainan.
- **Konfirmasi Keluar via ESC**: Penambahan menu konfirmasi saat menekan tombol `ESC` dengan pilihan untuk keluar atau tetap berada di dalam game.

---

## [Tahap 9 / v0.9.4] - Indikator Pupuk, Tas/Gudang Lanjutan & Siklus 5 Waktu
- **Indikator Pupuk Langsung**: Menampilkan indikator status pupuk secara minimalis di layar tanpa harus membuka Tas.
- **Penyempurnaan Tas & Gudang**: Benih dan pupuk masuk ke 12 slot Tas dengan mekanik *stacking* khusus per tipe benih, serta sistem pupuk 5 kali pakai berbasis persentase.
- **Siklus 5 Waktu**: Pergantian fase waktu (Pagi, Siang, Sore, Malam, Tengah Malam) lengkap dengan pergerakan matahari dan bulan yang mulus dari kiri ke kanan.

---

## [Tahap 8 / v0.9.3] - Stabilitas & Pengayaan Awal
- **Perbaikan *Edge Case* & Sinkronisasi**: Menangani kasus tepi (*edge case*) dan menjaga sinkronisasi antara Tas (12 slot) dan Gudang (100 slot).
- **Konsistensi Data & Progres**: Menyelaraskan alur benih misteri serta proses *save/load* data akun.
- **Bantuan Pemain**: Penambahan indikator kondisi cepat, catatan edukasi tanaman, serta dialog konfirmasi untuk aksi berisiko.

---

## [Tahap 7 / v0.9.2] - Label Versi Khusus UI Awal
- Menampilkan label versi `v0.9.2` hanya di pojok kanan bawah pada UI awal sebelum masuk ke *gameplay*, sekaligus membersihkan tampilan label versi di bagian layar lainnya.

---

## [Tahap 6 / v0.9.1] - Sistem Gudang 100 Slot & Stacking
- Mengembangkan kapasitas Gudang menjadi 100 slot dengan fitur *stacking* untuk item sejenis pada satu slot yang sama (dibedakan dari aturan penyimpanan di Tas).

---

## [Tahap 5] - UI Tas 12 Slot, Gudang Awal & Benih Misteri Bertahap
- Menghadirkan antarmuka Tas 12 slot (*non-stacking* per hasil panen) dan sistem penyimpanan Gudang persisten.
- Memperkenalkan alur benih misteri bertahap: tipe benih terungkap saat dibeli, sedangkan jenis tanaman spesifik terungkap saat ditanam.

---

## [Tahap 4] - Persistensi Akun & Tipe Benih
- Memperkuat penyimpanan data akun antar sesi serta menambahkan variasi tipe benih dengan tingkat kelangkaan bertingkat.

---

## [Tahap 3] - Tas, Toko & Pembukaan Petak
- Mengintegrasikan inventaris/Tas dan Toko untuk jual-beli item serta membuka petak lahan (1–9), disertai penyesuaian *balancing* dan pengayaan *gameplay*.

---

## [Tahap 2] - Alur Akun, Start Screen & Pengaturan
- Mengatur alur masuk berdasarkan status akun (layar buat/masuk akun vs *Start Screen* **"KEBUN EDUKASI"** dengan tombol **"Mulai"**) serta menambahkan menu Pengaturan (**"Ganti Akun"** dan **"Keluar Akun"**).

---

## [Tahap 1] - Mekanik Perawatan & Tombol Bawah
- Membangun mekanik inti perawatan tanaman (air, nutrisi, kesehatan, progres tumbuh, serta hama/layu) yang berjalan per siklus/waktu.
- Menyusun bilah tombol aksi bawah yang ringkas dan proporsional serta menghapus kontrol akun/keluar akun dari baris bawah.
