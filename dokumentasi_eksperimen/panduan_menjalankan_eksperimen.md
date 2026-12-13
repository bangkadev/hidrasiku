# Panduan Menjalankan Eksperimen (SOP Reproducible) — Kelompok 11

Dokumen ini berisi prosedur langkah demi langkah (*reproducible steps*) untuk menyiapkan lingkungan, menjalankan aplikasi **HidrasiKu**, mengambil data hasil eksperimen, dan mengambil *screenshot* untuk laporan PDF serta demonstrasi video.

---

## A. Persiapan Lingkungan (*Environment Setup*)

### Opsi 1: Menjalankan di Laptop (VS Code / Android Studio + Flutter SDK)
1. Buka terminal, lalu catat spesifikasi lingkungan Anda (untuk dimasukkan ke Tabel Lingkungan Laporan):
   ```bash
   flutter --version
   flutter doctor -v
   ```
2. Masuk ke folder aplikasi, ambil dependensi, dan jalankan pengujian otomatis (*seluruh folder platform `android/`, `web/`, `ios/`, `linux/`, `windows/`, `macos/` sudah tersedia di repositori sehingga tidak perlu menjalankan `flutter create .` lagi*):
   ```bash
   cd hidrasiku_app
   flutter pub get
   flutter test
   ```
3. Jalankan aplikasi di Google Chrome atau HP Android (via kabel USB / Emulator):
   ```bash
   flutter run -d chrome
   ```

### Opsi 2: Menjalankan Tanpa Install Lokal (FlutLab.io / Project IDX / DartPad)
* **FlutLab.io (Mendukung Hot Reload & Build APK Android):** Buat project baru di https://flutlab.io, unggah isi folder `hidrasiku_app/lib/` dan `pubspec.yaml`, lalu klik tombol **Run** dan **Hot Reload**.
* **DartPad (Preview Instan di Browser):** Buka https://dartpad.dev, salin seluruh isi file `dokumentasi_eksperimen/dartpad_single_file.dart`, tempel ke editor, lalu klik **Run**.

---

## B. Prosedur Eksperimen 1: `StatelessWidget` vs `StatefulWidget`

### Hipotesis Eksperimen 1
> Perubahan nilai data akibat interaksi pengguna pada `StatelessWidget` tetap mengubah variabel di dalam memori (RAM), tetapi **tidak memicu pemanggilan ulang metode `build()`** sehingga tampilan UI tetap statis (`0 ml`). Sebaliknya, pada `StatefulWidget`, pemanggilan `setState()` menandai elemen pada *Element Tree* sebagai *dirty* dan memicu `build()` ulang sehingga UI tersinkronisasi dengan data terbaru.

### Langkah Pengujian (5 Iterasi Klik Seragam)
1. **Kondisi A (`StatelessWidget`):**
   * Buka aplikasi pada **Tab 1 (`Kondisi A: Stateless`)**.
   * Catat nilai awal di layar (`0 / 2000 ml`) dan jumlah pemanggilan `build()` awal (`1x`).
   * Tekan tombol **`+250 ml (Gelas)`** sebanyak **5 kali berturut-turut** *(atau gunakan tombol cepat **`Simulasi 5x`**)*.
   * Amati dan catat:
     * Gelas ukur & teks utama (`0 / 2000 ml` — tidak berubah), sementara **garis putus-putus oranye** pada gelas ukur & kotak *DATA DI MEMORI RAM* naik ke `1250 ml`.
     * Muncul banner panduan dengan tombol pintas **`Coba Stateful →`**.
     * Jumlah pemanggilan `StatelessWidget.build()` (`1x` — tidak bertambah).
   * **Screenshot 1 (`ss1_kondisi_a_stateless.png`):** Sudah tersimpan otomatis di folder ini.

2. **Kondisi B (`StatefulWidget` + `setState`):**
   * Pindah ke **Tab 2 (`Kondisi B: Stateful`)**.
   * Catat nilai awal (`0 / 2000 ml`) dan jumlah pemanggilan `build()` awal (`1x`).
   * Tekan tombol **`+250 ml (Gelas)`** sebanyak **5 kali berturut-turut**.
   * Amati dan catat:
     * Teks utama pada Card UI (`1250 / 2000 ml` dan *progress bar* `63%`).
     * Jumlah pemanggilan `StatefulWidget.build()` (`6x`, yaitu `1` render awal + `5` kali *rebuild*).
     * Durasi siklus `setState() -> render frame` dalam satuan mikrodetik (`µs`) / milidetik (`ms`).
   * **Ambil Screenshot 2:** Tampilan Tab 2 setelah 5 kali klik (`1250 / 2000 ml`).

3. **Tabel Perbandingan Otomatis:**
   * Pindah ke **Tab 3 (`Tabel & Analisis`)**.
   * **Ambil Screenshot 3:** Tabel perbandingan berdampingan Kondisi A vs Kondisi B beserta kotak *Riwayat Log Eksperimen*.

---

## C. Prosedur Eksperimen 2: *Hot Reload* vs *Hot Restart* terhadap *State*

### Hipotesis Eksperimen 2
> *Hot Reload* menyuntikkan pembaruan kode sumber ke Dart VM dan membangun ulang *Widget Tree* **tanpa mengeksekusi ulang `main()` maupun `initState()`**, sehingga nilai *state* aktif (`1000 ml`) tetap bertahan. Sebaliknya, *Hot Restart* memuat ulang aplikasi dari titik masuk `main()`, sehingga seluruh *state* di memori diinisialisasi ulang ke `0 ml`.

### Langkah Pengujian
1. Siapkan kondisi awal *state*:
   * Pada **Tab 2 (`Kondisi B: Stateful`)**, klik `Reset (0 ml)`, lalu klik `+250 ml` sebanyak **4 kali** hingga tercapai **`1000 / 2000 ml` (50%)**.
   * Catat **Waktu Eksekusi `main()`** yang tertera di **Tab 3** (misal `19:10:05.120`).
2. **Kondisi A (*Hot Reload*):**
   * Buka file `hidrasiku_app/lib/hidrasiku_app.dart` baris 17–18.
   * Ubah `kWarnaTemaUtama` dari `Colors.teal` menjadi `Colors.indigo`.
   * Simpan file / tekan tombol **Hot Reload (`r`)** di terminal atau tombol petir di VS Code/Android Studio.
   * Catat waktu proses *Hot Reload* dari terminal (misal `~350 ms`), perubahan warna tema menjadi biru indigo, **Waktu Eksekusi `main()`** (tetap sama), dan nilai air di Tab 2 (**tetap `1000 / 2000 ml`**).
   * **Ambil Screenshot 4:** Tampilan setelah *Hot Reload* (warna sudah Indigo, angka masih `1000 / 2000 ml`).
3. **Kondisi B (*Hot Restart*):**
   * Ubah `kWarnaTemaUtama` di `lib/hidrasiku_app.dart` menjadi `Colors.deepOrange`.
   * Tekan tombol **Hot Restart (`R`)** di terminal atau ikon *Restart* hijau di IDE.
   * Catat waktu proses *Hot Restart* dari terminal (misal `~1.400 ms`), perubahan warna tema menjadi oranye, **Waktu Eksekusi `main()`** (berubah ke jam baru), dan nilai air di Tab 2 (**ter-reset kembali ke `0 / 2000 ml`**).
   * **Ambil Screenshot 5:** Tampilan setelah *Hot Restart* (warna Oranye, angka kembali `0 / 2000 ml`).
