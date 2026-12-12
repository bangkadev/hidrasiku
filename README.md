# HidrasiKu — Studi Praktikal Eksperimen Kelompok 11

**Mata Kuliah:** Pemrograman Bergerak  
**Kelompok:** Kelompok 11  
**Topik:** Membangun Aplikasi Pertama dengan Flutter  
**Batas Pengumpulan:** Minggu, 13 Desember 2026 pukul 23:59 WIB

Repositori ini berisi seluruh perangkat eksperimen praktis **Kelompok 11** menggunakan studi kasus aplikasi **HidrasiKu** (Pencatat Minum Air Harian) untuk menguji dan membandingkan:
1. **Eksperimen 1 (Arsitektur Widget):** Perilaku pembaruan UI, memori RAM, dan frekuensi pemanggilan `build()` antara **`StatelessWidget` (Kondisi A)** vs **`StatefulWidget` + `setState()` (Kondisi B)**.
2. **Eksperimen 2 (Siklus Pengembangan):** Pengaruh **`Hot Reload` (Kondisi A)** vs **`Hot Restart` (Kondisi B)** terhadap pembaruan tema aplikasi dan ketahanan data *state* aktif di memori.

---

## Struktur Folder Repositori

```text
pemrograman_bergerak_kelompok11/
├── hidrasiku_app/                  # Proyek utama aplikasi Flutter HidrasiKu
│   ├── lib/
│   │   ├── main.dart               # Titik masuk main() & pencatat waktu inisialisasi
│   │   ├── hidrasiku_app.dart      # Konfigurasi MaterialApp, tema warna, & 3 Tab uji
│   │   ├── models/
│   │   │   └── experiment_metrics.dart    # Pengukur klik, memori, build(), & log konsol
│   │   └── widgets/
│   │       ├── stateless_hydration_tab.dart   # Kondisi A: Implementasi StatelessWidget
│   │       ├── stateful_hydration_tab.dart    # Kondisi B: Implementasi StatefulWidget
│   │       └── experiment_summary_tab.dart    # Tabel perbandingan real-time & log
│   ├── test/
│   │   └── widget_test.dart        # Pengujian otomatis (automated reproducibility test)
│   └── pubspec.yaml
├── dokumentasi_eksperimen/
│   ├── panduan_menjalankan_eksperimen.md  # SOP langkah demi langkah & daftar screenshot
│   ├── lembar_pencatatan_hasil.md         # Tabel hasil pengamatan & log konsol
│   └── dartpad_single_file.dart           # Versi 1 file siap tempel ke DartPad / FlutLab
├── laporan/
│   ├── laporan_kelompok_11.md             # Draf laporan lengkap (Markdown)
│   ├── laporan_kelompok_11.html           # Template cetak A4 siap ekspor PDF (<= 6 hal)
│   └── DRAFT_Laporan_Kelompok_11.pdf      # Pratinjau PDF (3-5 halaman)
└── video/
    └── naskah_video_10_15_menit.md        # Rundown & skrip bicara seluruh anggota (10-15 mnt)
```

---

## Cara Menjalankan Aplikasi Eksperimen

### 1. Menggunakan Flutter SDK Lokal (VS Code / Android Studio)
```bash
cd hidrasiku_app
flutter create .        # Membuat folder runner platform (jangan gunakan --overwrite)
flutter pub get
flutter test            # Opsional: verifikasi otomatis skenario Stateless vs Stateful
flutter run
```

### 2. Menggunakan Browser Tanpa Instalasi (DartPad / FlutLab)
* Buka https://dartpad.dev atau https://flutlab.io.
* Salin isi file `dokumentasi_eksperimen/dartpad_single_file.dart` ke editor `main.dart`, lalu klik **Run**.

---

## Checklist Sebelum Submit ke LMS (Wajib Dicek Seluruh Anggota!)

- [ ] Isi **Nama Lengkap & NIM** seluruh anggota Kelompok 11 pada `laporan/laporan_kelompok_11.html` (atau `.md`).
- [ ] Jalankan aplikasi sesuai `dokumentasi_eksperimen/panduan_menjalankan_eksperimen.md` dan tempelkan **4 screenshot asli** ke dalam laporan.
- [ ] Rekam video berdurasi **10–15 menit** (semua anggota tampil/berbicara menyebutkan nama & peran, wajib *live demo* aplikasi).
- [ ] Upload video ke **YouTube (Unlisted)** atau **Google Drive ("Siapa saja yang memiliki link dapat melihat")**, lalu tes buka link di mode *Incognito*.
- [ ] Tempelkan **link video** ke dalam laporan, cetak sebagai **PDF (pastikan maksimal 6 halaman)**.
- [ ] **Setiap anggota kelompok mengunggah file PDF dan link video yang sama** di akun LMS masing-masing sebelum **Minggu, 13 Desember 2026 pukul 23:59 WIB**.
