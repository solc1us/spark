# SPARK — Technical Specification

**Project:** Spark – Spot My Park

**Platform:** Android (Flutter + Dart)

**Data:** PostgreSQL lokal milik tim melalui REST API NestJS dengan TypeScript dan Prisma. Provider mengelola state Flutter.

**Status:** Phase 0 UAS · Rancangan teknis per 24 Desember 2026. Implementasi UTS menjadi titik awal.

**Reference:** [PRD.md](PRD.md)

## 1. Purpose & Scope

Dokumen ini mendefinisikan rancangan teknis Spark – Spot My Park berdasarkan PRD. Versi UTS menggunakan Flutter dengan data contoh. UAS menambahkan backend, penyimpanan persisten dan integrasi perangkat tanpa BaaS.

Implementasi difokuskan pada fitur Must Have:

- Registrasi, login, pemulihan akun dan logout melalui layanan autentikasi tim.
- Pencatatan lokasi parkir terstruktur dan bebas.
- Pemilihan kendaraan, kota dan mall dari API.
- Pengambilan foto dan GPS.
- Penyesuaian pin Maps.
- Penyimpanan sesi parkir dan referensi foto melalui REST API.
- Pengelolaan kendaraan dan beberapa sesi aktif untuk kendaraan berbeda.
- Detail dan riwayat parkir.
- Informasi lantai, area, dan catatan.
- Pengingat durasi parkir.
- Penyelesaian sesi parkir.

Prioritas mengikuti PRD. Setelah alur utama tersedia, tim melengkapi pencarian kendaraan, bantuan indoor, estimasi biaya, pengubahan pengingat, berbagi titik dan statistik.

Kamera, GPS, peta dan notifikasi menggunakan perangkat Android. Foto lokal dipakai untuk pratinjau. Setelah penyimpanan berhasil, aplikasi dapat mengambil foto melalui API.

Untuk demo, komputer tim menjalankan NestJS dengan TypeScript dan PostgreSQL secara lokal. Ponsel hanya perlu menjangkau API. Akses internet diperlukan untuk tile peta dan petunjuk arah eksternal.

## 2. System Architecture

Spark menggunakan Flutter di root repository dan backend Node.js di `backend/`. PostgreSQL menyimpan data utama. Foto tersimpan pada direktori server milik tim.

- **Presentation:** Halaman, reusable widgets, Provider dan navigation/routing.
- **Shared Models:** User, Vehicle, City, Mall, ParkingSession, ParkingDraft, Tariff, ParkingPhoto dan ParkingSummary.
- **Initial Data:** Migrasi dan seed PostgreSQL menyediakan katalog dan data uji yang sama untuk seluruh anggota.
- **AppState:** Kontrak state UTS menjadi acuan pemisahan Provider per fitur. Bagian 6 merinci perubahan metode.
- **Device Integration:** Kamera, GPS, Maps, file foto lokal, serta penjadwalan/pembatalan notifikasi lokal.

Alur data:

1. Saat aplikasi dibuka, AuthProvider memeriksa token dan meminta profil melalui `GET /api/auth/me` bila ada token.
2. Halaman menggunakan Provider modul untuk membaca data yang dimuat repository melalui API.
3. Input pencatatan dikumpulkan dalam satu ParkingDraft lintas halaman.
4. Setelah pin dikonfirmasi, aplikasi mengirim data dan foto. Server memvalidasi akun, kendaraan serta lokasi, lalu menyimpan sesi.
5. Provider memperbarui state berdasarkan respons server dan memanggil `notifyListeners()`.
6. Jika ada pengingat, aplikasi menjadwalkannya setelah menerima ID sesi dan waktu target dari server.

`mock_data.dart` pada versi UTS hanya menjadi acuan data contoh. Pengujian dapat memakai [contoh JSON](contracts/examples.json). Pada versi demo, kegagalan server harus terlihat dan dapat dicoba ulang.

## 3. Technology Stack

| Layer | Technology |
|---|---|
| Mobile UI | Flutter / Dart untuk Android |
| State Management | Provider / ChangeNotifier |
| Initial Data | Migrasi dan seed PostgreSQL dari `backend/prisma/` |
| Runtime Data | PostgreSQL lokal melalui Prisma, REST API NestJS dengan TypeScript dan Dio di Flutter |
| Login / Register | JWT dari backend dan Flutter Secure Storage untuk token |
| Maps | `flutter_map` dengan tile OpenStreetMap |
| Coordinates | `latlong2` |
| Draggable Pin | `flutter_map_dragmarker`, kompatibel dengan versi `flutter_map` yang digunakan |
| Location | `geolocator` untuk lokasi perangkat dan jarak garis lurus |
| Camera | `image_picker` dengan sumber kamera |
| Photo Storage | `path_provider` untuk berkas aplikasi, Multer untuk menerima multipart, direktori server untuk foto tersimpan |
| Notifications | `flutter_local_notifications`, `flutter_timezone` dan `timezone` |
| Share & Navigation | `share_plus`, `url_launcher` dan Google Maps URLs |
| Version Control | Git / GitHub |

