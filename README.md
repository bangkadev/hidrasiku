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
├── hidrasiku_app/                  # Proyek lengkap aplikasi Flutter HidrasiKu (Web, Android, iOS, Desktop)
│   ├── assets/images/
│   │   └── hidrasiku_logo.png      # Logo resmi HidrasiKu (512x512 PNG)
│   ├── lib/
│   │   ├── main.dart               # Titik masuk main() & pencatat waktu inisialisasi
│   │   ├── hidrasiku_app.dart      # Konfigurasi MaterialApp, tema warna, header logo, & 3 Tab uji
│   │   ├── ui/theme/
│   │   │   └── app_theme.dart      # Sistem tema instrumen hairline & target sentuh 48dp
│   │   ├── models/
│   │   │   └── experiment_metrics.dart    # Pengukur klik, memori, build(), & log konsol
│   │   └── widgets/
│   │       ├── hydration_vessel_gauge.dart    # CustomPainter gelas ukur 2.000 ml & 8 segmen gelas
│   │       ├── telemetry_widgets.dart         # Grid telemetri tabular & terminal log (+ tombol Salin)
│   │       ├── stateless_hydration_tab.dart   # Kondisi A: StatelessWidget + garis RAM oranye & Simulasi 5x
│   │       ├── stateful_hydration_tab.dart    # Kondisi B: StatefulWidget + setState() & koreksi -250 ml
│   │       └── experiment_summary_tab.dart    # Tabel perbandingan real-time & inspektor Hot Reload
│   ├── test/
│   │   └── widget_test.dart        # Pengujian otomatis eksperimen & alur UX terpandu
│   └── pubspec.yaml
├── dokumentasi_eksperimen/
│   ├── panduan_menjalankan_eksperimen.md  # SOP langkah demi langkah
│   ├── lembar_pencatatan_hasil.md         # Tabel hasil pengamatan & log konsol
│   ├── dartpad_single_file.dart           # Versi 1 file siap tempel ke DartPad / FlutLab
│   └── ss1..ss5_*.png                     # 5 tangkapan layar asli hasil eksperimen
├── laporan/
│   ├── laporan_kelompok_11.md             # Draf laporan lengkap (Markdown)
│   ├── laporan_kelompok_11.html           # Template cetak A4 berlogo siap ekspor PDF (<= 6 hal)
│   └── DRAFT_Laporan_Kelompok_11.pdf      # Pratinjau PDF (4 halaman + 4 gambar eksperimen)
└── video/
    └── naskah_video_10_15_menit.md        # Rundown & skrip bicara seluruh anggota (10-15 mnt)
```

---

## Cara Menjalankan Aplikasi Eksperimen

### 1. Menggunakan Flutter SDK Lokal (VS Code / Android Studio)
```bash
cd hidrasiku_app
flutter pub get
flutter test            # Verifikasi otomatis skenario Stateless vs Stateful & alur UX
flutter run -d chrome   # Atau `flutter run` untuk perangkat Android / Emulator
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
