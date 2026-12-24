# Spark – Spot My Park | Roadmap UAS PPB

**Tim SE 48 03 · 5 anggota · 24 Desember 2026**

Acuan kode adalah [main pada commit 49ca505](https://github.com/solc1us/spark/tree/49ca505bcdbff098620b7a451ed2b0479cad3825). Dokumen ini merupakan rencana kerja. Status UTS ditentukan dari pembacaan kode, belum dari uji perangkat. Dokumen Phase 0 siap ditinjau. Implementasi Phase 1 dan seterusnya belum diverifikasi.

[PRD UAS](PRD.md) · [Spesifikasi teknis](TECH_SPEC.md) · [Kontrak REST](contracts/API.md)

## 1. Keputusan yang jadi dasar kerja

**Tujuan demo** — Pengguna memilih kendaraan, mencatat lokasi dan tarif, menutup aplikasi, lalu membuka kembali sesi dari server. Spark membantu menemukan kendaraan, membagikan titiknya, mengingatkan waktu, menghitung estimasi biaya, dan merangkum riwayat.

| Keputusan | Penerapan |
|---|---|
| Database utama | PostgreSQL lokal dijalankan dan dikelola tim tanpa BaaS sesuai D.2. Flutter memanggil REST API milik tim. NestJS dengan TypeScript menggunakan Prisma untuk operasi database dan JWT untuk autentikasi. |
| Lingkungan demo | Jalankan API dan PostgreSQL di komputer tim. Arahkan API_BASE_URL Flutter ke alamat API yang dapat dijangkau HP pada jaringan yang sama. Jangan membuka koneksi database langsung dari Flutter. |
| Repository | Gunakan repo Spark yang sama. Flutter tetap di root. Buat proyek Node.js di `backend/` dengan dependensi dan perintah jalan sendiri. Satu PR dapat mencakup perubahan Flutter dan API yang saling terkait. |
| Peta dan berbagi | Sesuai klarifikasi kelas, pertahankan OpenStreetMap melalui `flutter_map`. Google Maps URLs dipakai untuk membuka lokasi dan petunjuk jalan kaki eksternal. Tidak perlu Maps SDK Google untuk dua tautan itu. |
| Foto dan koneksi | Simpan dan baca file foto lokal, unggah ke server, lalu simpan referensinya di PostgreSQL. Pengambilan sesi memerlukan koneksi. Offline Parking Access, sinkronisasi offline, serta unduhan peta tidak masuk scope. |
| Batas produk | Tidak ada pembayaran, reservasi, pelacakan kendaraan, deteksi otomatis parkir, navigasi presisi antarlantai, atau aplikasi admin. Lokasi pengguna diperbarui hanya selama halaman pencarian aktif. |

### Titik awal UTS

- [AppState](https://github.com/solc1us/spark/blob/49ca505/lib/state/app_state.dart) memuat akun, kota, mall, dan sesi dari mock. Login serta mutasi sesi masih lokal. Pindahkan satu alur pada satu waktu agar aplikasi tetap dapat dijalankan.
- [Konfirmasi lokasi](https://github.com/solc1us/spark/blob/49ca505/lib/pages/confirm_location_page.dart) mengharuskan GPS berhasil sebelum pin dapat dipilih. Tambahkan pemilihan titik manual jika lokasi ditolak atau tidak tersedia.
- [Detail](https://github.com/solc1us/spark/blob/49ca505/lib/pages/parking_detail_page.dart) menjadwalkan pengingat lewat tombol Izinkan. Pindahkan pemicu ke keberhasilan simpan. Hindari kegagalan saat referensi kota atau mall tidak ditemukan.
- [PRD UTS](https://github.com/solc1us/spark/blob/49ca505/docs/PRD.md) dan [TECH_SPEC UTS](https://github.com/solc1us/spark/blob/49ca505/docs/TECH_SPEC.md) menjadi sumber susunan dokumen. Batasan implementasi UTS hanya berlaku pada tahap tersebut.

## 2. Urutan kerja

Estimasi **12 hari kerja tim** dengan asumsi lima orang tersedia bersamaan, termasuk tiga hari persiapan koordinator. Ini estimasi perencanaan dan dapat digeser sesuai jadwal kelas. Hari 12 ditargetkan paling lambat H−2 presentasi. H−1 adalah batas commit menurut pedoman, sisakan untuk perbaikan darurat sebelum batas resmi.

| Fase | Hari kerja | Penanggung jawab | Hasil agar bisa lanjut |
|---|---|---|---|
| 0 · Scope dan kontrak | 1 | Jeremy | FR, aturan bisnis, skema awal, contoh JSON, kepemilikan file dan batas waktu disepakati. |
| 1 · Fondasi bersama | 2–3 | Jeremy | Flutter dan API dapat dijalankan, database bisa dibuat ulang, contoh data dan antarmuka tersedia, semua branch mulai dari commit yang sama. |
| 2 · Implementasi paralel pertama | 4–6 | Lima anggota | Masing-masing menghasilkan alur kecil yang dapat diuji dengan data contoh. Jeremy meninjau PR dasar setiap hari. |
| 3 · Implementasi paralel kedua | 7–9 | Lima anggota | Semua fitur masuk, alur utama memakai API nyata, setiap pemilik menyerahkan tes dan bukti. |
| 4 · Review dan integrasi | 10–11 | Jeremy memimpin, pemilik modul memperbaiki temuan | Instalasi bersih, integrasi lintas fitur, uji perangkat dan pengecekan rubrik lulus. |
| 5 · Finalisasi | 12 | Jeremy dan seluruh anggota | Versi demo ditandai, README, PRD, video, akses dosen, dan latihan presentasi selesai. |

**Pekerjaan anggota lain selama fase 0–1** — Tanpa mengubah file aplikasi bersama, Petra merinci validasi akun dan kendaraan, Meizar menyiapkan contoh tarif dan kasus batas, Dhaifullah menyusun skenario izin dan pembatalan notifikasi, Ariz menyiapkan desain Home, History, serta data contoh statistik. Jeremy menggabungkan masukan sebelum mengunci kontrak.

## 3. Fase 0–1 · Checklist Jeremy sebelum membagi branch

### Fase 0 — Tetapkan keputusan lintas modul

- [ ] Catat commit UTS dan pertahankan histori Git. Cek format wajib `NamaProjectUAS_Kelas` serta tautan LMS bersama dosen. Nama yang diusulkan `SparkUAS_SE4803`, sesuaikan penulisan kelas sebelum rename.
- [x] Revisi PRD dan TECH_SPEC dengan mempertahankan template dan ID lama. Catat ketentuan PostgreSQL lokal tanpa BaaS.
- [x] Tambahkan FR-024 estimasi biaya, FR-025 bantuan indoor dan pin manual, serta FR-026 pencarian, filter dan statistik. Keluarkan akses offline dari cakupan.
- [ ] Bekukan nama field, bentuk respons, route, satuan, aturan tarif, status error, dan pemilik file sesuai bagian 4–5. Tetapkan kontrak `ParkingDraft`, `ParkingSession`, `Vehicle`, `Tariff`, `ParkingPhoto` dan `ParkingSummary`.
- [x] Sediakan contoh respons sukses dan gagal dalam `docs/contracts/`.
- [ ] Review rancangan dan bagikan pembagian lima branch. Jika kontrak perlu diubah, Jeremy meninjau perubahan sebelum modul lain menggunakannya.

### Fase 1 — Buat fondasi yang bisa dijalankan

**Backend dan database**

- [ ] Inisialisasi `backend/` untuk NestJS dengan TypeScript, Prisma, PostgreSQL, validasi input, dan tes. Sediakan `package.json`, lockfile, `.env.example`, instruksi setup dan endpoint `GET /api/health` yang memeriksa koneksi DB.
- [ ] Tambahkan aturan ignore untuk file environment asli, dependensi, upload, dan output build. Simpan migrasi, seed, serta contoh konfigurasi tanpa rahasia. Tiap anggota memakai DB pengembangan sendiri dari migrasi yang sama.
- [ ] Buat skema inti dan seed dua pengguna, minimal dua kendaraan, dua kota, contoh tempat, sesi aktif dan sesi selesai. Sertakan satu contoh indoor, satu outdoor, dan akun tanpa riwayat sebagai variasi uji.
- [ ] Buat controller placeholder per modul dan daftarkan sekali. Sediakan bentuk `req.user.id`, format error, dan cara menjalankan tes dengan identitas uji melalui fixture khusus tes. Route privat tetap menolak akses tanpa autentikasi valid. Petra menyelesaikan guard produksi pada PR pertama.
- [ ] Siapkan antarmuka penyimpanan foto dan kalkulator tarif agar alur simpan dapat dites terpisah. Tetapkan satu path untuk upload dan satu lokasi untuk aturan biaya akhir.

**Flutter dan UI**

- [ ] Biarkan `lib/`, `android/`, dan `pubspec.yaml` di root. Siapkan `lib/core/` untuk tema, routing, client HTTP, error dan widget umum. Sediakan `lib/features/<modul>/{presentation,domain,data}/` sesuai kebutuhan nyata.
- [ ] Siapkan Dio, konfigurasi `API_BASE_URL`, penyimpanan token, Provider, registrasi dependency, placeholder route serta adapter sementara untuk halaman UTS. Uji koneksi dari HP Android ke server yang akan dipakai demo.
- [ ] Definisikan kontrak bersama dan contoh implementasi untuk tes. Tetapkan siapa yang memanggil `createSession(draft)`, `scheduleReminder(session)`, `completeSession(id)` dan pemuatan ulang daftar. Jangan isi seluruh aturan bisnis di satu AppState baru.
- [ ] Daftarkan dependensi bersama sekali. Pertahankan peta, kamera, izin lokasi dan notifikasi yang sudah ada. Tambahkan plugin berbagi, pembuka URL, dan direktori file. Periksa penggunaan lalu hapus dependensi Google Maps SDK yang tidak dipakai. Pastikan build Android tetap jalan.
- [ ] Standarkan bahasa Indonesia, warna, tipografi, jarak, tombol, kolom input, status kosong, loading, gagal dan coba lagi. Siapkan kontrak `ParkingMap` serta `ParkingCard` supaya pemilik halaman bisa menggunakannya sebelum UI final.
- [ ] Siapkan satu fixture lengkap sesi aktif dan satu riwayat yang dapat dibaca semua halaman. Data contoh diizinkan untuk pengembangan dan tes. Versi demo harus memakai backend sebenarnya.

**Syarat mulai paralel** — Dari clone baru, anggota bisa menjalankan migrasi, seed, health check, Flutter, dan membuka route modul masing-masing dengan fixture. Respons API dan pemanggilan antarmodul sudah memiliki contoh. Merge fondasi ke `main` dan bagikan SHA yang sama ke empat anggota.

## 4. Pembagian tugas berdasarkan modul UTS

Pembagian berikut adalah usulan untuk UAS. Arah modul mengikuti [PR #10](https://github.com/solc1us/spark/pull/10), [#26](https://github.com/solc1us/spark/pull/26), [#25](https://github.com/solc1us/spark/pull/25), [#27](https://github.com/solc1us/spark/pull/27), dan [#28](https://github.com/solc1us/spark/pull/28). Nama mengikuti daftar anggota PRD. Setiap anggota bertanggung jawab atas kode, tes, bukti demo, serta penjelasan teknis bagiannya.

### 1 · Jeremy Marcelino — Koordinator, Capture dan Find My Vehicle

Branch `feat/uas-capture-find` · Flutter `capture/`, `find_vehicle/`, widget peta · API `media/`

- **Fase 2.** Buat satu komponen OSM untuk konfirmasi, detail dan pencarian, lengkap dengan atribusi. Tangani GPS gagal melalui pin manual. Ambil satu foto kendaraan dan satu foto patokan opsional. Simpan file lokal di direktori aplikasi, baca kembali dan bersihkan draft yang dibatalkan. Sediakan helper penerima file untuk Meizar serta endpoint baca foto milik pengguna.
- **Fase 3.** Tampilkan pin kendaraan dan posisi pengguna, jarak garis lurus yang diperbarui selama halaman aktif, petunjuk indoor, dan tombol Google Maps berjalan kaki. Hentikan pembaruan posisi saat halaman ditutup. Tombol selesai memakai aksi bersama milik Dhaifullah. Panggil fungsi submit milik Meizar di halaman konfirmasi.
- **Bukti lulus.** GPS ditolak tetap bisa simpan pin manual. Foto tampil setelah aplikasi dibuka ulang. Pin detail, pencarian, dan tautan berbagi menggunakan koordinat hasil koreksi yang sama. Pengguna lain tidak dapat membuka foto.
- **Koordinasi.** Review bertahap selama fase 2–3. Minta satu anggota lain meninjau PR milik Jeremy sendiri. Jeremy memimpin integrasi dan finalisasi.

### 2 · Petra Panondang Simangunsong — Auth dan Vehicle Management

Branch `feat/uas-auth-vehicles` · Flutter dan API `auth/`, `vehicles/`

- **Fase 2.** Prioritaskan PR login nyata, register, autentikasi request server, pemulihan sesi, profil pengguna aktif, logout dan respons 401. Sambungkan login Flutter ke client yang sudah disediakan. Tambah daftar kendaraan agar form segera bisa memakai ID nyata.
- **Fase 3.** Tambah, lihat, ubah, arsip kendaraan serta pilih kendaraan utama. Tangani akun baru tanpa kendaraan, perubahan kendaraan utama, dan validasi nomor polisi per akun. Larang arsip kendaraan dengan sesi aktif. Jaga agar riwayat kendaraan yang diarsipkan tetap terbaca.
- **Bukti lulus.** Pengguna A tidak dapat melihat atau mengubah data B. Login bertahan setelah restart selama kredensial sesi valid. Logout membersihkan data akun serta memicu pembatalan pengingat lokal akun tersebut melalui layanan Dhaifullah.

### 3 · Muhammad Meizar Salman — Form, pembuatan sesi dan tarif

Branch `feat/uas-form-cost` · Flutter dan API `catalog/`, `parking_create/`, `tariff/`

- **Fase 2.** Hubungkan kota dan tempat ke API. Pertahankan mode terstruktur dan bebas. Tambahkan pemilihan kendaraan serta indoor/outdoor, lantai, zona, pilar, patokan dan tarif. Buat kalkulator biaya serta contoh uji batas. Sediakan fungsi submit yang bisa dipanggil Jeremy.
- **Fase 3.** Selesaikan `POST /sessions` bersama helper media Jeremy. Validasi pemilik, kendaraan, kota dan tempat. Cegah dua sesi aktif untuk kendaraan yang sama, termasuk saat dua request masuk bersamaan. Simpan aturan tarif pada sesi. Setelah server sukses, panggil layanan pengingat milik Dhaifullah dan beri tahu Home untuk refresh.
- **Bukti lulus.** Dua kendaraan dapat aktif bersamaan. Request ganda untuk kendaraan yang sama tidak membuat duplikat. Upload gagal tidak membuang draft. Nilai biaya pada batas waktu cocok dengan contoh bagian 5.

### 4 · Muhammad Dhaifullah Safarullah — Detail, pengingat, penyelesaian dan berbagi

Branch `feat/uas-detail-reminders` · Flutter dan API `parking_detail/`, `reminders/` · Flutter `sharing/`

- **Fase 2.** Buat detail berdasarkan ID dari server, tampilkan foto, lokasi, area, durasi, biaya berjalan dan status. Sediakan fungsi jadwal, ubah, nonaktifkan dan batalkan pengingat per sesi. Hubungkan layanan ke alur simpan dan logout melalui kontrak.
- **Fase 3.** Selesaikan sesi secara aman untuk request berulang, simpan waktu serta estimasi biaya akhir menggunakan kalkulator server Meizar. Batalkan pengingat sesi itu setelah respons sukses. Ketuk notifikasi membuka sesi terkait setelah pengecekan akun. Tambah perpanjang pengingat, pengingat sebelum jam berbayar berikutnya dan berbagi pin melalui menu berbagi Android.
- **Bukti lulus.** Izin ditolak tidak membatalkan parkir. Mengganti jadwal tidak menghasilkan notifikasi ganda. Menyelesaikan satu sesi tidak membatalkan sesi lain. Penerima tautan dapat membuka pin tanpa akun Spark.

### 5 · Ariz Taufani Aqilah — Home, History dan Statistics

Branch `feat/uas-overview-history` · Flutter dan API `overview/`, `history/`, `statistics/`

- **Fase 2.** Buat endpoint daftar sesi milik pengguna. Hubungkan Home dan History ke data server. Buat `ParkingCard` untuk kedua halaman. Tampilkan kendaraan, lokasi, durasi dan estimasi biaya. Perbarui daftar setelah simpan, selesai, ganti akun dan kembali ke halaman.
- **Fase 3.** Tambahkan pencarian tempat, filter kendaraan dan tanggal, urut tanggal/durasi, jumlah sesi selesai, total dan rata-rata durasi, total estimasi biaya, serta lokasi paling sering dikunjungi. Pakai filter yang sama pada daftar dan ringkasan. Uji kondisi kosong, koneksi gagal dan coba lagi.
- **Bukti lulus.** Hasil statistik cocok dengan perhitungan manual dari seed. Sesi aktif tidak masuk ringkasan selesai. Filter per kendaraan dan periode konsisten. Tampilan tidak overflow pada layar kecil.

**Pembagian beban** — Jeremy menyiapkan fondasi dan review, sehingga pembuatan sesi di server dipegang Meizar dan fitur berbagi dipegang Dhaifullah. Ariz mendukung pengecekan konsistensi UI seluruh halaman. Petra membantu pengujian akses lintas akun. Pemilik modul memperbaiki bug masing-masing.

## 5. Kontrak integrasi yang harus dikunci di fase 0

### Database dan API

Enam tabel awal cukup untuk scope ini.

| Tabel | Isi dan aturan utama |
|---|---|
| `users` | ID, nama, email unik dan hash kata sandi jika memakai auth sendiri. |
| `vehicles` | Pemilik, nama, tipe, pelat, warna, status utama, waktu arsip. Hanya satu kendaraan utama per akun yang memiliki kendaraan aktif. |
| `cities` | ID, nama dan pusat kota untuk titik awal pemilihan manual. |
| `parking_places` | Kota, kategori, nama dan titik acuan opsional. Nama manual tetap didukung tanpa ID tempat. |
| `parking_sessions` | Pengguna, kendaraan, kota, tempat, mode, lingkungan, lantai, zona, pilar, catatan, koordinat dan sumbernya, status, waktu, aturan tarif, pengingat, serta estimasi biaya akhir. |
| `parking_photos` | ID sesi, jenis foto (kendaraan atau patokan), referensi file server. Maksimal satu per jenis per sesi. Jangan simpan path perangkat sebagai lokasi file server. |

Semua endpoint di bawah memakai awalan `/api`. Selain health, registrasi dan login, server memeriksa identitas pengguna, serta kepemilikan objek bila relevan. Nama akhir field dan model harus identik pada semua contoh JSON sebelum branch dibagi.

| Pemilik | Endpoint minimum | Fungsi |
|---|---|---|
| Jeremy | `GET /health`, `GET /photos/:id` | Koneksi DB serta akses media berizin. Upload melalui endpoint pembuatan sesi. |
| Petra | `POST /auth/register`, `POST /auth/login`, `GET /auth/me` | Daftar, masuk, pulihkan akun. Untuk JWT sederhana, logout menghapus token lokal dan data akun. Dokumentasikan masa berlaku. |
| Petra | `GET /vehicles`, `POST /vehicles`, `GET /vehicles/:id`, `PATCH /vehicles/:id` | CRUD dengan arsip dan pilihan utama lewat PATCH. |
| Meizar | `GET /cities`, `GET /places?cityId=...`, `POST /sessions` | Referensi dan pembuatan sesi beserta foto. |
| Dhaifullah | `GET /sessions/:id`, `PATCH /sessions/:id/reminder`, `PATCH /sessions/:id/complete` | Detail, pengingat dan penyelesaian. |
| Ariz | `GET /sessions`, `GET /statistics` | Daftar aktif, riwayat dan agregasi berdasarkan filter yang sama. |

**Usulan kontrak teknis**

- ID selalu string dalam JSON. Waktu ISO 8601 UTC dari server, tampilan waktu perangkat. Untuk filter tanggal, aplikasi mengubah awal hari lokal dan awal hari berikutnya ke UTC, lalu server menggunakan batas awal inklusif dan akhir eksklusif. Seluruh nominal berupa bilangan bulat rupiah.
- Respons sukses JSON memakai `{"data": ...}`. Respons gagal memakai `{"error":{"code":"ACTIVE_SESSION_EXISTS","message":"Kendaraan masih diparkir."}}`. Sepakati 401 untuk sesi login tidak valid, 404 untuk objek yang tidak dapat diakses, 409 untuk konflik sesi, 422 untuk input, 5xx untuk kegagalan server.
- `POST /sessions` memakai multipart dengan field `payload` berupa JSON, `vehiclePhoto` wajib, dan `landmarkPhoto` opsional. Untuk kerja paralel, Jeremy menyediakan fungsi terima, baca, dan bersihkan foto. Meizar memiliki handler POST, validasi dan transaksi sesi. Bersihkan file yang sudah ditulis bila transaksi gagal.
- Contoh payload berikut dipakai bersama untuk tes. ID menyesuaikan seed. Untuk parkir bebas gunakan nama opsional dan kosongkan kategori serta ID tempat. Untuk kategori event atau lainnya, nama tempat wajib diisi. Koordinat ilustratif, bukan lokasi kendaraan nyata.

```json
{
  "vehicleId": "v1",
  "cityId": "c1",
  "mode": "structured",
  "category": "mall",
  "placeId": "m1",
  "environment": "indoor",
  "floor": "B2",
  "zone": "C",
  "pillar": "12",
  "notes": "Dekat lift utama",
  "latitude": -6.914744,
  "longitude": 107.60981,
  "locationSource": "manual",
  "tariff": {
    "type": "hourly",
    "firstHour": 5000,
    "nextHour": 4000,
    "maxPerSession": 30000
  },
  "reminderMinutes": 45
}
```

- Kembalikan `id`, `status`, `startedAt`, `completedAt`, `reminderAt`, `finalEstimatedCost`, ringkasan kendaraan, nama lokasi, data foto, serta field lokasi dan tarif. Gunakan ID dari server untuk detail. Login pengguna menentukan pemilik, tanpa menerima `userId` dari form.
- `GET /sessions` mendukung `status`, `q`, `vehicleId`, `from`, `to`, `sort`, dan `order`. Ringkasan memakai sesi selesai berdasarkan `completedAt`, filter yang sama tanpa urutan. Nama tempat kosong tidak ikut pemilihan tempat terfavorit.
- Satu sesi aktif per kendaraan. Gunakan transaksi dengan penguncian kendaraan ketika membuat sesi dan mengarsipkan kendaraan. Untuk kegagalan jaringan setelah kirim, muat ulang sesi aktif sebelum pengguna mengirim ulang. Penyelesaian berulang harus mengembalikan hasil pertama tanpa mengubah waktu atau biaya.

### Aturan yang gampang menimbulkan konflik

| Titik integrasi | Keputusan |
|---|---|
| Form ke kamera | Meizar mengisi draft, Jeremy memperbarui foto dan pin pada draft yang sama. Kembali satu halaman mempertahankan isian. Batalkan seluruh alur untuk membuang draft. |
| Simpan ke Home | Jeremy memanggil submit Meizar. Sesudah HTTP 201, Meizar memanggil layanan pengingat Dhaifullah jika dipilih. Kegagalan jadwal menghasilkan peringatan terpisah. Jeremy kembali ke Home dan Ariz memuat ulang daftar. |
| Detail ke pencarian | Dhaifullah membuka halaman Jeremy dengan ID sesi. Tombol selesai di kedua halaman menjalankan satu aksi penyelesaian milik Dhaifullah. |
| Biaya aktif ke riwayat | Meizar menyediakan perhitungan berjalan Flutter dan perhitungan akhir server dengan contoh uji yang sama. Ariz dan Dhaifullah menggunakan fungsi bersama. Nilai akhir di riwayat berasal dari server. |
| Pengingat | Satu jadwal aktif per sesi, pilih durasi atau sebelum kenaikan tarif. Perpanjang dari jadwal yang masih berlaku atau dari waktu sekarang jika sudah lewat. Ganti jadwal lama, batalkan ketika selesai atau logout. Setelah login ulang, pulihkan jadwal yang masih berlaku untuk akun yang aktif. Gunakan ID notifikasi yang stabil. |
| Riwayat dan statistik | Ariz menggunakan data sesi selesai. Durasi dihitung dari waktu server. Sesi aktif dan nominal yang belum final dikecualikan. |

### Aturan biaya dan contoh uji

Tiga jenis tarif adalah gratis, tetap per sesi, dan progresif per jam. Untuk tarif per jam, jam pertama terhitung saat mulai. Setiap bagian jam berikutnya dibulatkan ke atas. Gunakan batas maksimum per sesi jika ada. Tarif ditentukan pengguna atau preset yang dapat diedit. Hasil selalu diberi label **estimasi**.

| Contoh | Estimasi yang diharapkan |
|---|---:|
| Gratis selama 3 jam | Rp0 |
| Tetap Rp7.000 selama 3 jam | Rp7.000 |
| Progresif Rp5.000 pertama, Rp4.000 berikutnya, tepat 60 menit | Rp5.000 |
| Progresif yang sama, 60 menit 1 detik | Rp9.000 |
| Progresif yang sama, 2 jam 35 menit | Rp13.000 |
| Progresif yang sama, 10 jam, batas per sesi Rp30.000 | Rp30.000 |

Pengingat sebelum kenaikan tarif hanya ditawarkan bila biaya masih bisa naik. Untuk contoh di atas, pengguna bisa memilih pengingat 10 menit sebelum kenaikan berikutnya. Bila waktu pengingat sudah lewat, tawarkan waktu berikut yang masuk akal. Hindari janji presisi detik pada notifikasi Android.

### Berbagi lokasi dan petunjuk jalan

Ambil pin **akhir yang sudah disimpan**, termasuk setelah digeser manual. Buat URL menggunakan pembentuk URI agar pemisah koordinat terenkode. Gunakan titik desimal.

- [Contoh pin yang dibagikan lewat menu berbagi Android](https://www.google.com/maps/search/?api=1&query=-6.914744%2C107.60981)
- [Contoh rute berjalan kaki untuk tombol Temukan Kendaraan](https://www.google.com/maps/dir/?api=1&destination=-6.914744%2C107.60981&travelmode=walking)

Tampilkan pratinjau sebelum berbagi. Isi bawaan cukup tautan titik. Pengguna dapat memilih menyertakan lantai, zona dan patokan. Jangan sertakan token, ID sesi, pelat, tautan privat foto atau catatan lain secara otomatis. Bila pin menunjuk gedung, jelaskan bahwa petunjuk lantai dan foto membantu pencarian di dalam gedung. Sediakan salin tautan bila menu berbagi tidak dapat dibuka.

## 6. Aturan Git dan urutan review

| Area rawan konflik | Pemilik perubahan |
|---|---|
| `lib/main.dart`, route global, registrasi provider, tema dan kontrak bersama | Jeremy |
| `pubspec.yaml`, lockfile, manifest, Gradle, dependensi backend | Jeremy menggabungkan permintaan dependensi sebelum pembagian branch |
| `backend/prisma/schema.prisma`, migrasi, seed, router utama, contoh environment | Jeremy. Anggota mengusulkan perubahan spesifik lewat grup sebelum mengubah kontrak. |
| Halaman dan kode API fitur | Masing-masing pemilik pada bagian 4. Pisahkan file pemilik GET daftar, GET detail dan POST sesi. |
| Dokumentasi | Anggota menulis catatan di `docs/progress/<modul>.md` berisi tanggal, progres, kendala, solusi, bukti dan PR. Jeremy memperbarui PRD setiap akhir fase serta merangkum README dan TECH_SPEC. |

**Batas file lama** — Petra menangani halaman login dan registrasi. Meizar menangani form tambah parkir. Jeremy menangani kamera dan konfirmasi. Dhaifullah menangani detail. Ariz menangani Home dan History. Saat file lama dipindah, pemilik tunggal memindahkan halaman beserta tesnya. Jeremy menangani penghapusan AppState lama setelah semua pemanggil berpindah.

**Cara kerja paralel**

1. Setiap anggota mulai dari versi fondasi yang sama. Pemilik halaman bekerja dengan fixture sesuai kontrak. API diuji dengan seed dan tes khusus sebelum UI siap.
2. PR pertama berisi alur terkecil yang berfungsi. Prioritaskan middleware Petra, komponen media Jeremy, kontrak biaya Meizar, layanan pengingat Dhaifullah, dan daftar sesi Ariz. Kelimanya bisa dikembangkan bersamaan.
3. Jeremy meninjau PR kecil setiap hari. Urutan integrasi ke `main` yang disarankan adalah autentikasi → kendaraan dan katalog → foto, tarif dan pengingat → pembuatan sesi → daftar dan detail → penyelesaian, pencarian, berbagi dan statistik. Ini urutan integrasi, semua branch fitur bisa berjalan serentak.
4. Pemilik menarik pembaruan `main` sebelum meminta review. Setelah PR masuk, lanjutkan pekerjaan berikut dari `main` terbaru. Hindari memformat ulang file milik tim lain atau mengubah nama field sendiri.
5. Setiap PR memuat ringkasan, FR, file bersama yang terdampak, cara uji, hasil aktual dan screenshot atau contoh respons jika relevan. Sertakan minimal satu alur sukses dan satu alur gagal. Pemilik modul memperbaiki temuan reviewer.
6. Jika kontrak harus berubah, Jeremy memperbarui contoh dan kontrak lebih dulu. Identifikasi pemilik yang terdampak dan uji kembali alurnya sebelum merge. Jangan menunggu hari terakhir untuk menyatukan branch.

## 7. Fase 4–5 · Checklist review dan penilaian

### Uji integrasi di perangkat Android

- [ ] Instalasi dari clone bersih, migrasi, seed, dan login dua akun. Pastikan build demo menggunakan server yang dapat diakses melalui jaringan lokasi presentasi.
- [ ] Jalankan `flutter analyze`, `flutter test`, tes backend, dan build APK. Jalankan APK di HP fisik untuk kamera, lokasi, peta, tautan dan notifikasi. Catat hasil dan perangkat yang benar-benar digunakan.
- [ ] Buat sesi outdoor dengan GPS, geser pin, simpan, tutup aplikasi lalu buka kembali. Buktikan sesi dan foto berasal dari server, serta pin di detail cocok.
- [ ] Buat sesi indoor dengan izin GPS ditolak, pilih titik manual, masukkan lantai, zona, pilar dan foto patokan. Tunjukkan kondisi peta gagal dimuat dan tombol coba lagi.
- [ ] Uji dua kendaraan dan dua sesi aktif, penolakan sesi ganda, unggah gagal, token tidak valid, akun tanpa data, serta akses milik akun lain.
- [ ] Uji izin notifikasi ditolak, notifikasi benar-benar muncul saat diizinkan, perubahan jadwal, ketuk notifikasi dan pembatalan sesi yang tepat. Uji dari perangkat sebelum demo karena jadwal saat ini bersifat tidak presisi.
- [ ] Buka Temukan Kendaraan, periksa dua marker bila GPS tersedia, jarak dan penghentian pembaruan saat keluar. Uji berbagi ke perangkat lain tanpa akun Spark memakai lokasi simulasi.
- [ ] Selesaikan satu sesi. Cocokkan biaya akhir dengan tabel uji, pastikan sesi lain tetap aktif dan ringkasan berubah tepat satu kali. Bandingkan filter tanggal dan kendaraan dengan seed.
- [ ] Putuskan koneksi saat simpan, periksa pesan kegagalan dan isi draft. Sambungkan ulang lalu pastikan tidak ada sesi duplikat. Pastikan versi akhir tidak diam-diam memakai mock ketika server gagal.

### Bukti menurut rubrik H

| Bobot | Bukti yang disiapkan |
|---|---|
| Fitur wajib 20% | Delapan aspek masing-masing 2,5% dapat ditunjukkan dalam satu demo, mencakup routing, DB, API, file lokal, kamera, error handling, peta dan notifikasi. Simpan catatan persetujuan penggunaan OSM jika tersedia. |
| Stabilitas 5% dan UI/UX 15% | Uji langsung di HP, konsistensi komponen, input, tombol, loading, error, retry, status kosong, dan layar kecil. |
| Arsitektur 10% dan kerapian 5% | Jelaskan alur widget → Provider → aturan bisnis → repository → API. Tunjukkan reuse komponen, struktur folder serta tes perhitungan. State management tetap wajib pada D.6. |
| PRD 8% dan GitHub 7% | Problem, solusi, prioritas dan progres berkala. Cek nama repo, akses dosen, link LMS, minimal 40 commit bertahap selama pengerjaan serta kontribusi lima anggota. README wajib mencantumkan nama, deskripsi, fitur, demo, anggota. Tambahkan setup, fungsi library dan cara uji. |
| Demo 7%, wawancara 18%, kesiapan 5% per individu | Tiap anggota menjelaskan fitur, aturan, keputusan library, satu potongan kode dan satu kegagalan yang ditangani. Latih pergantian pembicara tanpa berganti perangkat. |

Pedoman menetapkan tautan repo di LMS paling lambat minggu ke-6 dan batas commit H−1 untuk presentasi. Periksa bahwa tautan yang dikumpulkan masih dapat diakses bila repo berganti nama. Riwayat yang ditemukan berisi 74 commit, termasuk merge. Belum ada dasar untuk menyimpulkan wajib menambah 40 commit baru khusus UAS. Jaga kontribusi nyata dan bertahap.

### Skenario demo 10 menit dan wawancara 5 menit

| Menit | Pembicara | Demonstrasi |
|---|---|---|
| 0–1 | Jeremy | Masalah parkir bertingkat dan alur Flutter → API → PostgreSQL. |
| 1–2 | Petra | Login, kendaraan dan pemisahan data pengguna. |
| 2–4 | Meizar | Form lokasi, tarif dan validasi kendaraan dengan sesi aktif. |
| 4–6 | Jeremy | Foto, pin manual, simpan, buka ulang dan temukan kendaraan. |
| 6–8 | Dhaifullah | Pengingat, tautan Google Maps, detail dan penyelesaian sesi. |
| 8–9 | Ariz | Perubahan Home, riwayat dan hasil filter statistik. |
| 9–10 | Tim | Tunjukkan respons gagal dan pemulihan, lalu simpulkan hasil. |
| 10–15 | Semua | Wawancara teknis individu sesuai pertanyaan dosen. |

Siapkan satu sesi dengan notifikasi yang dijadwalkan sebelum giliran demo dan satu rekaman uji sebagai cadangan. Seluruh anggota hadir minimal 10 menit lebih awal. Siapkan aplikasi, server, jaringan, akun demo, perangkat dan kabel sebelum masuk.

## 8. Rujukan

- Pedoman Project Akhir PPB 2026/2027 dari kelas, khususnya C.2–C.4, D, E, F dan H. Klarifikasi penggunaan OpenStreetMap berasal dari koordinator.
- [Repository Spark versi UTS](https://github.com/solc1us/spark/tree/49ca505bcdbff098620b7a451ed2b0479cad3825) dan tautan PR pada bagian 4.

- [Google Maps URLs untuk pin dan petunjuk arah](https://developers.google.com/maps/documentation/urls/get-started), [kebijakan tile OpenStreetMap](https://operations.osmfoundation.org/policies/tiles/) dan [penyimpanan foto kamera image_picker](https://pub.dev/packages/image_picker#permanently-storing-images-and-videos).