Daftar ini merupakan target UAS. Periksa kompatibilitas dependensi baru pada Phase 1. OpenStreetMap memerlukan koneksi internet untuk memuat tile peta. Baseline peta yang kompatibel: `flutter_map 8.3.2`, `flutter_map_dragmarker 8.0.3`, dan `latlong2 0.9.1`.

## 4. Application Architecture

### 4.1. Flutter

Pemisahan tanggung jawab dilakukan secara sederhana mengikuti struktur dan konvensi project:

- **Pages / Widgets:** UI, navigasi, input, serta loading/empty/error state.
- **Shared Models:** Kontrak data bersama untuk semua halaman.
- **AppState:** Provider fitur mengelola state akun, kendaraan, draft, sesi dan riwayat.
- **Data:** Repository memanggil API melalui Dio dan memetakan respons ke model Flutter.
- **Device Integration:** Camera, GPS, Maps, foto lokal, dan notifications.

Gunakan `lib/features/<modul>/` dengan `presentation/`, `domain/` dan `data/` sesuai tanggung jawab. Letakkan aturan tarif di domain agar dapat diuji tanpa widget. Tema, client HTTP, routing dan komponen bersama berada di `lib/core/`. Pertahankan bahasa Indonesia, warna oranye Spark, label ikon dan umpan balik yang konsisten pada layar kecil.

### 4.2. Main Application Screens

| Screen | Responsibility |
|---|---|
| Login | Autentikasi melalui API, pemulihan akun dan navigasi ke Register |
| Register | Pendaftaran akun melalui API |
| Home | Menampilkan `activeSessions` dan akses tambah/detail/riwayat |
| Add Parking | Memilih kendaraan, kota, tempat, lingkungan, tarif, catatan dan pengingat |
| Capture Photo | Mengambil foto perangkat dan mengisi path foto pada draft |
| Confirm Location | Mengambil GPS, menyesuaikan pin Maps, dan mengonfirmasi penyimpanan draft |
| Parking Detail | Menampilkan sesi berdasarkan ID dan opsi selesai untuk sesi aktif |
| Parking History | Menampilkan `parkingHistory` dan akses detail sesi selesai |
| Vehicles | Melihat, memilih dan mengarsipkan kendaraan |
| Vehicle Form | Menambah atau mengubah kendaraan dan menentukan kendaraan utama |
| Find Vehicle | Melihat posisi, jarak dan petunjuk indoor serta membuka navigasi eksternal |
| Statistics | Menampilkan ringkasan sesuai filter riwayat |

### 4.3. Navigation & Routing

- Login ↔ Register; setelah login/register berhasil, buka Home.
- Home → Add Parking → Capture Photo → Confirm Location → Home setelah penyimpanan.
- Home → Parking Detail; Home → Parking History → Parking Detail.
- Detail menerima ID sesi. Provider memuat sesi lewat `getSession(id)` dan menampilkan hasil terbaru.
- Home → Vehicles → Vehicle Form. Parking Detail → Find Vehicle. Parking History → Statistics dengan filter yang sama.
- Kembali antarhalaman pencatatan mempertahankan draft; batal atau selesai menyimpan membersihkan draft.
- Logout mengosongkan pengguna aktif dan draft, membatalkan pengingat akun tersebut, lalu kembali ke Login serta menghapus akses kembali ke halaman akun melalui tombol Back.

Routing tetap menggunakan Navigator dan named routes. Notifikasi membawa ID sesi ke detail setelah validasi akun.

**Backend dan database lokal**

NestJS dengan TypeScript memisahkan controller, service, dan operasi fitur di `backend/src/modules/<modul>/`. Server memeriksa JWT, memvalidasi input dan mengakses database lewat Prisma. [Kontrak API](contracts/API.md) menetapkan 17 endpoint. Diagram berikut menunjukkan keterkaitan enam tabel. Relasi tempat bersifat opsional untuk input manual.

```mermaid
erDiagram
    USERS ||--o{ VEHICLES : memiliki
    USERS ||--o{ PARKING_SESSIONS : membuat
    VEHICLES ||--o{ PARKING_SESSIONS : digunakan
    CITIES ||--o{ PARKING_PLACES : memuat
    CITIES ||--o{ PARKING_SESSIONS : lokasi
    PARKING_PLACES o|--o{ PARKING_SESSIONS : referensi
    PARKING_SESSIONS ||--|{ PARKING_PHOTOS : menyimpan
```

