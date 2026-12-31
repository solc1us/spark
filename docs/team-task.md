# Spark · Pembagian tugas UAS

**Kelima anggota mulai Phase 2 bersamaan.** Setiap orang mengerjakan Flutter, NestJS, pengujian, dan bukti demo untuk modulnya. Pilih baris nama sendiri, buat branch, lalu mulai dari target PR pertama.

| PIC | Branch | Target PR pertama | Hasil akhir Phase 3 |
|---|---|---|---|
| [Jeremy](#jeremy) | `feat/uas-capture-find` | Penyimpanan foto dan akses foto per akun | Kamera, pin OSM, simpan dan temukan kendaraan |
| [Petra](#petra) | `feat/uas-auth-vehicles` | Login, JWT dan profil aktif | Pemulihan akun, logout dan manajemen kendaraan |
| [Meizar](#meizar) | `feat/uas-form-cost` | Kalkulator tarif Flutter dan NestJS | Form, katalog dan penyimpanan sesi |
| [Dhaifullah](#dhaifullah) | `feat/uas-detail-reminders` | Jadwalkan dan batalkan pengingat per sesi | Detail, penyelesaian dan berbagi lokasi |
| [Ariz](#ariz) | `feat/uas-overview-history` | Daftar sesi aktif milik pengguna | Home, riwayat, filter dan statistik |

**Acuan awal** — [main pada f8d8832](https://github.com/solc1us/spark/tree/f8d88320d75ea5f1b09fa2140a191053ef8c90a0). Saat fondasi ini digabung, hanya `GET /health` yang berfungsi penuh. Login dan register masih mengembalikan 501. Rute privat menolak akses dengan 401 sampai JWT siap. Semua endpoint di bawah memakai awalan `/api`.

## Mulai dari sini

1. Ikuti [setup Phase 1](https://github.com/solc1us/spark/blob/main/docs/PHASE-1.md) untuk Flutter, NestJS dan PostgreSQL lokal masing-masing. Gunakan database khusus pengembangan tanpa BaaS. Pastikan health mengembalikan `database: ok`.
2. Baca [PRD bagian 8](https://github.com/solc1us/spark/blob/main/docs/PRD.md), [TECH_SPEC bagian 4–7](https://github.com/solc1us/spark/blob/main/docs/TECH_SPEC.md), [kontrak API](https://github.com/solc1us/spark/blob/main/docs/contracts/API.md) dan [contoh JSON](https://github.com/solc1us/spark/blob/main/docs/contracts/examples.json). Cocokkan dengan [kontrak Flutter](https://github.com/solc1us/spark/blob/main/lib/core/models/modules.dart) sebelum membuat model atau metode baru.
3. Dari root repo dengan perubahan lokal sudah diamankan, jalankan perintah berikut. Contoh untuk Petra. Ganti nama branch di baris terakhir sesuai tabel dan cukup buat satu branch per anggota.

```bash
git status --short
git fetch origin
git switch main
git pull --ff-only origin main
git rev-parse --short HEAD
git switch -c feat/uas-auth-vehicles
```

Cocokkan SHA awal dengan yang dibagikan Jeremy. Kalau `main` sudah maju, sepakati SHA terbaru di grup. Jika branch sudah ada, gunakan `git switch nama-branch`. Lanjutkan Phase 3 di branch yang sama. Koordinasi lewat grup dan PR tanpa GitHub Issues.

**Cara membaca pembagian tugas** — Folder Flutter relatif terhadap `lib/features/`, modul NestJS terhadap `backend/src/modules/`, dan nama suite terhadap `backend/test/features/`. Folder fitur baru boleh dibuat sesuai kebutuhan. Nomor FR dapat muncul pada dua pemilik saat satu alur melibatkan dua modul.

## Jeremy

**Jeremy Marcelino · Koordinator, kamera, peta dan pencarian**  
FR-002, FR-003, FR-004, FR-005, FR-006, FR-014, FR-025

- Flutter — `capture/`, `find_vehicle/`, `lib/core/widgets/parking_map.dart`. Halaman UTS kamera dan konfirmasi lokasi.
- NestJS — `media/`. Pertahankan `GET /health`. Implementasikan `GET /photos/:id`. Suite `media.test.ts`.
- Uji mandiri — `FakeParkingCreator` dan `FakeParkingDetail` menggantikan layanan Meizar dan Dhaifullah.

**Phase 2**

- [ ] Implementasikan `PhotoStorage.save/read/remove` untuk Meizar. Verifikasi kepemilikan sesi sebelum membaca foto. Kirim byte dan tipe gambar. Foto akun lain menghasilkan 404.
- [ ] Ambil foto kendaraan wajib dan patokan opsional. Simpan di direktori aplikasi, baca ulang untuk pratinjau, lalu bersihkan file sementara saat alur dibatalkan.
- [ ] Gunakan satu `ParkingMap` OpenStreetMap dengan atribusi. Jika GPS gagal, pengguna tetap bisa memilih dan menggeser pin. Saat peta gagal dimuat, sediakan coba lagi tanpa membuang draft.

**Phase 3**

- [ ] Hubungkan konfirmasi ke `draftProvider.submit(creator)`. Saat menyimpan, cegah ketukan ganda dan perubahan draft. Kembali ke Home setelah berhasil.
- [ ] Tampilkan pin akhir, petunjuk indoor, posisi pengguna dan jarak garis lurus saat GPS tersedia. Hentikan pembaruan posisi saat keluar. Buka petunjuk jalan kaki Google Maps. Pakai `ParkingDetail.completeSession(id)` milik Dhaifullah.

**Bukti lulus** — Tolak GPS, tentukan pin manual, simpan lalu buka ulang aplikasi. Foto tetap terbaca dan titik pada detail, pencarian serta tautan berbagi sama. Uji akses foto dari akun kedua.

## Petra

**Petra Panondang Simangunsong · Akun dan kendaraan**  
FR-001, FR-015

- Flutter — `auth/`, `vehicles/`. Halaman UTS login dan register. Daftarkan `Authentication` dan `VehicleAccess` di `auth/providers.dart`.
- NestJS — `auth/`, `vehicles/`. Suite `public-auth.test.ts` dan `account.test.ts`.
- API — `POST /auth/register`, `POST /auth/login`, `GET /auth/me`, `GET /vehicles`, `POST /vehicles`, `GET /vehicles/:id`, `PATCH /vehicles/:id`.
- Uji mandiri — Gunakan `MemoryTokens` dan `FakeReminderScheduler`. Uji autentikasi sesungguhnya dengan guard asli.

**Phase 2**

- [ ] Prioritaskan JWT dan `req.user.id` terverifikasi agar semua modul bisa menguji API privat. Normalisasi email, hash kata sandi, validasi input dan jangan kirim hash ke klien.
- [ ] Sambungkan register, login, profil, pemulihan sesi dan logout melalui `SessionLifecycle`. Bedakan token ditolak dari gangguan jaringan. Sediakan daftar kendaraan dan kendaraan utama untuk form Meizar.

**Phase 3**

- [ ] Tambah, lihat, ubah dan arsipkan kendaraan melalui API. Normalisasi pelat per akun. Kendaraan pertama otomatis utama. Pastikan penggantian utama konsisten dan kendaraan dengan sesi aktif tidak dapat diarsipkan.
- [ ] Dukung `includeArchived=true` untuk riwayat. Saat logout, bersihkan akun dan riwayat navigasi. Koordinasikan pembatalan pengingat dengan Dhaifullah.

**Bukti lulus** — Login bertahan setelah restart. Akun baru menampilkan daftar kosong. Akun B tidak dapat membaca atau mengubah kendaraan A. Respons lama akun A tidak muncul setelah B masuk. Riwayat kendaraan yang diarsipkan tetap tersedia.

## Meizar

**Muhammad Meizar Salman · Form, tarif dan pembuatan sesi**  
FR-005, FR-006, FR-007, FR-008, FR-012, FR-013, FR-018, FR-019, FR-020, FR-021, FR-022, FR-023, FR-024, FR-025

- Flutter — `parking_create/`, katalog dan tarif. Halaman UTS tambah parkir. Daftarkan `CalculateCost` di `tariffProviders` dan `ParkingCreator` di `creationProviders`.
- NestJS — `catalog/`, `parking-create/`, `tariff/`. Suite `creation.test.ts`.
- API — `GET /cities`, `GET /places`, `POST /sessions`.
- Uji mandiri — `FakeVehicleAccess`, `FakeReminderScheduler` dan override `PhotoStorage` di NestJS.

**Phase 2**

- [ ] Implementasikan kalkulator gratis, tetap dan progresif dengan batas opsional di Flutter dan NestJS. Bandingkan keduanya terhadap delapan [kasus tarif](https://github.com/solc1us/spark/blob/main/docs/contracts/tariff-cases.json). Gunakan detik utuh dan rupiah integer.
- [ ] Mulai draft sekali. Isi kendaraan, kota, metode bebas atau terstruktur, kategori, mall sesuai kota atau nama manual, indoor/outdoor, lantai, zona, pilar, catatan, tarif dan durasi pengingat. Pertahankan pilihan B1, B2, R1, R2 dan Lainnya.
- [ ] Uji memilih kendaraan kedua melalui UI. Teruskan draft yang sama ke kamera Jeremy.

**Phase 3**

- [ ] Implementasikan `createSession(draft)` dengan multipart `payload` JSON, `vehiclePhoto` wajib dan `landmarkPhoto` opsional. Validasi pemilik, arsip, relasi kota, koordinat dan tarif. Simpan dalam transaksi. Bersihkan file yang telanjur ditulis jika transaksi gagal.
- [ ] Koordinasikan penguncian kendaraan dengan Petra saat membuat sesi dan mengarsipkan kendaraan. Tolak sesi aktif ganda dengan 409. Sesudah HTTP 201, jadwalkan pengingat yang dipilih melalui Dhaifullah. Laporkan kegagalan jadwal terpisah dari hasil simpan.

**Bukti lulus** — Dua kendaraan bisa aktif bersamaan. Dua permintaan serentak untuk satu kendaraan hanya membuat satu sesi. Unggah gagal mempertahankan draft. Pada contoh progresif, 60 menit bernilai Rp5.000 dan 60 menit 1 detik bernilai Rp9.000.

## Dhaifullah

**Muhammad Dhaifullah Safarullah · Detail, pengingat, penyelesaian dan berbagi**  
FR-009, FR-010, FR-011, FR-012, FR-016, FR-017, FR-024, FR-025

- Flutter — `parking_detail/`, `reminders/`, `sharing/`. Halaman UTS detail dan layanan notifikasi. Daftarkan `ParkingDetail` dan `ReminderScheduler` di `parking_detail/providers.dart`.
- NestJS — `parking-detail/`, `reminders/`. Suite `detail.test.ts`.
- API — `GET /sessions/:id`, `PATCH /sessions/:id/reminder`, `PATCH /sessions/:id/complete`.
- Uji mandiri — `fakeCalculateCost()`, contoh sesi aktif/selesai dan override `TariffService` di NestJS.

**Phase 2**

- [ ] Sediakan pengingat per ID sesi untuk Meizar. Jadwalkan dari `reminderAt` server. Batalkan hanya jadwal terkait. Saat sesi akun berakhir, bersihkan pengingat akun lama dan pulihkan yang masih berlaku setelah login.
- [ ] Baca detail berdasarkan ID. Tampilkan kendaraan, foto, pin, informasi indoor, catatan, waktu, durasi, estimasi dan status. Jika foto gagal dibaca, detail lain tetap bisa digunakan.

**Phase 3**

- [ ] Ubah, perpanjang, matikan atau atur pengingat sebelum kenaikan tarif. Ganti jadwal lama. Ketukan notifikasi membuka detail setelah validasi akun.
- [ ] Gunakan satu `completeSession(id)` untuk detail dan pencarian. Server menetapkan waktu dan biaya akhir memakai kalkulator Meizar. Kosongkan `reminderAt` dan batalkan notifikasi setelah sukses. Permintaan berulang mengembalikan hasil yang sama.
- [ ] Pratinjau dan bagikan [tautan pin Google Maps](https://www.google.com/maps/search/?api=1&query=-6.914744%2C107.60981) lewat menu Android. Ganti koordinat contoh dengan pin tersimpan. Sertakan informasi indoor hanya atas pilihan pengguna. Sediakan salin tautan. Jangan sertakan token, pelat, ID sesi atau URL foto privat.

**Bukti lulus** — Izin notifikasi ditolak tidak menggagalkan parkir. Perubahan jadwal tidak menggandakan notifikasi. Kirim dua permintaan selesai untuk sesi yang sama. Pastikan biaya dan waktunya tetap, serta jadwal sesi lain tidak terpengaruh. Penerima tanpa akun Spark dapat membuka tautan.

## Ariz

**Ariz Taufani Aqilah · Home, riwayat dan statistik**  
FR-007, FR-008, FR-011, FR-024, FR-026

- Flutter — `overview/`, `history/`, `statistics/`. Halaman UTS Home dan History. Daftarkan `ParkingOverview` di `overview/providers.dart`.
- NestJS — `overview/`, `statistics/`. Suite `overview.test.ts`.
- API — `GET /sessions`, `GET /statistics`.
- Uji mandiri — `FakeAuthentication`, `FakeVehicleAccess`, `FakeParkingDetail` dan `fakeCalculateCost()`.

**Phase 2**

- [ ] Muat sesi milik akun aktif dengan status `active` atau `completed`. Gunakan ulang `ParkingCard` untuk kendaraan, lokasi, durasi dan estimasi. Kirim ID ke detail UAS.
- [ ] Muat ulang daftar saat kembali dari simpan atau selesai. Tangani loading, kosong, kegagalan, coba lagi dan layar kecil. Hapus data dan filter saat akun berakhir.

**Phase 3**

- [ ] Tambahkan pencarian tempat, filter kendaraan termasuk arsip, rentang tanggal, serta urutan waktu atau durasi. Ubah batas hari lokal ke UTC. Awal inklusif, akhir eksklusif.
- [ ] Teruskan `HistoryFilters` yang sama ke statistik. Untuk sesi selesai, hitung jumlah sesi, total dan rata-rata durasi, total estimasi biaya serta tempat terfavorit. Abaikan nama kosong dan tentukan hasil seri secara alfabetis.

**Bukti lulus** — Pada seed awal tanpa filter, ringkasan akun demo berisi satu sesi selesai, 90 menit dan Rp5.000. Akun kosong menghasilkan angka nol dan tempat favorit kosong. Respons akun lama yang terlambat tidak mengisi ulang Home setelah pergantian akun.

## Cara menyambungkan modul

| Titik temu | Kesepakatan |
|---|---|
| Akun dan respons terlambat | Petra memakai `SessionLifecycle`. Setiap pemilik Provider membersihkan data akun saat logout atau 401 yang valid. Bandingkan revisi `snapshot()` sebelum menerapkan hasil async, termasuk respons 200 yang datang setelah ganti akun. |
| Form → kamera → konfirmasi | Meizar memanggil `start()` sekali. Jeremy menerima instance `ParkingDraftProvider` yang sama melalui `uasCapturePhoto` dan `uasConfirmLocation`. Back mempertahankan isian. Batal, sukses atau logout membersihkan draft. Jika hasil simpan tidak diketahui, cek sesi aktif sebelum mencoba lagi. |
| Simpan → pengingat → Home | Jeremy memanggil submit. Meizar mengirim permintaan dan memanggil pengingat Dhaifullah setelah 201. Jeremy kembali ke Home, Ariz memuat ulang data. Penolakan izin tidak memicu submit kedua. |
| Detail → pencarian | `uasParkingDetail` dan `findVehicle` menerima ID sesi. `vehicleForm` menerima ID hanya saat edit. `statistics` menerima filter riwayat. Jeremy mengoordinasikan perpindahan alur UTS ke UAS. Jangan mencampur draft UTS dan UAS. |
| Respons API | Filter kepemilikan berdasarkan `req.user.id` sebelum membaca atau mengubah data. Pakai `parkingSessionSelect` dan `toParkingSessionResponse` di `backend/src/common/parking-session-response.ts`. Bungkus respons JSON sukses dalam `data`. Foto dikirim sebagai byte. |

**Urutan merge yang disarankan** — Auth → kendaraan dan katalog → media, tarif dan pengingat → pembuatan sesi → daftar dan detail → penyelesaian, pencarian, berbagi dan statistik. Semua branch mulai bersamaan. Gunakan [fake Flutter](https://github.com/solc1us/spark/blob/main/test/support/fake_dependencies.dart) dan [fixture NestJS](https://github.com/solc1us/spark/blob/main/backend/test/contract-guards.md) sampai layanan terkait siap. Ganti dengan layanan asli saat integrasi, tanpa fallback data contoh ketika API gagal.

**Batas file bersama** — Koordinasikan perubahan `lib/core/`, entrypoint, route, registrasi global, dependensi, lockfile, Android/Gradle, `backend/src/common/`, modul utama, Prisma, fixture bersama dan kontrak dengan Jeremy. Ariz mengoordinasikan perubahan `ParkingCard` dengan Jeremy. Masing-masing anggota mengubah `providers.dart` milik modulnya. Jeremy menghapus `AppState` lama setelah seluruh pemanggil berpindah.

## Sebelum minta review

- [ ] Ganti tes 501 untuk endpoint yang sudah selesai di suite sendiri. Pertahankan tes lainnya. Uji sukses, input gagal dan akses akun lain jika relevan. Gunakan `buildTestApp({ userId: 'u1' })` dan `u2` untuk identitas uji. Tanpa override, guard asli harus menolak akses privat yang tidak sah.
- [ ] Tambahkan tes Flutter di `test/features/<modul>/`. Pertahankan regresi `test/legacy/`. Pastikan mock hanya dipakai di pengujian.
- [ ] Jalankan pemeriksaan sesuai perubahan. Jalankan tes database pada PostgreSQL lokal khusus uji yang sudah dimigrasi dan di-seed. Tes Dio memerlukan API aktif di terminal lain.

```bash
# Dari root repo
flutter analyze
flutter test
flutter test tool/health_test.dart

# Backend
cd backend
npm run build
npm run lint
npm test
npm run test:db
cd ..
git diff --check
git status --short
```

- [ ] Tulis progres di `docs/progress/<modul>.md` dengan tanggal, hasil, kendala, solusi, bukti dan tautan PR. Buat commit bertahap atas nama masing-masing. Jangan sertakan `.env`, token, foto pribadi, folder upload atau hasil build.
- [ ] Sinkronkan dengan `main` sebelum review. Kirim PR kecil ke `main` berisi FR terkait, perubahan, cara uji, hasil aktual, bukti dan bagian yang masih memakai fake. Jeremy meninjau PR tim. Satu anggota lain meninjau PR Jeremy.

## Phase 4 dan 5 · Integrasi dan demo

**Jeremy memimpin integrasi.** Uji koneksi HP Android ke API lokal sedini mungkin. Build APK sudah dilaporkan berhasil, tetapi uji perangkat masih tertunda saat fondasi digabung. Jalankan aplikasi utama dengan backend nyata. Uji dua akun, dua kendaraan, GPS ditolak, foto setelah restart, pengingat, berbagi ke HP lain, penyelesaian dan perubahan statistik. Pemilik modul memperbaiki temuan dan menguji ulang.

**Semua anggota menyiapkan demo.** Siapkan satu alur sukses, satu kegagalan dan penjelasan kode sendiri. Jeremy memeriksa README, progres PRD, akses dosen, tautan LMS, APK dan video. Ikuti [roadmap bagian 7](https://github.com/solc1us/spark/blob/main/docs/ROADMAP-UAS.md) untuk rubrik, pembagian demo 10 menit, wawancara 5 menit dan batas commit H−1.
