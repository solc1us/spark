# Spark • Phase 1

Flutter tetap di root. Backend NestJS dengan TypeScript ada di `backend/`. Tiap anggota menjalankan PostgreSQL sendiri di laptop. HP hanya mengakses API. Gunakan [roadmap](ROADMAP-UAS.md), [kontrak REST](contracts/API.md) dan [contoh JSON](contracts/examples.json) sebagai acuan Phase 2.

## 1. Jalankan server lokal

Gunakan Node.js 22.12+ pada seri 22 atau Node.js 24, npm, PostgreSQL lokal, Flutter dengan Dart 3.13.3 atau lebih baru, dan Android SDK untuk uji perangkat. Contoh berikut memakai PowerShell. Gunakan terminal di root repo.

1. Jika belum memiliki database pengembangan Spark, buat database kosong `spark_dev` milik role lokal yang dapat membuat tabel di skema public. Misalnya, jika role `spark` sudah ada, jalankan `createdb -h 127.0.0.1 -U postgres -O spark spark_dev`. Bisa juga gunakan pgAdmin dan role yang sudah ada.
2. Masuk ke `backend`, lalu salin konfigurasi sekali.

```powershell
cd backend
if (!(Test-Path .env)) { Copy-Item .env.example .env }
```

3. Isi `DATABASE_URL` dengan role, kata sandi yang di-encode untuk URL, port dan nama database lokal tersebut. Isi `SEED_PASSWORD` minimal 10 karakter untuk akun uji. Siapkan `JWT_SECRET` acak untuk Phase 2, misalnya dengan `node -p "require('node:crypto').randomBytes(32).toString('hex')"`. Jangan bagikan isi .env.
4. Jalankan tiap perintah berurutan. Hentikan jika ada error. Migrasi menggunakan SQL yang disimpan di repo, termasuk indeks unik untuk kendaraan utama dan sesi aktif. Jangan memakai db push atau reset.

```powershell
npm ci
npm run db:validate
npm run db:generate
npm run db:migrate
npm run db:status
npm run db:seed
npm run build
npm run lint
npm test
npm run test:db
npm run dev
```

Buka [health](http://127.0.0.1:3000/api/health). Respons normal adalah HTTP 200 dengan `{"data":{"database":"ok"}}`. Saat PostgreSQL tidak dapat dijangkau, API mengembalikan 503. Proses server perlu tetap hidup. Daftar route tersedia di [Swagger](http://127.0.0.1:3000/api/docs). Gunakan `npm run build` dan `npm start` untuk menjalankan hasil kompilasi tanpa mode watch.

Data awal memuat dua kota, dua mall, akun `demo@example.test` dengan dua kendaraan dan dua sesi (s1 aktif indoor, s2 selesai outdoor), serta `empty@example.test` tanpa kendaraan atau riwayat. Gambar seed hanya PNG kecil untuk tes. Seed kedua mempertahankan data dan sandi yang sudah ada. Jalankan tes database pada database pengembangan yang baru di-seed karena tes memeriksa kondisi awal tersebut.

## 2. Periksa Flutter

Buka terminal kedua di root repo. Tes terakhir dalam blok ini memanggil API lokal melalui Dio dan memerlukan server aktif.

```powershell
flutter pub get
flutter analyze lib test tool
flutter test
flutter test tool/health_test.dart
```

Untuk emulator Android standar gunakan `flutter run -t lib/main_phase1.dart`. Alamat default adalah `http://10.0.2.2:3000/api`. Untuk HP Android dengan USB debugging aktif, izinkan koneksi ADB ke laptop lalu jalankan perintah berikut.

```powershell
adb reverse tcp:3000 tcp:3000
flutter run -t lib/main_phase1.dart --dart-define=API_BASE_URL=http://127.0.0.1:3000/api
```

Jika memakai Wi-Fi privat, bind HOST di .env ke IPv4 LAN laptop dan restart server. Gunakan IP yang sama pada API_BASE_URL. Batasi akses port 3000 ke jaringan uji dan biarkan PostgreSQL pada loopback. HTTP lokal hanya untuk debug dan data uji.

Tekan **Cek koneksi**. Pesan yang diharapkan adalah **API dan PostgreSQL terhubung.** Matikan API dan coba lagi untuk memeriksa pesan gagal. Nyalakan kembali API. Dua kartu adalah contoh sesi yang sama sebelum dan sesudah selesai. Buka keempat rute pengembangan dan periksa nama pemilik modul. Jalankan `flutter run` terpisah untuk memastikan alur UTS tetap terbuka dengan data mock.

## 3. Mulai kerja paralel

Hanya GET /api/health yang sudah berfungsi penuh. Register dan login masih 501. Semua rute privat menolak akses dengan 401 sampai Petra memasang verifikasi JWT. Tes memakai override RequireUserGuard pada Nest TestingModule agar handler privat bisa diuji terpisah. Tidak ada header khusus untuk melewati autentikasi server.

Daftarkan Provider di `lib/features/<folder>/providers.dart` masing-masing. Edit controller dan tambahkan service pada modul di `backend/src/modules/<modul>/`. Inject `PrismaService` untuk akses database dan gunakan DTO dengan class-validator pada endpoint yang diimplementasikan. Kontrak model dan metode ada di `lib/core/models/`. Salin pola tes dari `backend/test/app.test.ts`. Setiap endpoint yang selesai perlu tes sukses, validasi dan hak akses yang relevan.

| Pemilik | Branch | Folder Provider | Pekerjaan pertama |
|---|---|---|---|
| Jeremy | feat/uas-capture-find | capture | Foto, pin OSM, penyimpanan media dan pencarian kendaraan |
| Petra | feat/uas-auth-vehicles | auth | JWT, login, pemulihan akun dan kendaraan |
| Meizar | feat/uas-form-cost | parking_create | Katalog, form, submit sesi dan kalkulator tarif |
| Dhaifullah | feat/uas-detail-reminders | parking_detail | Detail, pengingat, selesai sesi dan berbagi pin Google Maps |
| Ariz | feat/uas-overview-history | overview | Daftar aktif, riwayat, filter dan statistik |

Meizar memulai ParkingDraftProvider. Jeremy mengisi foto dan pin lalu memanggil createSession milik Meizar. Setelah HTTP 201, Meizar memanggil scheduleReminder milik Dhaifullah jika dipilih. Ariz memuat ulang Home. Tombol selesai pada detail dan pencarian menggunakan completeSession yang sama. Kalkulator server ada di tariff/tariff.module.ts dan penyimpanan foto di media/storage.ts. Keduanya masih berupa antarmuka.

Sebelum membagikan SHA awal, Jeremy memeriksa instalasi bersih, build APK debug, koneksi HP, empat rute dan login UTS. Setelah fondasi masuk main, semua anggota membuat branch dari SHA yang sama. Jeremy mengoordinasikan perubahan skema, dependensi, kontrak dan file registrasi bersama. GitHub Issues tidak diperlukan dalam alur ini.