Gunakan ID string unik sebagai primary key. Semua waktu memakai timestamptz, nominal rupiah integer nonnegatif, koordinat double precision, dan kolom opsional boleh null. Gunakan snake_case di PostgreSQL dan camelCase di JSON.

| Tabel | Kolom selain id | Kendala dan indeks |
|---|---|---|
| users | name, email, password_hash, created_at | Email dinormalisasi dan unik. Jangan kembalikan password_hash. |
| vehicles | user_id, name, type, plate, color, is_primary, archived_at | FK pengguna, unik pelat ternormalisasi per pemilik. Maksimal satu kendaraan utama yang belum diarsip per pengguna. |
| cities | name, latitude, longitude | Titik tengah untuk memulai pilihan manual. |
| parking_places | city_id, name, category, latitude, longitude | FK kota. Nama unik per kota dan kategori. Validasi kota dan mall bersama. |
| parking_sessions | user_id, vehicle_id, city_id, place_id, mode, category, place_name, environment, floor, zone, pillar, notes, latitude, longitude, location_source, tariff_type, flat_fee, first_hour, next_hour, max_per_session, reminder_at, status, started_at, completed_at, final_estimated_cost | FK pengguna, kendaraan, kota, lokasi opsional. Verifikasi pemilik kendaraan. Indeks (user_id, status, completed_at). Sesi aktif belum memiliki waktu atau estimasi akhir. |
| parking_photos | session_id, kind, storage_key, mime_type | FK sesi dan unik (session_id, kind). Jenis vehicle wajib dan landmark opsional. |

**Integritas.** Kunci baris kendaraan dalam transaksi saat menyimpan sesi atau mengarsipkan kendaraan. Tambahkan indeks unik parsial PostgreSQL pada vehicle_id untuk baris berstatus active dan pada user_id kendaraan utama yang belum diarsipkan. Uji dua permintaan pembuatan sesi yang masuk bersamaan. Batasi nilai lat pada −90 sampai 90 dan lon pada −180 sampai 180. Cegah perubahan status selain active ke completed. Penyelesaian kedua mengembalikan hasil sebelumnya.

## 5. Shared Model Contracts

Kontrak berikut menjadi acuan pengembangan paralel. ID bertipe `String`. Waktu bertipe `DateTime` dalam UTC dan ditampilkan sesuai zona perangkat. Bagian 4 menjelaskan pemetaan tabel. Nama field HTTP mengacu pada [contoh respons](contracts/examples.json).

### 5.1. User

| Field | Type | Keterangan |
|---|---|---|
| id | String | Identitas pengguna dari server |
| name | String | Nama pengguna |
| email | String | Email login yang unik tanpa membedakan huruf besar dan kecil |

Kata sandi hanya dikirim pada login atau registrasi. Respons berisi `user` dan `token`. Model akun tidak menyimpan kata sandi.

### 5.2. City

| Field | Type | Keterangan |
|---|---|---|
| id | String | Identitas kota |
| name | String | Nama kota |
| latitude, longitude | double | Titik awal untuk pemilihan lokasi secara manual |

### 5.3. Mall

| Field | Type | Keterangan |
|---|---|---|
| id | String | Identitas mall |
| cityId | String | Referensi City |
| name | String | Nama mall |
| latitude, longitude | double | Titik awal untuk pemilihan lokasi secara manual |
| category | String | `mall` untuk katalog mall |

Kota dan mall diambil dari `GET /cities` dan `GET /places?cityId=...` dengan awalan `/api`. Mall merupakan data tempat berkategori mall. Tidak ada halaman admin.

### 5.4. ParkingSession

| Field | Type | Keterangan |
|---|---|---|
| id | String | ID sesi unik dari server |
| vehicleId, vehicle | String, Vehicle | Kendaraan milik pengguna yang sedang masuk |
| cityName | String | Nama kota pada respons |
| cityId | String | Kota wajib |
| mode | String | `structured` / `free` |
| category | String? | `mall` / `event` / `other`; hanya untuk structured |
| placeId | String? | Wajib untuk kategori mall, sesuai cityId |
| placeName | String? | Wajib untuk event/other; opsional untuk free; nama mall dari referensi Mall |
| environment | String | `indoor` atau `outdoor` |
| floor, zone, pillar | String? | Lantai, zona dan pilar opsional |
| notes | String? | Catatan tambahan |
| latitude | double | Latitude pin terakhir yang dikonfirmasi |
| longitude | double | Longitude pin terakhir yang dikonfirmasi |
| locationSource | String | `gps` atau `manual` sesuai posisi akhir |
| photos | `List<ParkingPhoto>` | ID dan jenis foto dari server |
| reminderAt | DateTime? | Waktu target pengingat atau null |
| tariff | Tariff | Jenis dan tarif saat sesi dibuat |
| finalEstimatedCost | int? | Estimasi akhir dalam rupiah, null saat aktif |
| status | String | `active` / `completed` |
| startedAt | DateTime | Waktu mulai menurut server |
| completedAt | DateTime? | Terisi saat completed |

