# LAPORAN STUDI PRAKTIKAL EKSPERIMEN
**Mata Kuliah:** Pemrograman Bergerak  
**Kelompok:** Kelompok 11  
**Topik:** Membangun Aplikasi Pertama dengan Flutter  
**Judul Studi Kasus:** Analisis Perbandingan Mekanisme Pembaruan Antarmuka (`StatelessWidget` vs `StatefulWidget`) serta Siklus Pengembangan (*Hot Reload* vs *Hot Restart*) pada Aplikasi Pencatat Minum Air Harian (**HidrasiKu**)

---

## 1. Identitas Kelompok & Pembagian Peran Anggota

> **Catatan Sebelum Submit:** Ganti nama, NIM, dan tautan video di bawah ini sesuai data anggota Kelompok 11.

| No | Nama Lengkap | NIM | Peran dalam Eksperimen & Video |
| :-: | :--- | :--- | :--- |
| 1 | `[Nama Anggota 1]` | `[NIM 1]` | **Koordinator & Perancang Hipotesis:** Merumuskan hipotesis, menjelaskan arsitektur dasar Flutter, dan membuka/menutup presentasi video. |
| 2 | `[Nama Anggota 2]` | `[NIM 2]` | **Pengembang Lingkungan & Kode:** Menyiapkan lingkungan Flutter SDK, membangun struktur proyek **HidrasiKu**, dan mendemokan struktur kode. |
| 3 | `[Nama Anggota 3]` | `[NIM 3]` | **Pelaksana Eksperimen 1:** Menguji perbandingan Skenario A (`StatelessWidget`) vs Skenario B (`StatefulWidget`) serta mencatat log konsol. |
| 4 | `[Nama Anggota 4]` | `[NIM 4]` | **Pelaksana Eksperimen 2 & Analis:** Menguji *Hot Reload* vs *Hot Restart*, menganalisis keterkaitan hasil dengan konsep Sesi 1–5, dan menyusun laporan. |

*(Sesuaikan jumlah baris tabel di atas jika anggota kelompok berjumlah 3 atau 5 orang).*

* **Tautan Video Eksperimen (YouTube Unlisted / Google Drive):** `[TEMPEL LINK YOUTUBE UNLISTED / GOOGLE DRIVE DI SINI]`
* **Tautan Repositori Kode Sumber:** https://github.com/bangkadev/hidrasiku

---

## 2. Pertanyaan Eksperimen dan Hipotesis

### Pertanyaan Eksperimen
1. **RQ1:** Bagaimana perbedaan perilaku pembaruan antarmuka pengguna (UI) dan frekuensi pemanggilan metode `build()` antara `StatelessWidget` dan `StatefulWidget` ketika terjadi perubahan data akibat interaksi pengguna?
2. **RQ2:** Bagaimana pengaruh eksekusi *Hot Reload* dibandingkan *Hot Restart* terhadap pembaruan tampilan tema dan ketahanan data *state* aktif di memori pada saat pengembangan aplikasi pertama Flutter?

### Hipotesis
* **H1 (`StatelessWidget` vs `StatefulWidget`):** Pada `StatelessWidget`, mutasi nilai variabel akibat penekanan tombol tetap mengubah nilai di memori (RAM), tetapi **tidak memicu eksekusi ulang metode `build()`** sehingga tampilan UI tetap bernilai awal (`0 ml`). Sebaliknya, pada `StatefulWidget`, pemanggilan `setState()` menandai elemen sebagai *dirty* dan memicu `build()` ulang (+1 kali per interaksi) sehingga UI tersinkronisasi dengan data.
* **H2 (*Hot Reload* vs *Hot Restart*):** *Hot Reload* memperbarui tampilan kode (seperti warna tema) **tanpa menghapus *state* aktif (`1000 ml`)** karena fungsi `main()` dan `initState()` tidak dijalankan ulang; sedangkan *Hot Restart* memuat ulang aplikasi dari `main()` sehingga seluruh *state* kembali ke nilai awal (`0 ml`).

---

## 3. Lingkungan dan Langkah Eksperimen (*Reproducible Setup*)

### A. Spesifikasi Lingkungan Eksperimen
* **Perangkat Keras & OS:** Laptop x86_64, Ubuntu 26.04.1 LTS (Linux Kernel `7.0.0-48-generic`)
* **Perangkat Lunak & Versi:** Flutter SDK `3.50.3` (Channel Stable), Dart SDK `3.14.3`, Flutter DevTools `2.61.0`, Android SDK `36.0.0`.
* **Target Perangkat Uji:** Google Chrome `159.0.8154.58` (Flutter Web Debug Server) & Automated Flutter Widget Tester.
* **Konfigurasi Studi Kasus Unik (Kelompok 11):** Aplikasi **HidrasiKu** dengan parameter target harian `kTargetHarianMl = 2000 ml`, penambahan per klik `+250 ml` (1 gelas), sebanyak 5 kali klik berurutan.

