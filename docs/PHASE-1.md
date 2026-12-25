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

Edit controller/service di `backend/src/modules/<modul>/`. Inject `PrismaService` dan gunakan DTO dengan class-validator. Ganti hanya tes 501 milik modul dengan tes sukses, validasi, dan akses akun lain yang relevan; jangan edit daftar rute global. Lihat [panduan tes backend](../backend/test/contract-guards.md) untuk fixture `buildTestApp({ userId: 'u1' })`, akun `u2`, guard asli (tanpa `userId`), dan override service.

| Pemilik | Branch | Folder Provider | Pekerjaan pertama |
|---|---|---|---|
| Jeremy | feat/uas-capture-find | capture | Foto, pin OSM, penyimpanan media dan pencarian kendaraan |
| Petra | feat/uas-auth-vehicles | auth | JWT, login, pemulihan akun dan kendaraan |
| Meizar | feat/uas-form-cost | parking_create | Katalog, form, submit sesi dan kalkulator tarif |
| Dhaifullah | feat/uas-detail-reminders | parking_detail | Detail, pengingat, selesai sesi dan berbagi pin Google Maps |
| Ariz | feat/uas-overview-history | overview | Daftar aktif, riwayat, filter dan statistik |

### Kontrak bersama dan pengujian mandiri