Setiap sesi memiliki satu foto kendaraan, maksimal satu foto patokan dan satu pin yang dikonfirmasi. Server menetapkan pemilik berdasarkan token. Jika foto tidak dapat dibaca, tampilkan placeholder tanpa menutup detail.

### 5.5. ParkingDraft

ParkingDraft menampung `vehicleId`, `cityId`, `mode`, `category`, `placeId`, `placeName`, `environment`, `floor`, `zone`, `pillar`, `notes`, `latitude`, `longitude`, `locationSource`, `tariff`, `reminderMinutes`, `vehiclePhotoPath` dan `landmarkPhotoPath`. Field boleh kosong selama pengisian. Saat submit, baca isi berkas dari path tersebut dan unggah byte foto pada field multipart `vehiclePhoto` dan `landmarkPhoto`. Field lain dikirim sebagai teks JSON pada `payload`.

Draft tidak mempunyai ID sesi, userId, status atau timestamp. Draft dibagikan sepanjang Add Parking → Capture Photo → Confirm Location dan baru menjadi sesi aktif setelah server mengonfirmasi penyimpanan.

**Pemetaan dari model UTS dan kontrak tambahan**

| Model | Kontrak UAS |
|---|---|
| ParkingSession | `mallId` menjadi `placeId`, `createdAt` menjadi `startedAt`. Kode area lama dapat diisi sebagai `floor` atau `zone` sesuai keterangan pengguna. Path foto hanya ada di draft. |
| Vehicle | `id`, `name`, `type`, `plate`, `color`, `isPrimary` dan `archivedAt`. Tipe kendaraan `car` atau `motorcycle`. |
| Tariff | `type` berisi `free`, `flat` atau `hourly`. Gunakan `flatFee` untuk tarif tetap atau `firstHour`, `nextHour`, dan `maxPerSession` opsional untuk tarif per jam. |
| ParkingPhoto | `id` dan `kind` dengan nilai `vehicle` atau `landmark`. |
| HistoryFilters | `q`, `vehicleId`, `from`, `to`, `sort`, `order`. Rentang tanggal memakai batas awal inklusif dan akhir eksklusif. |
| ParkingSummary | `count`, `totalDurationSeconds`, `averageDurationSeconds`, `totalEstimatedCost`, `favoritePlace`. |

## 6. AppState Contract

Pada UAS, tanggung jawab AppState dipisahkan per fitur dengan Provider dan ChangeNotifier. Halaman membaca getter dan tidak mengubah koleksi langsung.

### 6.1. State & Queries

| Member | Contract |
|---|---|
| currentUser | `User?`; null saat belum login |
| cities | `List<City>` read-only dari API |
| getMallsByCity(String cityId) | `List<Mall>` read-only, difilter berdasarkan cityId; kosong jika tidak ada |
| activeSessions | `List<ParkingSession>` read-only milik currentUser dengan status active |
| parkingHistory | `List<ParkingSession>` read-only milik currentUser dengan status completed |
| getParkingById(String id) | `ParkingSession?` dari state yang sudah dimuat melalui getSession(id). Null bila sesi tidak tersedia |
| parkingDraft | `ParkingDraft?` yang dibagikan selama alur pencatatan |

Tanpa currentUser, kosongkan data akun sebelumnya. Server wajib memeriksa pemilik data pada setiap operasi privat termasuk pembacaan foto.

### 6.2. User Simulation

Pada UTS bagian ini menjelaskan simulasi pengguna. Untuk UAS, AuthProvider menggantikan operasi simulasi dengan pemanggilan asinkron berikut.

| Method | Contract |
|---|---|
| login(String email, String password) → `Future<void>` | Panggil API, simpan token dan tetapkan currentUser jika berhasil |
| register(String name, String email, String password) → `Future<void>` | Gunakan akun dan token pada respons 201 tanpa login kedua |
| logout() → `Future<void>` | Hapus token, bersihkan data akun dan batalkan pengingat pengguna |

Saat `restore()`, ambil profil dengan token tersimpan. Jika token ditolak, bersihkan sesi login dan arahkan pengguna ke Login. Jika server tidak terjangkau, tawarkan coba lagi.

### 6.3. Parking Mutations

| Method | Contract |
|---|---|
| createSession(ParkingDraft draft) → `Future<ParkingSession>` | Kirim multipart, perbarui sesi setelah respons 201 dan tampilkan status jadwal lokal secara terpisah |
| completeSession(String id) → `Future<ParkingSession>` | Selesaikan sesi lewat API, lalu perbarui riwayat dan batalkan pengingat sesi tersebut |

