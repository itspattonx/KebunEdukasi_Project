# Riwayat Update & Changelog Kebun Edukasi (v0.9.6)

## [Tahap 11 / v0.9.6] - Musik Latar Kebun, Tombol Pengaturan Gameplay & Pemisahan Tab Akun/Musik
- **Musik & Suara Latar Bertema Kebun**:
  * Menambahkan sistem audio latar (`AudioManager.pde`) bertema kebun yang lembut dan menenangkan (`data/audio/kebun_ambient.wav`) dengan fallback sintesis nada pentatonik lembut apabila perangkat audio eksternal tidak tersedia atau memicu error.
  * Berjalan mulus di layar penuh maupun saat perpindahan layar tanpa mengganggu performa atau memicu crash.
- **Tombol Pengaturan di Kanan Atas Layar Gameplay**:
  * Menambahkan tombol **"Pengaturan"** di pojok kanan atas layar gameplay dengan gaya visual dan penskalaan proporsional yang selaras dengan tombol **"Pengaturan"** di layar awal, serta ditempatkan rapi di atas panel Ensiklopedia Mini tanpa menabrak notifikasi.
- **Pemisahan Bagian Akun & Musik di Dalam Menu Pengaturan**:
  * Memisahkan secara jelas tab/bagian **"Akun"** dan **"Musik"** di dalam modal Pengaturan.
  * Bagian **"Akun"** memuat informasi profil aktif, riwayat progres, serta tombol **"Ganti Akun"** dan **"Keluar Akun"**.
  * Bagian **"Musik"** memuat tombol/toggle **Nyala / Mati** musik latar, kontrol **Volume Musik** (`0% - 100%`), serta toggle **Efek Suara** yang merespons langsung secara real-time.
- **Kompatibilitas, Persistensi & Aturan Versi v0.9.6**:
  * Menyimpan preferensi musik/suara (`data/saves/audio_prefs.json` serta sinkron dengan data akun) agar konsisten saat berpindah layar maupun sesi berikutnya.
  * Label versi `v0.9.6` tetap hanya tampil di pojok kanan bawah pada UI awal sebelum masuk ke gameplay.

## [Tahap 10 / v0.9.5] - Fullscreen Penuh, Skala UI Otomatis & Konfirmasi ESC
- Mode fullscreen penuh tanpa title bar maupun taskbar sejak game dibuka, penyesuaian ukuran layar otomatis dengan monitor pengguna, penskalaan seluruh elemen UI sejak pertama kali buka game, serta fitur tombol ESC dengan menu pilihan keluar atau tetap di game.

## [Tahap 9 / v0.9.4] - Indikator Pupuk, Tas/Gudang Lanjutan & Siklus 5 Waktu
- Indikator pupuk minimalis tanpa buka Tas, benih & pupuk masuk ke 12 slot Tas dengan stacking khusus per tipe benih, sistem pupuk 5 kali pakai berbasis persentase, serta siklus 5 waktu (Pagi, Siang, Sore, Malam, Tengah Malam) dengan pergerakan matahari & bulan mulus dari kiri ke kanan.

## [Tahap 8 / v0.9.3] - Stabilitas & Pengayaan Awal
- Perbaikan edge case, sinkronisasi Tas 12 slot & Gudang 100 slot, konsistensi alur benih misteri & save/load akun, serta penambahan indikator kondisi cepat, catatan edukasi tanaman, dan konfirmasi aksi berisiko.

## [Tahap 7 / v0.9.2] - Label Versi Khusus UI Awal
- Menampilkan label versi `v0.9.2` hanya pada UI awal sebelum masuk ke gameplay di pojok kanan bawah, serta menghapus tampilan versi di bagian lain.

## [Tahap 6 / v0.9.1] - Sistem Gudang 100 Slot & Stacking
- Penyesuaian sistem Gudang menjadi 100 slot dengan mekanik stacking item sejenis pada slot yang sama (berbeda dari sistem Tas).

## [Tahap 5] - UI Tas 12 Slot, Gudang Awal & Benih Misteri Bertahap
- UI Tas 12 slot non-stacking per panen, penambahan sistem Gudang persisten, serta alur beli benih misteri bertahap (tipe benih terungkap saat dibeli, jenis tanaman terungkap saat ditanam).

## [Tahap 4] - Persistensi Akun & Tipe Benih
- Penguatan penyimpanan data akun dan pengenalan tipe benih dengan tingkat kelangkaan bertingkat.

## [Tahap 3] - Tas, Toko & Pembukaan Petak
- Integrasi inventaris/Tas, Toko untuk jual-beli serta buka petak lahan (1-9), dan pengayaan gameplay/balancing lanjutan.

## [Tahap 2] - Alur Akun, Start Screen & Pengaturan
- Penyesuaian alur masuk berdasarkan status akun (layar buat/masuk akun vs Start Screen "KEBUN EDUKASI" dengan tombol "Mulai") serta penambahan menu Pengaturan ("Ganti Akun" dan "Keluar Akun").

## [Tahap 1] - Mekanik Perawatan & Tombol Bawah
- Mekanik perawatan tanaman (air, nutrisi, kesehatan, progres tumbuh, hama/layu) berjalan per siklus/waktu, dilengkapi tombol aksi bawah yang minimalis dan proporsional serta penghapusan UI akun/keluar akun di baris bawah.
