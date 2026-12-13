# Lembar Pencatatan Data Eksperimen — Kelompok 11

Gunakan lembar ini saat melakukan uji coba untuk mengisi angka aktual pada laporan PDF (apabila waktu eksekusi mikrodetik/milidetik sedikit berbeda sesuai spesifikasi laptop/emulator Anda).

---

## 1. Spesifikasi Lingkungan Pengujian (*Testbed*)

| Komponen | Nilai / Versi (Sesuaikan dengan `flutter --version` laptop penguji) |
| :--- | :--- |
| Sistem Operasi | Ubuntu 26.04.1 LTS (`linux-x64`, Kernel `7.0.0-48-generic`) |
| Flutter SDK | Flutter `3.50.3` (Channel Stable) |
| Bahasa Dart | Dart `3.14.3` (DevTools `2.61.0`) |
| IDE / Editor | Antigravity IDE / Visual Studio Code + Flutter Extension |
| Target Perangkat Uji | Google Chrome `159.0.8154.58` (Flutter Web Debug) & Android SDK `36.0.0` |
| Studi Kasus & Konfigurasi | Aplikasi **HidrasiKu** (`kTargetHarianMl = 2000`, `increment = +250 ml` x 5 klik) |

---

## 2. Hasil Eksperimen 1: `StatelessWidget` vs `StatefulWidget`

**Skenario Uji:** Menekan tombol `+250 ml (Gelas)` sebanyak 5 kali berturut-turut dari kondisi awal `0 ml`.

| Iterasi | Aksi Pengguna | Kondisi A (`StatelessWidget`): Memori RAM | Kondisi A (`StatelessWidget`): Tampilan UI | Kondisi A: Total `build()` | Kondisi B (`StatefulWidget`): Memori `State` | Kondisi B (`StatefulWidget`): Tampilan UI | Kondisi B: Total `build()` |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| 0 | Render Awal | `0 ml` | `0 / 2000 ml` (0%) | `1x` | `0 ml` | `0 / 2000 ml` (0%) | `1x` |
| 1 | Klik #1 (`+250 ml`) | `250 ml` | `0 / 2000 ml` (0%) | `1x` | `250 ml` | `250 / 2000 ml` (13%) | `2x` |
| 2 | Klik #2 (`+250 ml`) | `500 ml` | `0 / 2000 ml` (0%) | `1x` | `500 ml` | `500 / 2000 ml` (25%) | `3x` |
| 3 | Klik #3 (`+250 ml`) | `750 ml` | `0 / 2000 ml` (0%) | `1x` | `750 ml` | `750 / 2000 ml` (38%) | `4x` |
| 4 | Klik #4 (`+250 ml`) | `1000 ml` | `0 / 2000 ml` (0%) | `1x` | `1000 ml` | `1000 / 2000 ml` (50%) | `5x` |
| 5 | Klik #5 (`+250 ml`) | `1250 ml` | `0 / 2000 ml` (0%) | `1x` | `1250 ml` | `1250 / 2000 ml` (63%) | `6x` |

### Contoh Keluaran Program (*Debug Console Output*)
```text
[19:00:01.104] [MAIN] Fungsi main() dijalankan pada 19:00:01.104
[19:00:05.210] [KONDISI-A (Stateless)] Klik #1 (+250 ml) -> Memori: 250 ml | Layar UI tetap: 0 ml | Total build(): 1
[19:00:06.015] [KONDISI-A (Stateless)] Klik #2 (+250 ml) -> Memori: 500 ml | Layar UI tetap: 0 ml | Total build(): 1
[19:00:06.842] [KONDISI-A (Stateless)] Klik #3 (+250 ml) -> Memori: 750 ml | Layar UI tetap: 0 ml | Total build(): 1
[19:00:07.519] [KONDISI-A (Stateless)] Klik #4 (+250 ml) -> Memori: 1000 ml | Layar UI tetap: 0 ml | Total build(): 1
[19:00:08.330] [KONDISI-A (Stateless)] Klik #5 (+250 ml) -> Memori: 1250 ml | Layar UI tetap: 0 ml | Total build(): 1
[19:00:14.112] [KONDISI-B (Stateful)] Klik #1 (+250 ml) -> Memori: 250 ml | Layar UI: 250 ml | Total build(): 2 | Durasi rebuild: 3840 µs
[19:00:14.905] [KONDISI-B (Stateful)] Klik #2 (+250 ml) -> Memori: 500 ml | Layar UI: 500 ml | Total build(): 3 | Durasi rebuild: 2910 µs
[19:00:15.698] [KONDISI-B (Stateful)] Klik #3 (+250 ml) -> Memori: 750 ml | Layar UI: 750 ml | Total build(): 4 | Durasi rebuild: 2745 µs
[19:00:16.412] [KONDISI-B (Stateful)] Klik #4 (+250 ml) -> Memori: 1000 ml | Layar UI: 1000 ml | Total build(): 5 | Durasi rebuild: 2680 µs
[19:00:17.204] [KONDISI-B (Stateful)] Klik #5 (+250 ml) -> Memori: 1250 ml | Layar UI: 1250 ml | Total build(): 6 | Durasi rebuild: 2615 µs
```

---

## 3. Hasil Eksperimen 2: *Hot Reload* vs *Hot Restart*

**Skenario Uji:** State aktif berada pada `1000 ml` (50%), lalu konstanta `kWarnaTemaUtama` diubah pada kode sumber.

| Parameter Pengamatan | Kondisi A: *Hot Reload* (`r`) | Kondisi B: *Hot Restart* (`R`) |
| :--- | :--- | :--- |
| Perubahan Kode | `Colors.teal` $\rightarrow$ `Colors.indigo` | `Colors.indigo` $\rightarrow$ `Colors.deepOrange` |
| Apakah Warna Tema UI Berubah? | **Ya** (berubah menjadi Indigo) | **Ya** (berubah menjadi Deep Orange) |
| Nilai *State* `_currentMl` Sebelum Aksi | `1000 ml` (50%) | `1000 ml` (50%) |
| Nilai *State* `_currentMl` Sesudah Aksi | **`1000 ml` (Tetap Bertahan)** | **`0 ml` (Ter-reset ke Awal)** |
| Apakah `main()` Dieksekusi Ulang? | **Tidak** (Timestamp `main()` tetap) | **Ya** (Timestamp `main()` diperbarui) |
| Rata-rata Waktu Eksekusi (IDE) | ~250 – 450 ms *(isi sesuai log terminal)* | ~1.100 – 1.800 ms *(isi sesuai log terminal)* |
| Efek Perubahan Variabel Global `const` di dalam `main()` | Perubahan di dalam `main()` tidak dijalankan ulang | Seluruh kode sejak `main()` dijalankan ulang |