Jika validasi gagal, pertahankan draft dan tampilkan pesan. Jika hasil permintaan tidak diketahui karena koneksi putus, muat ulang sesi sebelum mengirim ulang. Penyelesaian berulang mengembalikan sesi selesai tanpa mengubah waktu dan biaya pertama.

ParkingDraftProvider mengelola pembuatan, pembaruan dan pembersihan draft. Perubahan state memicu `notifyListeners()`. Kontrak antarmodul yang diperlukan saat pengembangan paralel dirangkum berikut ini.

| Pemilik | Kontrak yang digunakan tim |
|---|---|
| Petra | AuthProvider.restore(), login(), register(), logout(). VehicleProvider.loadVehicles(), saveVehicle(), archiveVehicle(). Middleware memasok req.user.id. |
| Meizar | ParkingDraftProvider menyimpan pilihan form, dua path lokal dan titik. createSession(draft) mengembalikan ParkingSession dan memperbarui status jadwal lokal secara terpisah. calculateCost(tariff, elapsed) mengembalikan integer rupiah. |
| Jeremy | ParkingMap untuk mode pilih, tampil dan cari. capturePhoto(kind), pilih titik dan serahkan draft ke createSession. Helper media backend menangani penerimaan, penyimpanan dan pembersihan file gagal. |
| Dhaifullah | getSession(id), completeSession(id), scheduleReminder(session), cancelReminder(id), cancelForLogout(). Penyelesaian yang sama dipanggil halaman detail dan pencarian. |
| Ariz | refreshActive(), loadHistory(filters), loadStatistics(filters). Muat ulang setelah pembuatan, penyelesaian serta pergantian akun. |

## 7. Core Business Rules

### 7.1. Location Selection

- Kota wajib dipilih pada semua metode pencatatan.
- Structured + Mall: pilih mall dari daftar sesuai kota.
- Structured + Event/Other: isi nama tempat manual.
- Free: nama tempat opsional.
- Area parkir opsional pada semua metode.
- Dropdown area menyediakan B1, B2, R1, R2, dan Lainnya.
- Ketika Lainnya dipilih, pengguna dapat memasukkan kode manual.
- Simpan nilai akhir pilihan sebagai floor atau zone. Jangan kirim label "Lainnya" sebagai kode.
- Jika kota berubah, pilihan mall sebelumnya harus direset.
- Perbedaan koordinat GPS dan kota yang dipilih tidak membutuhkan validasi geografis otomatis pada versi awal.

### 7.2. GPS & Maps

- GPS diambil ketika membuat sesi parkir.
- Aplikasi menampilkan koordinat GPS awal pada Maps menggunakan `flutter_map` dengan OpenStreetMap dan `latlong2`.
- `flutter_map_dragmarker` digunakan untuk penyesuaian pin sesuai baseline dependency yang kompatibel.
- Pengguna dapat memindahkan pin sebelum menyimpan.
- Koordinat yang disimpan melalui API merupakan posisi pin terakhir yang dikonfirmasi.
- Jika GPS tidak tersedia atau izin ditolak, tampilkan opsi mencoba kembali atau menentukan pin secara manual. Pusat kota atau mall hanya titik awal dan harus dikonfirmasi.
- Informasi lantai/zona berasal dari input pengguna, bukan hasil estimasi GPS.
- Tidak diperlukan reverse geocoding maupun navigasi indoor otomatis.
- Temukan Kendaraan memperbarui posisi pengguna saat halaman aktif. Tampilkan jarak garis lurus dan hentikan pembaruan saat keluar.
- Gunakan pin akhir untuk tautan Google Maps. Pengguna dapat meninjau rincian tambahan sebelum membagikannya.

### 7.3. Parking Session Lifecycle

Status sesi:

`active → completed`

Aturan:

- Sesi baru selalu berstatus active.
- Beberapa sesi active dapat dimiliki satu akun untuk kendaraan berbeda. Kendaraan dengan sesi aktif tidak dapat diarsipkan.
- Penyelesaian dilakukan melalui konfirmasi pengguna.
- Sesi completed tersimpan di PostgreSQL dan tetap dapat diakses meskipun kendaraan diarsipkan.
- Sesi completed tidak dapat diaktifkan kembali.
- Tidak diperlukan fitur penghapusan sesi pada versi awal.
- Tarif gratis menghasilkan nol, tarif tetap memakai flatFee. Tarif per jam mengenakan firstHour sejak mulai, lalu nextHour per jam tambahan yang sudah dimulai. Terapkan batas per sesi bila diisi. Server menghitung nilai akhir. Contoh uji tersedia dalam [roadmap](ROADMAP-UAS.md).
- Riwayat dan statistik memakai filter yang sama berdasarkan completedAt. Sesi aktif dikecualikan dari statistik.

### 7.4. Photo Storage

