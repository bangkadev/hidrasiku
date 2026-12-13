# Naskah & Rundown Video Eksperimen (Durasi Target: 12–13 Menit)
**Kelompok:** Kelompok 11  
**Mata Kuliah:** Pemrograman Bergerak  
**Topik:** Membangun Aplikasi Pertama dengan Flutter (Studi Kasus: **HidrasiKu**)

---

## Ketentuan Wajib Video (Jangan Sampai Terlewat!)
1. **Durasi wajib 10–15 menit** (targetkan 12–13 menit agar aman, jangan kurang dari 10:00 dan jangan lebih dari 15:00).
2. **Seluruh anggota wajib tampil (*on-cam*) dan berbicara**, serta **menyebutkan Nama Lengkap, NIM, dan Perannya** di dalam kelompok.
3. **Wajib demonstrasi langsung (*live demo* aplikasi & editor kode)** — bukan sekadar membaca slide presentasi.
4. **Pengaturan privasi unggahan:**
   * **YouTube:** Pilih visibilitas **Unlisted (Tidak Publik)** — *jangan Private!*
   * **Google Drive:** Klik kanan video $\rightarrow$ Bagikan $\rightarrow$ ubah akses menjadi **"Siapa saja yang memiliki link dapat melihat" (*Anyone with the link can view*)**. Uji buka link di *Incognito/Private Window* sebelum dikumpulkan!

---

## Pembagian Peran & Durasi Bicara (2 Anggota)

* **DICKY APRIL ZAHDI (Menit 00:00 – 02:30 dan 05:30 – 09:00):** Pembukaan, perkenalan, hipotesis, dan *live demo* eksperimen `StatelessWidget` vs `StatefulWidget`.
* **WISNU IFANDU PRAMANA (Menit 02:30 – 05:30 dan 09:00 – 12:30):** Penyiapan lingkungan, bedah kode, *live demo* *Hot Reload* vs *Hot Restart*, analisis, dan penutup.

---

## Naskah Bicara Lengkap per Segmen

### Segmen 1 — Pendahuluan & Hipotesis (00:00 – 02:30) — *Dicky April Zahdi*
**[Tampilan Layar: Wajah Dicky (*on-cam*) + Judul Laporan / Repositori HidrasiKu]**

> *"Assalamu'alaikum warahmatullahi wabarakatuh / Selamat pagi/siang/malam Bapak/Ibu Dosen. Kami dari **Kelompok 11** mata kuliah **Pemrograman Bergerak** akan mempresentasikan sekaligus mendemonstrasikan hasil Studi Praktikal Eksperimen kami dengan topik **Membangun Aplikasi Pertama dengan Flutter**."*
>
> *"Perkenalkan nama saya **Dicky April Zahdi**, NIM **240401070505**, berperan sebagai **Koordinator dan Pelaksana Eksperimen 1**. Rekan saya, Wisnu, juga akan memperkenalkan diri dan menjelaskan perannya."*
>
> *(Masing-masing anggota menyapa singkat 5–10 detik menyebutkan Nama, NIM, dan Peran, atau menyebutkan peran lengkapnya saat gilirannya tiba — keduanya aman, paling bagus sapaan singkat di awal DAN sebut ulang saat giliran bicara).*
>
> *"Pada topik Membangun Aplikasi Pertama dengan Flutter, kami merancang aplikasi unik bernama **HidrasiKu**, yaitu aplikasi pencatat target minum air harian dengan target 2.000 mililiter. Melalui aplikasi ini, kami menguji dua hipotesis utama:"*
> 1. *"Pertama (**Hipotesis 1**): Ketika pengguna menekan tombol tambah air pada `StatelessWidget`, nilai variabel di memori RAM tetap bertambah, tetapi **tidak memicu pemanggilan ulang metode `build()`**, sehingga tampilan layar tidak berubah. Sebaliknya, pada `StatefulWidget` yang memakai `setState()`, elemen ditandai sebagai dirty sehingga `build()` dipanggil ulang dan tampilan layar terbarui secara sinkron."*
> 2. *"Kedua (**Hipotesis 2**): Saat aplikasi sedang menyimpan state air sebesar 1.000 ml, fitur **Hot Reload** mampu mengubah tampilan tema warna secara instan tanpa menghilangkan state 1.000 ml tersebut, sedangkan **Hot Restart** akan mengeksekusi ulang fungsi `main()` dan mereset state kembali ke 0 ml."*