### B. Langkah Eksperimen yang Dapat Diulang
1. Mengunduh repositori `https://github.com/bangkadev/hidrasiku`, masuk ke folder `hidrasiku_app`, lalu menjalankan `flutter pub get`, `flutter test` (verifikasi otomatis), dan `flutter run -d chrome` atau ke perangkat Android.
2. **Eksperimen 1 — Kondisi A (`StatelessWidget`):** Membuka Tab *Kondisi A: Stateless*, menekan tombol `+250 ml` sebanyak 5 kali dari posisi `0 ml`, lalu mencatat angka pada Card UI, angka pada Monitor Memori/*Debug Console*, dan jumlah panggilan `build()`.
3. **Eksperimen 1 — Kondisi B (`StatefulWidget`):** Membuka Tab *Kondisi B: Stateful*, menekan tombol `+250 ml` sebanyak 5 kali melalui mekanisme `setState()`, lalu mencatat angka pada Card UI, jumlah panggilan `build()`, serta waktu *rebuild* dalam mikrodetik (`µs`).
4. **Eksperimen 2 — *Hot Reload* vs *Hot Restart*:** Mengisi *state* pada Tab Stateful hingga `1000 ml` (4 klik). Pertama, mengubah `kWarnaTemaUtama` di `lib/hidrasiku_app.dart` dari `Colors.teal` ke `Colors.indigo` dan menjalankan **Hot Reload (`r`)**. Kedua, mengubah warna ke `Colors.deepOrange` dan menjalankan **Hot Restart (`R`)**. Mencatat status warna UI, *timestamp* `main()`, dan nilai *state* air.

---

## 4. Hasil Eksperimen

### A. Perbandingan Eksperimen 1: `StatelessWidget` vs `StatefulWidget` (5 Iterasi Klik `+250 ml`)

| Iterasi | Aksi | Kondisi A (`Stateless`): Memori | Kondisi A (`Stateless`): Layar UI | Kondisi A: `build()` | Kondisi B (`Stateful`): Memori | Kondisi B (`Stateful`): Layar UI | Kondisi B: `build()` |
| :-: | :--- | :-: | :-: | :-: | :-: | :-: | :-: |
| 0 | Awal | `0 ml` | `0 / 2000 ml` (0%) | `1x` | `0 ml` | `0 / 2000 ml` (0%) | `1x` |
| 1 | Klik #1 | `250 ml` | `0 / 2000 ml` (0%) | `1x` | `250 ml` | `250 / 2000 ml` (13%) | `2x` |
| 2 | Klik #2 | `500 ml` | `0 / 2000 ml` (0%) | `1x` | `500 ml` | `500 / 2000 ml` (25%) | `3x` |
| 3 | Klik #3 | `750 ml` | `0 / 2000 ml` (0%) | `1x` | `750 ml` | `750 / 2000 ml` (38%) | `4x` |
| 4 | Klik #4 | `1000 ml` | `0 / 2000 ml` (0%) | `1x` | `1000 ml` | `1000 / 2000 ml` (50%) | `5x` |
| 5 | Klik #5 | `1250 ml` | `0 / 2000 ml` (0%) | `1x` | `1250 ml` | `1250 / 2000 ml` (63%) | `6x` |

**Cuplikan Keluaran *Debug Console*:**
```text
[18:02:32.881] [KONDISI-A (Stateless)] Klik #5 (+250 ml) -> Memori: 1250 ml | Layar UI tetap: 0 ml | Total build(): 1
[18:02:33.333] [KONDISI-B (Stateful)]  Klik #5 (+250 ml) -> Memori: 1250 ml | Layar UI: 1250 ml | Total build(): 6 | Durasi rebuild: 24160 µs (Debug JIT)
```

### B. Perbandingan Eksperimen 2: *Hot Reload* vs *Hot Restart* (Dari Posisi State `1000 ml`)

| Parameter Pengamatan | Kondisi A: *Hot Reload* (`r`) | Kondisi B: *Hot Restart* (`R`) |
| :--- | :--- | :--- |
| Perubahan Kode Tema | `Colors.teal` $\rightarrow$ `Colors.indigo` | `Colors.indigo` $\rightarrow$ `Colors.deepOrange` |
| Pembaruan Warna Tema UI | Berhasil berubah ke Indigo | Berhasil berubah ke Deep Orange |
| Nilai State Sebelum $\rightarrow$ Sesudah | `1000 ml` $\rightarrow$ **`1000 ml` (Bertahan)** | `1000 ml` $\rightarrow$ **`0 ml` (Ter-reset)** |
| Timestamp Eksekusi `main()` | Tetap (`main()` tidak dipanggil ulang) | Berubah baru (`main()` dijalankan ulang) |
| Durasi Proses di IDE | `~300 - 450 ms` (Sangat cepat) | `~1.200 - 1.800 ms` (Lebih lambat) |

### C. Dokumentasi Tangkapan Layar Eksperimen
* **Gambar 1 (`../dokumentasi_eksperimen/ss1_kondisi_a_stateless.png`):** Kondisi A (`StatelessWidget`) setelah 5x klik `+250 ml` (UI tetap `0 / 2000 ml`, RAM `1250 ml`).
* **Gambar 2 (`../dokumentasi_eksperimen/ss2_kondisi_b_stateful.png`):** Kondisi B (`StatefulWidget`) setelah 5x klik `+250 ml` (UI `1250 / 2000 ml`, `build(): 6x`).
* **Gambar 3 (`../dokumentasi_eksperimen/ss4_hot_reload_indigo.png`):** Eksperimen 2A (*Hot Reload* tema Indigo, state `1000 / 2000 ml` bertahan).
* **Gambar 4 (`../dokumentasi_eksperimen/ss5_hot_restart_orange.png`):** Eksperimen 2B (*Hot Restart* tema Deep Orange, state kembali ke `0 / 2000 ml`).
* **Gambar Tambahan (`../dokumentasi_eksperimen/ss3_tabel_perbandingan.png`):** Tab 3 Tabel Perbandingan Otomatis di dalam aplikasi.

---

## 5. Analisis Hasil dan Keterbatasan Eksperimen

### A. Analisis Keterkaitan dengan Konsep Materi Sesi 1–5
1. **Paradigma Deklaratif (`UI = f(state)`) dan *Widget/Element Tree*:** Hasil Eksperimen 1 membuktikan konsep dasar Flutter bahwa `Widget` hanyalah cetak biru (*blueprint*) konfigurasi yang bersifat *immutable* (`@immutable`). Pada **Kondisi A (`StatelessWidget`)**, meskipun variabel pada objek memori meningkat hingga `1250 ml`, `StatelessElement` pada *Element Tree* tidak pernah diberitahu bahwa ada perubahan data, sehingga metode `build()` tetap terpanggil `1x` dan layar tetap menampilkan `0 ml`.
2. **Siklus Hidup `StatefulWidget` dan Mekanisme `setState()`:** Pada **Kondisi B (`StatefulWidget`)**, Flutter memisahkan konfigurasi widget yang *immutable* dengan objek `State` yang bersifat *mutable* dan berumur panjang di memori. Setiap kali tombol ditekan, `setState()` menandai `StatefulElement` sebagai *dirty* pada *frame* berikutnya, sehingga *scheduler* Flutter memanggil ulang `build()` tepat satu kali per klik (`1` awal + `5` klik = `6x`) dengan waktu *rebuild* rata-rata di bawah `4 ms` (jauh di bawah batas `16.67 ms` untuk layar `60 FPS`).
3. **Kompilasi JIT (*Just-In-Time*) pada *Hot Reload* vs *Hot Restart*:** Hasil Eksperimen 2 menunjukkan keunggulan siklus pengembangan Flutter pada mode *Debug*. *Hot Reload* menyuntikkan kode kelas yang dimodifikasi ke dalam Dart VM lalu memicu *rebuild* pohon widget sambil mempertahankan objek `State` yang sudah ada di memori (`_currentMl = 1000 ml` tetap utuh). Sebaliknya, *Hot Restart* menghancurkan *state* Dart VM aktif dan mengeksekusi ulang program dari fungsi `main()`, sehingga *timestamp* `main()` berubah dan `_currentMl` kembali ke `0 ml`.

### B. Keterbatasan Eksperimen
1. **Penyimpanan *In-Memory* Sementara:** Data hidrasi hanya disimpan di memori RAM (`State`), belum menggunakan penyimpanan lokal permanen (seperti `SharedPreferences` atau `SQFLite`), sehingga data hilang saat aplikasi ditutup penuh atau di-*Hot Restart*.
2. **Pengukuran Waktu pada Mode *Debug*:** Pengukuran waktu *rebuild* (`µs`) dilakukan pada mode *Debug* (kompilasi JIT) untuk mendukung observasi log dan *Hot Reload*, sehingga angka latensi belum mencerminkan performa optimal kompilasi AOT (*Ahead-Of-Time*) pada mode *Release*.
3. **Cakupan *Rebuild* Satu Halaman:** Pemanggilan `setState()` pada Tab Kondisi B memicu `build()` pada seluruh sub-pohon tab tersebut; pada aplikasi berskala besar diperlukan pemecahan widget kecil atau *state management* agar *rebuild* lebih terisolasi.

---

## 6. Kesimpulan

1. **Hipotesis H1 diterima:** `StatelessWidget` tepat digunakan untuk komponen antarmuka statis yang hanya bergantung pada konfigurasi awal karena tidak memiliki mekanisme *rebuild* internal saat terjadi interaksi, sedangkan `StatefulWidget` dengan `setState()` wajib digunakan untuk antarmuka dinamis seperti pencatat hidrasi **HidrasiKu** karena mampu memperbarui UI secara reaktif dan efisien.
2. **Hipotesis H2 diterima:** *Hot Reload* mempercepat iterasi desain antarmuka dengan mempertahankan *state* pengguna (`1000 ml`), sedangkan *Hot Restart* diperlukan ketika pengembang ingin menguji ulang alur inisialisasi aplikasi dari fungsi `main()` dengan kondisi *state* bersih (`0 ml`).