- Satu sesi parkir memiliki satu foto kendaraan dan satu foto patokan opsional.
- Foto diambil dari kamera perangkat.
- Salin foto dari cache ke direktori aplikasi untuk pratinjau dan baca file sebelum mengunggah.
- Simpan berkas pada direktori server dan referensi pada parking_photos. Baca melalui `GET /api/photos/:id` dengan pemeriksaan kepemilikan.
- Jika transaksi gagal, bersihkan file server yang baru ditulis dan pertahankan draft perangkat.
- File yang direferensikan sesi atau draft tidak dibersihkan selama masih diperlukan.
- Jika file hilang/tidak terbaca, tampilkan placeholder dan pesan yang sesuai.
- Bersihkan foto draft yang dibatalkan atau sudah berhasil diunggah bila tidak lagi dipakai.

## 8. Notification Mechanism

Pengingat menggunakan local notification pada perangkat Android.

**Alur:**

1. Pengguna memilih durasi pengingat atau tanpa pengingat.
2. Server menetapkan startedAt dan menghitung reminderAt dari reminderMinutes bila diisi.
3. Flutter membaca reminderAt dari respons server dan mengubahnya ke zona waktu perangkat.
4. Aplikasi menjadwalkan notifikasi dengan identitas unik yang terhubung ke ID sesi.
5. Setelah completeSession() berhasil, aplikasi membatalkan notifikasi terkait yang belum muncul.

Aturan:

- Tanpa pengingat berarti tidak ada notifikasi terjadwal.
- Penjadwalan dilakukan setelah server mengonfirmasi sesi baru.
- Waktu pengingat mengikuti waktu pencatatan, bukan waktu membuka detail.
- Sesi tetap tersedia jika izin notifikasi ditolak atau penjadwalan gagal; tampilkan informasi bahwa pengingat tidak aktif.
- Logout membatalkan notifikasi milik akun yang keluar. Login kembali memulihkan jadwal mendatang untuk sesi aktifnya.
- Cocokkan jadwal dengan data server saat akun dipulihkan. Gunakan ID stabil per sesi agar pembaruan menggantikan jadwal lama.
- Untuk ubah, perpanjang atau nonaktifkan pengingat, kirim reminderAt melalui PATCH. Tawarkan pengingat sebelum kenaikan berikutnya hanya jika biaya masih dapat naik. Ketuk notifikasi untuk membuka sesi terkait setelah verifikasi akun.
- Kegagalan pembatalan notifikasi diberi pesan dan opsi mencoba kembali; sesi yang sudah selesai tetap berstatus completed.
- Pengingat tidak menggunakan server push notification.

Aplikasi meminta izin notifikasi sesuai ketentuan Android. Ketepatan waktu tampilnya notifikasi mengikuti kemampuan dan kebijakan sistem operasi.

Tidak diperlukan layanan background tracking atau exact alarm khusus selama pengingat tidak menuntut ketepatan waktu hingga detik tertentu.

## 9. State Management

Gunakan Provider per fitur untuk mengelola state utama sesuai kontrak bagian 6.

| State | Responsibility |
|---|---|
| Authentication | Token, profil pengguna dan status pemulihan akun |
| Vehicles | Kendaraan utama dan daftar kendaraan pengguna |
| Parking Sessions | Data API terkait sesi aktif, detail, riwayat, filter dan statistik |
| Parking Draft | Kota, metode, tempat, area, catatan, foto, koordinat, dan durasi pengingat lintas halaman |

State form disimpan sementara dan baru menjadi ParkingSession setelah konfirmasi. Pembatalan alur membersihkan draft tanpa menambah sesi. Perubahan kota mereset mall; perubahan metode/kategori membersihkan field yang tidak lagi relevan.

Gunakan loading, success, empty, dan error state untuk operasi API dan perangkat asinkron. State UI yang hanya diperlukan satu widget tetap lokal. Jangan membuat koleksi sesi terpisah di Home, Detail, dan History.

## 10. Validation & Error Handling

### Client-side Validation

- Kota wajib dipilih.
- Foto wajib tersedia.
- Koordinat wajib tersedia.
- Kategori wajib dipilih untuk mode structured.
- Mall wajib dipilih untuk kategori mall.
- Nama tempat wajib untuk kategori event dan other.
- Input area manual tidak boleh kosong apabila opsi Lainnya dipilih sebagai nilai area.
- Reminder harus berupa durasi valid jika diaktifkan.
- Periksa kendaraan, tarif, kota, metode, kategori, rentang koordinat dan keterbacaan file foto sebelum mengirim.
- Server mengulangi validasi, memeriksa pemilik kendaraan, relasi kota dan mall, file, status sesi serta konflik kendaraan.

### Failure Scenarios