- Model JSON: `lib/core/models/contracts.dart`; antarmuka: `lib/core/models/modules.dart`. Petra memasok `Authentication` dan `VehicleAccess`; Meizar `ParkingCreator` dan `CalculateCost`; Dhaifullah `ParkingDetail` dan `ReminderScheduler`; Ariz `ParkingOverview`. Jeremy memiliki komponen `ParkingMap` dan kontrak `PhotoStorage` di backend. Untuk penyelesaian gunakan `ParkingDetail.completeSession` yang sama di Detail dan Temukan Kendaraan.
- Daftarkan implementasi satu kali di `lib/features/<modul>/providers.dart`. Urutan di `lib/core/providers.dart`: token → lifecycle → API → draft → akun → tarif → detail/pengingat → overview → pembuatan → capture. Gunakan `ListenableProvider<VehicleAccess>` (demikian juga `Authentication` dan `ParkingOverview`), dan `Provider<ParkingCreator>` untuk layanan biasa. Provider membaca dependency yang sudah terdaftar di atasnya; jangan buat dependensi sirkular. Refresh Home/History dari pemanggil setelah kembali dari alur, bukan lewat dependency dari Detail ke Overview.
- Tes UI: bungkus widget dengan `MultiProvider` berisi `ListenableProvider<VehicleAccess>.value(value: fakeVehicles)` dan `Provider<ParkingCreator>.value(value: fakeCreator)`, atau sisipkan override di bawah provider produksi namun di atas widget target. `test/support/fake_dependencies.dart` menyediakan semua fake lintas fitur; lihat `test/features/parking_create/independent_dependencies_test.dart`. Letakkan tes baru di `test/features/<modul>/`. `test/legacy/` mempertahankan regresi UTS (Jeremy mengoordinasikan tes lintas layar; Meizar memiliki tes form). Fake tidak masuk entrypoint produksi dan tidak dipakai sebagai fallback API.
- **Navigasi:** `findVehicle` dan `uasParkingDetail` membutuhkan ID sesi `String` nonkosong; detail UTS (`parkingDetail`) juga tetap menerima ID string. `vehicleForm` tanpa argumen untuk tambah, ID kendaraan untuk edit. `statistics` menerima `HistoryFilters` (tanpa argumen = default). `uasCapturePhoto` dan `uasConfirmLocation` menerima instance `ParkingDraftProvider` yang sama dengan form dan draft aktif. Argumen invalid menampilkan halaman yang bisa ditutup. Route `capturePhoto`/`confirmLocation` tanpa awalan UAS tetap milik UTS.
- **Draft:** Form UAS memanggil `start()` sekali di awal alur; semua langkah membaca instance `ParkingDraftProvider` dari `lib/core/providers.dart` dan mengubahnya dengan `edit()`. Back antarlangkah tidak mengosongkan draft; keluar dari seluruh alur memanggil `clear()`. `submit(creator)` mengosongkan draft setelah server sukses dan mempertahankannya ketika gagal. Meizar menangani pemanggilan pengingat setelah HTTP 201 tanpa mengubah sukses penyimpanan menjadi gagal; Ariz memuat ulang Home. JSON dibuat dengan `toPayload()`, path kedua foto hanya untuk membaca file multipart. UTS tetap memakai `AppState.parkingDraft` dan route UTS: pindahkan ketiga langkah bersama, jangan menyalin atau menyinkronkan kedua draft.
- **Sesi akun:** Petra memakai `SessionLifecycle.establish()` untuk menyimpan token sebelum memublikasikan pengguna dan `logout()` untuk keluar; jangan tulis `TokenStore` langsung. Login/register dikirim dengan `authenticated: false`. `SessionLifecycle` memberi notifikasi `expired` hanya untuk 401 sesi yang masih berlaku, atau `logout` untuk keluar eksplisit. Draft sudah mendengar lifecycle. Provider akun, kendaraan, detail, dan overview membersihkan pengguna/cache/filter secara sinkron saat sinyal tersebut; gunakan revisi `snapshot()` untuk mengabaikan respons lama yang masih berjalan. Provider pengingat mendaftarkan listener saat dibuat (eager jika perlu untuk jadwal yang sudah tersimpan), menangkap ID/jadwal akun lama, lalu membatalkan pengingat miliknya saja. Lepas listener saat `dispose`. Jangan menunggu pembatalan async sebelum mengosongkan cache; pisahkan error pembatalan dari logout. Akhiri sesi lama sebelum berganti akun. Tidak ada redirect/login/logout produksi di fondasi ini.
- **Respons sesi:** pakai `select: parkingSessionSelect`, lalu `toParkingSessionResponse(row)` dari `backend/src/common/parking-session-response.ts` untuk create/detail/reminder/complete/active/history. Pemilik endpoint tetap memfilter kepemilikan dan menentukan query/transaksi. Jeremy memiliki mapper bersama; jangan membuat variasi respons per endpoint. Simpan output dalam envelope `data`.
- **Tarif:** `backend/src/common/tariff.ts` (detik) dan `CalculateCost` Flutter (`Duration`) memakai [tariff-cases.json](contracts/tariff-cases.json). NestJS membaca fixture relatif terhadap file tes (`resolve(__dirname, ...)`) dan memakai `elapsedSeconds`; Flutter memakai `File('docs/contracts/tariff-cases.json')` dari root, `Tariff.fromJson` dan `Duration(seconds: elapsedSeconds)`. Kedua tes harus membandingkan hasil kalkulator dengan `expectedRupiah` setelah Meizar mengimplementasikannya. Potong durasi ekstra di bawah satu detik (`inSeconds`), detik tidak negatif, nominal integer rupiah. Tarif per jam mengenakan jam pertama pada detik nol, lalu setiap jam tambahan yang sudah dimulai; batas diterapkan terakhir.
- **Persetujuan Jeremy:** perubahan `lib/core/`, route/entrypoint, registrasi bersama, skema/migrasi/seed Prisma, `backend/src/app.module.ts`, `configure-app.ts`, `backend/src/common/`, kontrak/dokumen bersama, fixture lintas fitur, file konfigurasi/dependensi/lockfile, Android manifest/Gradle. Masing-masing pemilik mengubah folder dan tes fiturnya tanpa mengedit file koordinasi.

Sebelum membagikan SHA awal, Jeremy memeriksa instalasi bersih, build APK debug, koneksi HP, empat rute dan login UTS. Setelah fondasi masuk main, semua anggota membuat branch dari SHA yang sama. Jeremy mengoordinasikan perubahan skema, dependensi, kontrak dan file registrasi bersama. GitHub Issues tidak diperlukan dalam alur ini.