---

### Segmen 2 — Penyiapan Lingkungan & Bedah Kode (02:30 – 05:30) — *Wisnu Ifandu Pramana*
**[Tampilan Layar: Terminal + VS Code / Android Studio + Wajah Anggota 2 di pojok layar]**

> *"Terima kasih. Perkenalkan saya **Wisnu Ifandu Pramana**, NIM **250401020078**, berperan sebagai **Pengembang dan Analis Aplikasi HidrasiKu**."*
>
> **1. Tunjukkan Terminal (`flutter --version`):**
> *"Agar eksperimen ini dapat diulang oleh orang lain atau reproducible, berikut spesifikasi lingkungan pengujian yang kami gunakan:"*
> * Jalankan `flutter --version` di terminal sambil sebutkan versi Flutter SDK, Dart SDK, Sistem Operasi laptop, IDE VS Code/Android Studio, serta perangkat uji (Emulator Android / Chrome).
> * Tunjukkan repositori GitHub `github.com/bangkadev/hidrasiku` sehingga siapa pun dapat mengklon dan menjalankan perintah `flutter pub get` serta `flutter run`.
>
> **2. Tunjukkan Struktur Kode di `hidrasiku_app/lib/`:**
> * Buka `lib/main.dart`: *"Titik masuk aplikasi berada di `main.dart` yang mencatat waktu eksekusi `main()` lalu memanggil `runApp(const HidrasiKuApp())`."*
> * Buka `lib/hidrasiku_app.dart` & `lib/ui/theme/app_theme.dart`: *"Di sini kami menerapkan tema terpusat `AppTheme`, logo aplikasi HidrasiKu, navigasi bawah untuk tiga halaman, serta layout adaptif menggunakan `LayoutBuilder` (2 kolom di layar desktop dan 1 kolom di layar HP)."*
> * Tunjukkan `lib/widgets/hydration_vessel_gauge.dart` (tabung gelas ukur 2.000 ml menggunakan `CustomPainter`), `stateless_hydration_tab.dart`, dan `stateful_hydration_tab.dart` (`setState()`).

---

### Segmen 3 — Live Demo Eksperimen 1: Stateless vs Stateful (05:30 – 09:00) — *Dicky April Zahdi*
**[Tampilan Layar: Aplikasi HidrasiKu sedang berjalan berdampingan dengan Debug Console IDE + Wajah Dicky]**

> *"Selanjutnya saya, Dicky April Zahdi, NIM 240401070505, akan mendemokan Eksperimen 1 yang membandingkan Kondisi A (`StatelessWidget`) dan Kondisi B (`StatefulWidget`)."*
>
> **1. Demo Kondisi A (`StatelessWidget`):**
> * Pilih menu bawah **`A. RAM saja`**.
> * *"Kita lihat kondisi awal: tampilan Card UI menunjukkan `0 / 2000 ml` dan metode `build()` baru dipanggil `1 kali` saat render awal. Sekarang saya tekan tombol `+250 ml` sebanyak **5 kali**."*
> * Klik 5 kali perlahan (atau klik tombol **`Tambah 5 gelas`**).
> * Tunjuk ke layar aplikasi & `debug_console`: *"Perhatikan hasilnya! Pada kotak **DATA DI MEMORI RAM** dan garis putus-putus oranye di gelas ukur terlihat nilai sudah naik ke **1250 ml**, namun angka utama tetap **0 / 2000 ml**, dan `TOTAL BUILD()` tetap **1x**. Sekarang pilih menu bawah **`B. RAM + UI`** untuk membandingkan."*
>
> **2. Demo Kondisi B (`StatefulWidget`):**
> * Pastikan halaman **`B. RAM + UI`** terbuka.
> * *"Sekarang kita lakukan perlakuan yang sama persis pada `StatefulWidget`. Dari posisi awal `0 / 2000 ml` dan `build()` = `1x`, saya klik tombol `+250 ml` sebanyak **5 kali**."*
> * Klik 5 kali perlahan: `250 ml` $\rightarrow$ `500 ml` $\rightarrow$ `750 ml` $\rightarrow$ `1000 ml` $\rightarrow$ `1250 ml`.
> * *"Terlihat setiap klik langsung memperbarui angka menjadi **1250 / 2000 ml (63%)**, progress bar bergerak naik, dan jumlah pemanggilan `build()` bertambah tepat satu kali per klik menjadi **6 kali** dengan durasi rebuild hanya sekitar 2 hingga 3 milidetik."*
>
> **3. Tunjukkan halaman Hasil:**
> * Pilih menu bawah **`Hasil`**: *"Di sini terlihat perbandingan langsung antara Kondisi A dan Kondisi B."*