| Kondisi | Expected Behavior |
|---|---|
| Kamera ditolak | Tampilkan permintaan izin atau petunjuk pengaturan |
| GPS tidak tersedia | Tawarkan penentuan pin manual atau coba lagi |
| Peta gagal dimuat / koneksi peta terputus | Tampilkan pesan dan opsi retry; pertahankan draft |
| Foto lokal tidak dapat dibaca | Minta ambil ulang pada draft; tampilkan placeholder pada detail/riwayat |
| Draft tidak valid | Tampilkan field bermasalah; jangan menambah sesi |
| Kredensial salah / email sudah digunakan | Tampilkan pesan login atau registrasi yang sesuai |
| Sesi tidak ditemukan / bukan milik pengguna | Server mengembalikan 404 tanpa data privat |
| Notifikasi tidak diizinkan / gagal dijadwalkan | Sesi tetap tersimpan di server. Beri informasi bahwa pengingat tidak aktif |
| Sesi sudah completed | Jangan ubah status atau waktu selesai kembali |
| Daftar sesi kosong | Tampilkan empty state yang sesuai |
| API lokal tidak terjangkau | Pertahankan draft dan tawarkan coba lagi |
| Kendaraan sudah memiliki sesi aktif | Tampilkan pesan 409 dan muat ulang daftar |
| Token kedaluwarsa | Tangani 401 dengan pemulihan alur login |

## 11. Security & Configuration

- Backend menyimpan hash kata sandi, menerbitkan JWT dan memeriksa token pada endpoint privat.
- Gunakan data demo, bukan kredensial nyata, dan jangan mencatat password ke log.
- Ambil identitas dari token yang diverifikasi. Abaikan klaim kepemilikan dari form.
- Server memeriksa kepemilikan foto sebelum membaca berkas. Jangan bagikan URL foto privat melalui fitur berbagi.
- File konfigurasi rahasia tidak dimasukkan ke repository.
- Izin kamera, lokasi, dan notifikasi diminta serta ditangani sesuai kebutuhan alur pengguna.

Gunakan ukuran foto yang wajar setelah pengujian pada perangkat target. Simpan `DATABASE_URL`, `JWT_SECRET`, `PORT` dan `UPLOAD_DIR` di sisi backend. Sediakan `.env.example` tanpa nilai rahasia. Flutter hanya menggunakan `API_BASE_URL` untuk alamat server.

**Konfigurasi demo lokal.** Jalankan PostgreSQL pada komputer tim dan hubungkan Prisma melalui koneksi lokal. Pada HP fisik, gunakan alamat jaringan komputer untuk API. Alamat localhost pada HP mengacu ke HP itu sendiri. Periksa `GET /api/health` dari perangkat sebelum demo. PostgreSQL tidak perlu dibuka ke jaringan ponsel.

## 12. Implementation Plan

**Rencana aktif UAS** mengikuti [roadmap UAS](ROADMAP-UAS.md). Fase UAS memiliki penomoran tersendiri. Gunakan tabel ini untuk pembagian pekerjaan sekarang.

| Fase UAS | Kegiatan | Penanggung jawab |
|---|---|---|
| 0 | Revisi dokumen, kebutuhan, ERD, pembagian file dan kontrak API | Jeremy |
| 1 | Fondasi Flutter dan NestJS dengan TypeScript, PostgreSQL lokal, migrasi, seed, konfigurasi dan health check | Jeremy |
| 2 | Implementasi paralel alur utama tiap modul | Lima anggota |
| 3 | Penyelesaian fitur lanjutan dan integrasi API | Lima anggota |
| 4 | Review PR, pengujian lintas modul dan perbaikan pemilik modul | Jeremy dan tim |
| 5 | Finalisasi dokumentasi, pengujian perangkat dan latihan demo | Jeremy dan tim |

<details>
<summary>Arsip rencana UTS · Phase 0–4 sebelum pengembangan backend</summary>

Penomoran dan ketentuan simulasi di bawah ini hanya berlaku untuk tahap UTS.

### Phase 0 — Flutter Foundation

- Flutter foundation dan struktur folder mengikuti konvensi project.
- Navigation/routing serta skeleton untuk delapan halaman pada bagian 4.2.
- Shared models User, City, Mall, ParkingSession, dan ParkingDraft.
- Satu sumber mock data user, kota, mall berdasarkan kota, serta contoh sesi di `lib/data/mock_data.dart`.
- Provider/AppState beserta getter/metode bagian 6 dan lifecycle draft.
- Sepakati kontrak model, state, serta parameter navigasi sebelum pengembangan halaman paralel.

### Phase 1 — Parallel Page Development

- Kembangkan UI Login dan Register menggunakan simulasi akun pada AppState.
- Kembangkan Home, Parking Detail, dan Parking History menggunakan getter sesi bersama.
- Kembangkan Add Parking, Capture Photo, dan Confirm Location menggunakan ParkingDraft yang sama.
- Setiap bagian memakai kontrak Phase 0; jangan membuat dummy data atau state sesi sendiri di halaman.

### Phase 2 — Device Integration dan Interaksi

- Hubungkan kamera nyata dan preview file foto lokal.
- Hubungkan GPS, Maps, draggable pin, serta konfirmasi koordinat.
- Hubungkan form terstruktur/bebas, penyimpanan draft, dan penyelesaian sesi.
- Jadwalkan/batalkan local notifications dan tangani izin serta kegagalan perangkat.

### Phase 3 — Integration & Testing

- Uji seluruh fitur Must Have dan navigasi delapan halaman pada Android.
- Uji simulasi register/login/logout, pemisahan sesi lokal, dan konsistensi Home/Detail/History.
- Uji kedua metode pencatatan, daftar mall per kota, serta field opsional.
- Uji kamera, GPS, peta gagal dimuat, file foto hilang, izin ditolak, dan notifikasi.
- Uji penyelesaian berulang, pembatalan draft, beberapa sesi aktif, serta batas reset data setelah restart.
- Catat batas implementasi UTS untuk database dan integrasi API.

### Phase 4 — Finalization

- Perbaiki bug hasil integrasi dan rapikan UI sesuai desain yang disepakati.
- Finalisasi dokumentasi serta demonstrasi fitur dan keterbatasan simulasi.
- Catat hasil evaluasi UTS sebagai masukan untuk UAS.

Fase dapat dikerjakan secara iteratif. Tidak diperlukan sprint framework khusus apabila pembagian task sederhana sudah mencukupi.

</details>

## 13. Definition of Done

Sebuah fitur dinyatakan selesai apabila:

1. Implementasi sesuai requirement PRD terkait.
2. Alur utama berhasil dijalankan pada Android.
3. Data dan perubahan state sesuai shared models dan kontrak bagian 6. Seluruh halaman menggunakan sumber data yang sama.
4. Error handling relevan tersedia.
5. Tidak menyebabkan regresi pada fitur yang sudah berjalan.
6. Pengujian yang relevan telah dilakukan dan hasilnya dicatat.
7. Perubahan code dan konfigurasi dapat dijelaskan oleh anggota tim.
8. Untuk fitur yang menyimpan data, buktikan hasilnya melalui REST API dan PostgreSQL lokal setelah aplikasi dimulai ulang. Sertakan hasil uji sesuai modul di PR.

## 14. Out of Scope

Implementasi berikut tidak termasuk dalam target UAS.

- Backend as a Service (BaaS) dan database yang dikelola penyedia eksternal.
- Akses langsung dari Flutter ke PostgreSQL.
- Akses sesi parkir secara offline.
- Pelacakan kendaraan real-time.
- Deteksi parkir otomatis.
- Navigasi indoor presisi.
- Sistem reservasi atau ketersediaan slot parkir.
- Dashboard admin pengelolaan mall.
- Integrasi API pengelola parkir komersial.
- Payment gateway.
- Push notification server.
- Offline synchronization.
- Lebih dari dua foto per sesi parkir.

Fitur Should Have dan Could Have tetap mengikuti prioritas PRD.

## 15. Technical Decisions & Change Control

Implementasi mengikuti [PRD.md](PRD.md) sebagai sumber kebutuhan produk. Gunakan [kontrak API](contracts/API.md) dan [contoh JSON](contracts/examples.json) untuk integrasi.

Keputusan baseline:

- Flutter dan Dart untuk Android dengan delapan halaman UTS dan penambahan halaman sesuai bagian 4.2.
- Provider per fitur mengelola tampilan dan draft. Server menjadi sumber data sesi.
- Shared models User, City, Mall, ParkingSession, serta ParkingDraft sebagai kontrak lintas halaman.
- Seed PostgreSQL untuk data awal dan fixture terpisah untuk pengujian.
- REST API NestJS dengan TypeScript, Prisma, JWT dan PostgreSQL lokal yang dikelola sendiri.
- Foto lokal serta integrasi nyata kamera, GPS, Maps, dan local notifications.
- Seluruh Must Have, dua metode pencatatan, ID FR, serta prioritas MoSCoW tetap mengacu pada PRD.
- Akses riwayat memerlukan server. Foto tersimpan pada direktori server tim.
- Setiap anggota bekerja di branch sendiri setelah fondasi siap. Usulkan perubahan kontrak ke grup sebelum mengubah file lintas modul.

Jeremy mengelola konfigurasi bersama, skema, migrasi dan kontrak. Pemilik modul menyertakan cara uji dalam PR. Perubahan ruang lingkup dibahas bersama sebelum implementasi.

**Implementation Principle:** Build only what is required. Follow existing conventions, keep changes focused, and avoid unnecessary complexity.