---

### Segmen 4 — Live Demo Eksperimen 2, Analisis, & Kesimpulan (09:00 – 12:30) — *Wisnu Ifandu Pramana*
**[Tampilan Layar: Editor `lib/hidrasiku_app.dart` + Aplikasi berjalan + Wajah Wisnu]**

> *"Perkenalkan saya, Wisnu Ifandu Pramana, NIM 250401020078, yang akan mendemokan Eksperimen 2, menganalisis hasil, dan menyampaikan kesimpulan."*
>
> **1. Demo Eksperimen 2 (*Hot Reload* vs *Hot Restart*):**
> * Pada halaman **`B. RAM + UI`**, tekan `Reset` lalu klik `+250 ml` **4 kali** hingga angka **`1000 / 2000 ml`**. Tunjukkan waktu mulai aplikasi di bagian atas.
> * **Kondisi A (*Hot Reload*):** Di `lib/hidrasiku_app.dart`, ubah `kWarnaTemaUtama` dari `Colors.teal` menjadi `Colors.indigo`, lalu jalankan **Hot Reload**.
> * *"Lihat hasilnya: dalam waktu kurang dari setengah detik, tema aplikasi langsung berubah menjadi biru Indigo, waktu `main()` tidak berubah, dan data state **1000 ml tetap bertahan utuh**!"*
> * **Kondisi B (*Hot Restart*):** Sekarang ubah `kWarnaTemaUtama` menjadi `Colors.deepOrange`, lalu tekan **Hot Restart**.
> * *"Setelah Hot Restart selesai, warna berubah menjadi oranye, namun perhatikan bahwa waktu eksekusi `main()` diperbarui dan data state air **kembali ter-reset menjadi 0 / 2000 ml**."*
>
> **2. Analisis Keterkaitan Konsep Sesi 1–5 & Keterbatasan:**
> * *"Mengapa demikian? Sesuai konsep materi Sesi 1–5, Flutter menganut paradigma UI deklaratif di mana Widget bersifat immutable. `StatelessWidget` tidak memiliki objek `State`, sehingga mutasi variabel biasa tidak memberi sinyal rebuild ke Element Tree. Sebaliknya, `setState()` pada `StatefulWidget` menandai elemen sebagai dirty sehingga framework menjadwalkan `build()` pada frame berikutnya."*
> * *"Pada Eksperimen 2, Hot Reload memanfaatkan kompilasi JIT pada Dart VM untuk menyuntikkan perubahan kelas tanpa menghancurkan objek `State` di memori, sedangkan Hot Restart menjalankan ulang aplikasi dari fungsi `main()`."*
> * *"Adapun keterbatasan eksperimen kami: (1) penyimpanan state masih bersifat sementara di RAM dan belum memakai database lokal seperti SQFLite, (2) pengukuran latensi dilakukan pada mode Debug JIT bukan mode Release AOT, dan (3) cakupan `setState()` masih me-rebuild satu halaman tab penuh."*
>
> **3. Kesimpulan & Penutup (Bisa ditutup bersama Dicky):**
> * *"Kesimpulannya, Hipotesis 1 dan Hipotesis 2 kami terbukti benar: `StatefulWidget` dengan `setState()` wajib dipakai untuk komponen UI yang berubah secara interaktif, dan Hot Reload efektif mempercepat desain UI tanpa kehilangan state pengujian. Sekian demonstrasi eksperimen dari Kelompok 11, terima kasih, wassalamu'alaikum warahmatullahi wabarakatuh."*
