# SPARK - PRD Mobile App

**Nama Project: Spark – Spot My Park**

**Deskripsi aplikasi:** Aplikasi mobile untuk membantu pengguna menyimpan dan menemukan kembali lokasi parkir kendaraan melalui foto, koordinat GPS, dan Maps. Pengguna dapat menyimpan beberapa lokasi parkir aktif, melihat riwayat parkir, serta menerima pengingat berdasarkan durasi yang ditentukan.

# 1. Informasi Project

| Komponen | Keterangan |
| --- | --- |
| Nama aplikasi | Spark – Spot My Park |
| Judul project | Pengembangan Aplikasi Mobile Spark – Spot My Park untuk Pencatatan, Penelusuran, dan Pengingat Lokasi Parkir Kendaraan |
| Mata kuliah | Pemrograman Perangkat Bergerak |
| Platform | Android |
| Framework yang direncanakan | Flutter untuk Android dan NestJS dengan TypeScript untuk REST API |
| Bahasa pemrograman aplikasi | Dart |
| Data dan state | PostgreSQL lokal yang dikelola tim melalui Prisma dan NestJS dengan TypeScript. Flutter menggunakan Provider dan ChangeNotifier. |
| Anggota kelompok | 103022400025 - Jeremy Marcelino<br>103022400035 - Petra Panondang Simangunsong<br>103022400043 - Ariz Taufani Aqilah<br>103022400068 - Muhammad Dhaifullah Safarullah<br>103022400070 - Muhammad Meizar Salman |
| Kelas | SE 48 03 |
| Status project | Implementasi UTS tersedia. Phase 0 UAS mencakup revisi kebutuhan dan kontrak teknis per 24 Desember 2026. |
| Status persetujuan dosen | Diterima setelah revisi pada tahap UTS. Persetujuan seluruh penambahan UAS belum dicatat. |
| Repository GitHub | [https://github.com/solc1us/spark](https://github.com/solc1us/spark) |
| Desain UI/UX | - |

# 2. Deskripsi Aplikasi

Spark – Spot My Park merupakan aplikasi mobile yang membantu pengguna mengingat dan menemukan kembali lokasi kendaraan yang telah diparkir. Aplikasi ini ditujukan bagi pengguna kendaraan pribadi, khususnya pengendara mobil dan sepeda motor yang mengalami kesulitan mengingat lokasi parkir, terutama pada area yang luas atau memiliki banyak lantai dan zona.

Pengguna dapat mencatat lokasi parkir melalui dua metode, yaitu **pencatatan terstruktur** dan **pencatatan bebas**. Pada kedua metode, pengguna wajib memilih kota tempat kendaraan diparkir.

Pada pencatatan terstruktur, pengguna memilih kategori tempat seperti mall, event, atau tempat lainnya. Untuk kategori mall, aplikasi menyediakan daftar mall berdasarkan kota yang dipilih melalui API katalog. Sementara itu, untuk kategori event dan tempat lainnya, pengguna dapat memasukkan nama tempat secara manual.

Pada pencatatan bebas, pengguna dapat mencatat lokasi parkir tanpa memilih tempat dari daftar yang tersedia, tetapi tetap wajib menentukan kota. Kedua metode menyediakan kolom opsional untuk kode area atau lantai parkir, serta catatan tambahan seperti nomor pilar, pintu masuk, atau patokan lokasi lainnya.

Pengguna kemudian mengambil foto kendaraan atau area parkir menggunakan kamera perangkat. Aplikasi mencoba memperoleh koordinat GPS secara otomatis dan menampilkannya pada Maps agar pengguna dapat memeriksa serta menyesuaikan posisi pin sebelum menyimpan lokasi.

Spark juga mendukung penyimpanan beberapa sesi parkir aktif, pengingat durasi parkir, dan riwayat parkir. Ketika pengguna telah menemukan serta mengambil kendaraannya, sesi dapat ditandai sebagai selesai. Sistem akan menyimpan waktu penyelesaian, membatalkan pengingat yang masih terjadwal, dan memindahkan sesi ke riwayat tanpa menghapus informasi parkir sebelumnya.

Versi UTS menggunakan data contoh dan menyimpan perubahan dalam memori. Pada UAS, pengguna memilih kendaraan sebelum mencatat parkir. Aplikasi menyimpan sesi melalui REST API milik tim agar data dapat diambil kembali setelah aplikasi ditutup. Tim menjalankan PostgreSQL pada komputer lokal yang juga menjalankan backend. Aplikasi Android mengakses API melalui jaringan.

Pengguna dapat memperkirakan biaya berdasarkan tarif yang diisi, mencari kendaraan dengan bantuan peta dan foto patokan, serta membagikan pin melalui tautan Google Maps. Riwayat menyediakan pencarian, filter dan ringkasan per periode.

# 3. Latar Belakang

Kendaraan pribadi merupakan salah satu sarana transportasi yang banyak digunakan masyarakat dalam aktivitas sehari-hari. Dalam penggunaannya, kendaraan sering diparkir di berbagai lokasi seperti pusat perbelanjaan, kawasan perkantoran, area kampus, tempat wisata, dan fasilitas umum.

Pada area parkir yang luas, memiliki banyak baris kendaraan, atau terbagi menjadi beberapa zona, pengguna berpotensi mengalami kesulitan mengingat lokasi kendaraan yang telah diparkir. Situasi tersebut dapat terjadi ketika pengguna meninggalkan kendaraan dalam waktu cukup lama, mengunjungi tempat yang belum familiar, atau berada di lingkungan parkir dengan tampilan yang relatif serupa.

Untuk mengingat lokasi kendaraan, pengguna dapat mengandalkan ingatan pribadi, mengambil foto area parkir, mencatat nomor zona, atau menyimpan titik lokasi melalui aplikasi peta. Namun, penggunaan cara-cara tersebut secara terpisah dapat membuat pengguna perlu mencari kembali informasi dari beberapa tempat ketika ingin menemukan kendaraan.

Kondisi ini menunjukkan adanya kebutuhan terhadap aplikasi yang dapat menggabungkan informasi visual, koordinat lokasi, dan waktu parkir dalam satu catatan yang mudah diakses.

Spark – Spot My Park dirancang untuk menjawab kebutuhan tersebut melalui pencatatan sesi parkir berbasis kamera dan GPS. Pengguna dapat mengambil foto kendaraan atau lingkungan sekitar, menyimpan koordinat lokasi, serta membuka kembali informasi tersebut saat diperlukan.

Selain membantu menemukan kendaraan, aplikasi menyediakan pengelolaan beberapa sesi parkir aktif, riwayat parkir, dan pengingat berbasis durasi. Fitur-fitur tersebut ditujukan untuk membantu pengguna mengelola informasi parkir secara lebih terstruktur.

# 4. Problem Statement

**Permasalahan**

1. Pengguna berpotensi mengalami kesulitan mengingat lokasi kendaraan setelah meninggalkannya di area parkir yang luas, memiliki banyak zona, atau belum familiar.
2. Informasi lokasi kendaraan yang hanya mengandalkan ingatan atau satu jenis catatan dapat menjadi kurang memadai ketika pengguna ingin menemukan kembali kendaraannya.
3. Foto kendaraan, koordinat lokasi, dan informasi tempat parkir yang disimpan secara terpisah berpotensi menyulitkan pengguna saat mencari kembali informasi tersebut.
4. Lokasi GPS tidak selalu dapat mengidentifikasi lantai, zona, atau area parkir secara presisi, khususnya pada gedung parkir bertingkat.
5. Pengguna memerlukan pencatatan lokasi yang terstruktur berdasarkan kota, tempat, dan area parkir, tetapi tetap membutuhkan metode bebas untuk lokasi yang tidak tersedia dalam daftar.
6. Pengguna yang memiliki beberapa catatan parkir membutuhkan mekanisme untuk mengelola dan menyelesaikan setiap sesi secara terpisah.
7. Pengguna membutuhkan pengingat durasi parkir agar tidak sepenuhnya bergantung pada ingatan untuk memantau waktu kendaraan diparkir.
8. Pengguna sulit membedakan sesi beberapa kendaraan dan memperkirakan pengeluaran ketika tarif parkir bertambah per jam.

**Pihak yang Terdampak**

1. Pengendara mobil yang menggunakan area parkir luas, pusat perbelanjaan, dan gedung parkir.
2. Pengendara sepeda motor yang memarkir kendaraan di area dengan jumlah kendaraan banyak.
3. Pengunjung event, pusat perbelanjaan, tempat wisata, kampus, perkantoran, dan fasilitas umum.
4. Pengguna yang membutuhkan penyimpanan beberapa catatan lokasi parkir dalam satu akun.

**Kondisi atau Proses Saat Ini**

Pengguna umumnya mengandalkan ingatan pribadi, foto, catatan manual, atau aplikasi peta untuk mengingat lokasi kendaraan. Namun, informasi tersebut tidak selalu terorganisasi dalam satu catatan yang memuat kota, tempat, lantai atau area parkir, foto, koordinat, dan waktu parkir.

Kondisi tersebut menjadi dasar kebutuhan awal untuk menyediakan sistem pencatatan parkir yang terintegrasi. Efektivitas solusi perlu dievaluasi melalui pengujian aplikasi.

**Urgensi**

Penyelesaian masalah diperlukan untuk membantu pengguna mengakses kembali lokasi kendaraan melalui informasi yang lebih lengkap dan terstruktur, mengurangi ketergantungan pada ingatan, serta mempermudah pengelolaan sesi parkir aktif dan riwayat parkir.

# 5. Tujuan Pengembangan

1. Mengembangkan aplikasi mobile untuk membantu pengguna mencatat dan menemukan kembali lokasi parkir kendaraan.
2. Menyediakan dua metode pencatatan lokasi parkir, yaitu terstruktur dan bebas, dengan pemilihan kota sebagai informasi wajib.
3. Menyediakan pemilihan kategori tempat dan daftar mall berdasarkan kota untuk mendukung pencatatan lokasi parkir secara terstruktur.
4. Memungkinkan pengguna menyimpan informasi lantai, zona, atau kode area parkir serta catatan tambahan sebagai petunjuk lokasi kendaraan.
5. Memanfaatkan kamera perangkat untuk mengambil foto kendaraan atau lingkungan parkir sebagai referensi visual.
6. Memanfaatkan GPS untuk memperoleh koordinat lokasi parkir secara otomatis.
7. Menampilkan dan memungkinkan penyesuaian titik lokasi melalui Maps sebelum data disimpan.
8. Menyimpan sesi dan referensi foto melalui REST API agar pengguna dapat membukanya kembali setelah aplikasi dimulai ulang.
9. Mendukung penyimpanan dan pengelolaan beberapa sesi parkir aktif dalam satu akun pengguna.
10. Menyediakan detail lokasi dan riwayat parkir yang dapat diakses kembali.
11. Menyediakan pengingat melalui notifikasi berdasarkan durasi yang dipilih pengguna.
12. Mendukung penyelesaian sesi parkir dengan pencatatan waktu selesai dan pembatalan pengingat yang masih terjadwal.
13. Mengintegrasikan aplikasi Android dengan PostgreSQL lokal melalui REST API yang dikembangkan tim sesuai pedoman PPB.
14. Membantu pengguna membedakan kendaraan, memperkirakan biaya dan meninjau riwayat berdasarkan kendaraan serta periode.
15. Membantu pengguna kembali ke titik parkir dan membagikan pin yang sudah dikonfirmasi.

# 6. Target User

| Target pengguna | Kebutuhan utama | Hak akses |
| --- | --- | --- |
| Pengendara mobil | Mengingat lokasi kendaraan di area parkir luas, pusat perbelanjaan, dan gedung parkir | Membuat akun, mencatat lokasi parkir, mengambil foto, menyimpan koordinat, mengelola sesi parkir, dan mengakses riwayat |
| Pengendara sepeda motor | Menyimpan informasi lokasi kendaraan di area parkir yang padat | Mengambil foto, menyimpan lokasi, melihat informasi parkir, mengatur pengingat, dan menyelesaikan sesi |
| Pengguna dengan beberapa lokasi parkir aktif | Mengelola lebih dari satu catatan parkir secara bersamaan | Menambahkan beberapa sesi aktif, memilih detail setiap sesi, serta menyelesaikan sesi secara terpisah |

Seluruh kategori target pengguna memiliki hak akses yang sama sebagai pengguna aplikasi. Server membatasi akses kendaraan, sesi, foto dan statistik berdasarkan akun yang sedang masuk.

# 7. Proposed Solution

Spark – Spot My Park menawarkan sistem pencatatan dan pengelolaan lokasi parkir kendaraan melalui aplikasi Flutter dengan integrasi kamera, GPS, Maps, REST API, dan notifikasi.

Pengguna mendaftar atau masuk ke akun, kemudian memilih kendaraan. Pengguna baru dapat menambahkan kendaraan terlebih dahulu. Beranda menampilkan sesi parkir aktif menurut kendaraan.

Saat membuat catatan, pengguna terlebih dahulu memilih kota, kemudian menentukan salah satu metode pencatatan berikut:

1. **Pencatatan Terstruktur:** Pengguna memilih kategori tempat. Untuk mall, aplikasi menampilkan daftar mall berdasarkan kota yang dipilih. Untuk event dan kategori tempat lainnya, nama tempat dimasukkan secara manual.
2. **Pencatatan Bebas:** Pengguna mencatat lokasi tanpa harus memilih tempat dari daftar, tetapi tetap wajib menentukan kota.

Kedua metode menyediakan pilihan kode lantai atau area parkir seperti B1, B2, R1, dan R2. Pengguna dapat memilih opsi Lainnya untuk menuliskan kode secara manual. Pengisian kode area bersifat opsional. Aplikasi juga menyediakan kolom catatan tambahan.

Setelah mengisi informasi lokasi, pengguna mengambil foto kendaraan atau area parkir. Aplikasi mencoba memperoleh koordinat GPS secara otomatis dan menampilkan posisi tersebut pada Maps. Pengguna dapat menggeser pin untuk menyesuaikan titik lokasi sebelum disimpan. Jika GPS tidak tersedia, pengguna memilih titik secara manual. Di area indoor, pengguna dapat menambahkan foto patokan, misalnya pintu lift terdekat.

Setelah pengguna mengonfirmasi pin, aplikasi mengirimkan informasi sesi dan foto ke server. Satu akun dapat memiliki beberapa sesi aktif untuk kendaraan berbeda. Server menolak sesi aktif kedua untuk kendaraan yang sama.

Ketika ingin menemukan kendaraan, pengguna membuka detail sesi parkir untuk melihat foto, peta, nama tempat, serta informasi lantai atau zona parkir yang telah dicatat. Informasi tersebut digunakan sebagai petunjuk untuk menemukan kendaraan, terutama pada lokasi yang tidak dapat diidentifikasi secara presisi menggunakan GPS. Fitur Temukan Kendaraan menampilkan jarak garis lurus jika posisi pengguna tersedia. Untuk petunjuk jalan kaki, pengguna dapat membuka Google Maps.

Pengguna juga dapat menentukan durasi pengingat parkir. Setelah waktu pengingat tercapai, aplikasi menampilkan notifikasi lokal apabila izin dan pengaturan perangkat mendukung. Pengguna dapat mengubah jadwal atau meminta pengingat sebelum kenaikan tarif berikutnya.

Setelah kendaraan ditemukan dan diambil, pengguna memilih tindakan Selesai Parkir dan memberikan konfirmasi. Sistem memperbarui status sesi, menyimpan waktu selesai, membatalkan pengingat yang masih terjadwal, serta memindahkan sesi ke riwayat parkir.

**Mekanisme utama aplikasi terdiri atas:**

1. **Parking Location Selection:** Pemilihan kota dan metode pencatatan terstruktur atau bebas, dengan daftar mall berdasarkan kota serta pengisian nama tempat secara manual untuk kategori lainnya.
2. **Parking Area Documentation:** Pencatatan informasi lantai atau area parkir melalui dropdown kode area atau input manual, serta catatan tambahan sebagai petunjuk lokasi kendaraan.
3. **Photo & GPS Capture:** Pengambilan foto kendaraan atau area parkir menggunakan kamera dan koordinat lokasi secara otomatis melalui GPS perangkat.
4. **Location Verification:** Pemeriksaan dan penyesuaian titik lokasi parkir melalui Maps sebelum disimpan.
5. **Parking Session Management:** Penyimpanan dan pengelolaan beberapa sesi parkir aktif beserta foto, koordinat, informasi tempat, dan waktu pencatatan.
6. **Parking Location Retrieval:** Penampilan kembali foto, koordinat, informasi tempat, lantai atau area parkir, dan catatan untuk membantu pengguna menemukan kendaraan.
7. **Parking Reminder:** Pengingat parkir melalui notifikasi lokal berdasarkan durasi yang ditentukan pengguna.
8. **Parking Completion & History:** Penyelesaian sesi parkir melalui konfirmasi pengguna, pencatatan waktu selesai, pembatalan pengingat yang masih terjadwal, dan penyimpanan riwayat parkir.
9. **Vehicle Management:** Pengelolaan kendaraan, pilihan kendaraan utama dan pengarsipan.
10. **Parking Cost Estimation:** Estimasi biaya berdasarkan tarif gratis, tetap atau progresif per jam.
11. **Share Parking Location:** Berbagi pin akhir dengan detail area pilihan pengguna.
12. **Parking Statistics:** Ringkasan frekuensi, durasi dan estimasi pengeluaran dari sesi selesai.

# 8. Kebutuhan Fungsional dan Prioritas Fitur

Prioritas menggunakan metode MoSCoW:

1. **Must Have:** Wajib tersedia pada versi project.
2. **Should Have:** Dikerjakan setelah seluruh fitur wajib selesai.
3. **Could Have:** Tambahan jika waktu memungkinkan.
4. **Won't Have:** Di luar cakupan versi ini.

Seluruh fitur Must Have dan Should Have masuk rencana UAS. Urutan ini menunjukkan prioritas pengerjaan tim. FR-015 menjadi prasyarat pencatatan per kendaraan, sedangkan FR-016 dan FR-017 masuk target pengembangan lanjutan.

## 8.1. Must Have

| ID | Fitur | Kebutuhan |
| --- | --- | --- |
| FR-001 | Autentikasi pengguna | Pengguna dapat mendaftar, masuk, memulihkan sesi login yang valid dan keluar. Server memeriksa hak akses data per akun. |
| FR-002 | Pengambilan foto parkir | Pengguna dapat mengambil foto kendaraan atau area parkir menggunakan kamera perangkat. |
| FR-003 | Pengambilan koordinat GPS | Saat pencatatan, aplikasi mencoba mengambil GPS dan menyediakan pilihan manual jika lokasi tidak tersedia. |
| FR-004 | Penyesuaian titik lokasi | Pengguna dapat memilih titik manual bila GPS gagal, lalu menggeser dan mengonfirmasi pin pada peta. |
| FR-005 | Pembuatan sesi parkir | Pengguna dapat menyimpan sesi parkir yang berisi foto, koordinat, informasi tempat, waktu pencatatan, dan status parkir. |
| FR-006 | Penyimpanan foto parkir | Aplikasi menyimpan dan membaca foto lokal untuk pratinjau. Server menerima file dan menghubungkan referensinya dengan sesi agar foto dapat dibuka kembali. |
| FR-007 | Penyimpanan data parkir | Sesi disimpan di PostgreSQL lokal melalui REST API dan tetap tersedia setelah aplikasi dimulai ulang. |
| FR-008 | Manajemen beberapa parkir aktif | Pengguna dapat menyimpan dan mengelola beberapa sesi parkir aktif secara bersamaan. Setiap kendaraan hanya boleh memiliki satu sesi aktif. |
| FR-009 | Detail lokasi parkir | Pengguna dapat melihat foto, kota, tempat, area parkir, catatan, waktu, status, dan koordinat lokasi pada Maps. |
| FR-010 | Penyelesaian sesi parkir | Pengguna dapat mengonfirmasi bahwa kendaraan telah ditemukan dan diambil untuk menyelesaikan sesi parkir, mencatat waktu selesai, dan membatalkan pengingat yang belum muncul. |
| FR-011 | Riwayat parkir | Pengguna dapat melihat kembali daftar dan detail sesi parkir yang telah selesai setelah masuk kembali. |
| FR-012 | Pengingat durasi parkir | Pengguna dapat menentukan durasi pengingat dan menerima notifikasi sesuai waktu yang ditentukan. Penjadwalan dilakukan setelah sesi berhasil disimpan. Jika izin ditolak, sesi tetap tersimpan. |
| FR-013 | Catatan lokasi parkir | Pengguna dapat menambahkan catatan seperti nomor pilar, pintu masuk, patokan lokasi, atau informasi tambahan lainnya. |
| FR-018 | Pemilihan kota | Pengguna harus memilih kota saat membuat sesi parkir, baik melalui metode terstruktur maupun bebas. |
| FR-019 | Metode pencatatan parkir | Pengguna dapat memilih metode pencatatan terstruktur atau bebas saat membuat sesi parkir. |
| FR-020 | Pemilihan kategori tempat | Pengguna dapat memilih kategori Mall, Event, atau Lainnya pada metode pencatatan terstruktur. |
| FR-021 | Daftar mall berdasarkan kota | Aplikasi mengambil daftar mall berdasarkan kota yang dipilih melalui REST API. |
| FR-022 | Pengisian nama tempat manual | Pengguna dapat memasukkan nama tempat secara manual untuk kategori Event, Lainnya, dan metode pencatatan bebas. |
| FR-023 | Informasi lantai dan area parkir | Pengguna dapat menyimpan dan melihat kode lantai atau area parkir melalui dropdown B1, B2, R1, R2, atau opsi Lainnya dengan input manual. Pengisian bersifat opsional pada seluruh kategori dan metode pencatatan. |
| FR-015 | Identitas kendaraan | Pengguna dapat menambah, melihat dan mengubah kendaraan, memilih kendaraan utama serta mengarsipkan kendaraan tanpa sesi aktif. Riwayatnya tetap tersedia. |

## 8.2. Should Have

| ID | Fitur | Kebutuhan |
| --- | --- | --- |
| FR-014 | Navigasi menuju lokasi | Fitur Temukan Kendaraan menampilkan pin parkir, posisi pengguna dan jarak garis lurus saat GPS tersedia. Pengguna dapat membuka petunjuk jalan kaki di Google Maps. |
| FR-016 | Perubahan pengingat | Pengguna dapat mengubah, memperpanjang, menonaktifkan atau memilih pengingat sebelum kenaikan tarif untuk sesi aktif. |
| FR-017 | Berbagi lokasi parkir | Pengguna dapat membagikan tautan Google Maps dari pin terakhir melalui menu berbagi Android. Penerima dapat membuka tautan tanpa akun Spark. |
| FR-024 | Estimasi biaya parkir | Pengguna memilih tarif gratis, tetap atau progresif per jam dengan batas maksimal per sesi opsional. Aplikasi menampilkan estimasi berjalan dan nilai akhir. |
| FR-025 | Bantuan parkir indoor | Pengguna dapat menentukan pin secara manual saat GPS gagal, menambahkan foto patokan dan melihat kembali lantai, zona serta pilar. |
| FR-026 | Pencarian dan statistik riwayat | Pengguna dapat mencari tempat, memfilter kendaraan dan periode, mengurutkan tanggal atau durasi serta melihat frekuensi, total dan rata-rata durasi, total estimasi biaya dan tempat yang paling sering dikunjungi. |

## 8.3. Could Have

| ID | Fitur | Kebutuhan |
| --- | --- | --- |
| — | Belum ada tambahan | FR-016 dan FR-017 yang semula opsional sudah masuk Should Have pada UAS. |

## 8.4. Won't Have

| ID | Fitur | Batasan Cakupan |
| --- | --- | --- |
| OUT-001 | Pelacakan kendaraan real-time | Aplikasi tidak menyediakan pelacakan perpindahan kendaraan secara langsung. |
| OUT-002 | Deteksi parkir otomatis | Aplikasi tidak mendeteksi aktivitas parkir secara otomatis tanpa tindakan pengguna. |
| OUT-003 | Akses parkir offline | Pengambilan sesi memerlukan koneksi ke API. Akses dan sinkronisasi sesi offline tidak dikembangkan. |
| OUT-004 | Pembayaran dan reservasi | Aplikasi menampilkan estimasi biaya tanpa memproses pembayaran atau pemesanan slot. |

# 9. Kesesuaian dengan Persyaratan Teknis PPB

| Persyaratan pedoman | Rencana penerapan |
| --- | --- |
| Navigation dan Routing | Navigasi delapan halaman UTS meliputi Login, Register, Home, Add Parking, Capture Photo, Confirm Location, Parking Detail, dan Parking History. UAS menambah daftar dan form kendaraan, pencarian kendaraan dan statistik. |
| Server-based Database | Tim menjalankan PostgreSQL sendiri di komputer lokal. NestJS dengan TypeScript mengaksesnya melalui Prisma tanpa BaaS. |
| API Integration | Flutter mengakses REST API tim untuk autentikasi, kendaraan, katalog, sesi, foto dan statistik. |
| File Storage | Foto disalin ke direktori aplikasi, dibaca untuk pratinjau dan diunggah saat pengguna menyimpan sesi. |
| Camera | Kamera digunakan untuk mengambil foto kendaraan atau area parkir saat pengguna membuat catatan baru |
| State Management | Provider mengelola akun, kendaraan, draft dan hasil pemuatan data. Logika bisnis dan akses API dipisahkan dari tampilan. |
| Error Handling | Menangani peta gagal dimuat, data kosong, izin perangkat ditolak, lokasi tidak tersedia, input tidak valid, serta file foto lokal tidak dapat dibaca |
| Google Maps | Sesuai arahan kelas, OpenStreetMap menampilkan pin yang dapat digeser dan lokasi yang dimuat kembali dari server. Google Maps URLs digunakan untuk berbagi dan petunjuk jalan kaki. |
| Notification | Menampilkan notifikasi lokal berdasarkan durasi pengingat yang ditentukan pengguna untuk setiap sesi parkir |

Tabel ini memetakan target UAS. Bagian 15 memisahkan pekerjaan yang sudah ada di versi UTS dari integrasi yang masih perlu dibuat dan diuji.

# 10. Kebutuhan Nonfungsional (NFR)

1. **Kemudahan penggunaan:** Tampilan dan navigasi aplikasi dibuat sederhana serta konsisten. Pengguna dapat menyimpan lokasi parkir melalui alur pengambilan foto, konfirmasi titik lokasi, dan penyimpanan tanpa langkah yang tidak diperlukan.
2. **Kontrol akses:** Server memeriksa identitas pengguna dan kepemilikan data pada setiap permintaan privat.
3. **Privasi:** Foto dan koordinat hanya tersedia untuk pemilik melalui API. Pengguna meninjau informasi yang akan disertakan sebelum berbagi pin.
4. **Konsistensi data:** Informasi foto, koordinat, waktu, dan status parkir harus memiliki hubungan yang sesuai dengan sesi yang dibuat. Perubahan status satu sesi tidak boleh memengaruhi sesi parkir lainnya.
5. **Keakuratan informasi lokasi:** Koordinat lokasi diperoleh dari layanan lokasi perangkat. Karena akurasinya dapat dipengaruhi kondisi lingkungan, aplikasi memberikan kesempatan kepada pengguna untuk memeriksa dan menyesuaikan titik lokasi sebelum penyimpanan. Aplikasi tidak menjamin GPS dapat menunjukkan lantai atau slot parkir secara presisi.
6. **Keandalan:** Aplikasi tidak berhenti mendadak ketika GPS, kamera, koneksi internet, atau proses penyimpanan mengalami kegagalan. Aplikasi memberikan informasi yang sesuai dan memungkinkan pengguna mencoba kembali.
7. **Konsistensi notifikasi:** Pengingat dijadwalkan berdasarkan durasi yang dipilih pengguna. Notifikasi terjadwal untuk sesi yang telah diselesaikan harus dibatalkan jika belum ditampilkan, sejauh didukung mekanisme perangkat.
8. **Kemudahan pemeliharaan:** Halaman/widget, shared models, Provider, aturan bisnis, akses API, dan integrasi perangkat dipisahkan sesuai tanggung jawab. Semua halaman menggunakan kontrak data bersama dan komponen UI yang serupa dibuat reusable.
9. **Efisiensi penyimpanan:** Foto dikelola dengan ukuran yang wajar untuk penggunaan aplikasi mobile. Mekanisme penyimpanan menghindari file sementara yang tidak diperlukan tanpa menghilangkan foto yang masih dibutuhkan pengguna.
10. **Ketahanan data:** Setelah aplikasi dimulai ulang, pengguna dapat memuat kembali sesi dan foto yang berhasil disimpan saat server tersedia. Draft yang belum dikirim tidak dijamin pulih.

# 11. Alur Penggunaan

**Alur Menyimpan Lokasi Parkir**

1. Pengguna membuka aplikasi dan masuk atau melanjutkan sesi login yang masih berlaku.
2. Pengguna memilih Tambah Parkir dan kendaraan yang belum memiliki sesi aktif. Jika daftar kosong, pengguna menambahkan kendaraan.
3. Memilih kota tempat kendaraan diparkir.
4. Memilih metode pencatatan terstruktur atau bebas.
5. Jika menggunakan metode terstruktur, pengguna memilih kategori tempat:
    - Mall: memilih mall dari daftar berdasarkan kota.
    - Event: mengisi nama tempat secara manual.
    - Lainnya: mengisi nama tempat secara manual.
6. Jika menggunakan metode bebas, pengguna dapat mengisi nama lokasi secara manual tanpa memilih kategori tempat.
7. Pengguna dapat memilih kode lantai atau area parkir melalui dropdown B1, B2, R1, R2, atau Lainnya.
8. Jika memilih Lainnya, pengguna mengisi kode area secara manual. Pengguna juga dapat melewati pengisian area parkir.
9. Pengguna memilih indoor atau outdoor serta mengisi zona, pilar, catatan dan aturan tarif sesuai kebutuhan.
10. Pengguna mengambil foto kendaraan atau area parkir menggunakan kamera perangkat. Foto kedua untuk patokan bersifat opsional.
11. Aplikasi mencoba mengambil koordinat GPS. Pengguna dapat memilih titik manual bila GPS gagal atau izin ditolak.
12. Pengguna memeriksa titik lokasi pada Maps dan menggeser pin apabila diperlukan.
13. Pengguna dapat menentukan durasi pengingat.
14. Pengguna mengonfirmasi penyimpanan sesi parkir.
15. Server memeriksa kendaraan, informasi lokasi dan foto, lalu menyimpan sesi aktif. Beranda menampilkan sesi yang berhasil disimpan.
16. Aplikasi menjadwalkan notifikasi apabila pengingat diaktifkan. Bila izin ditolak, pengguna menerima informasi bahwa pengingat belum aktif.

**Alur Menemukan Kembali Lokasi Kendaraan**

1. Pengguna membuka daftar sesi parkir aktif.
2. Memilih sesi parkir yang ingin ditemukan.
3. Aplikasi menampilkan foto, kota, nama tempat, waktu, serta catatan lokasi parkir.
4. Jika tersedia, aplikasi menampilkan kode lantai atau area parkir yang sebelumnya disimpan.
5. Pengguna membuka Temukan Kendaraan untuk melihat pin parkir, posisi pengguna dan jarak jika tersedia. Pengguna dapat membuka rute berjalan kaki atau membagikan pin.
6. Pengguna menggunakan informasi foto, koordinat, lantai atau area parkir, dan catatan sebagai petunjuk untuk menemukan kendaraan.
7. Setelah kendaraan ditemukan dan diambil, pengguna memilih tindakan Selesai Parkir.
8. Aplikasi menampilkan dialog konfirmasi penyelesaian sesi.

**Alur Menyelesaikan Parkir**

1. Pengguna membuka detail sesi parkir aktif.
2. Memilih tindakan Selesai Parkir.
3. Aplikasi menampilkan konfirmasi bahwa kendaraan telah ditemukan dan diambil.
4. Setelah pengguna mengonfirmasi, server mengubah status sesi menjadi selesai.
5. Sistem mencatat waktu penyelesaian dan menghitung estimasi biaya akhir berdasarkan aturan tarif yang tersimpan.
6. Aplikasi membatalkan notifikasi pengingat yang belum ditampilkan.
7. Sesi berpindah dari daftar aktif ke riwayat setelah server mengonfirmasi perubahan.
8. Foto, koordinat, informasi tempat, lantai atau area, dan catatan tetap dapat diakses melalui riwayat.
9. Sesi parkir aktif lainnya tidak terpengaruh.

**Alur Meninjau Riwayat dan Statistik**

1. Pengguna membuka riwayat, mencari nama tempat dan memilih kendaraan atau periode.
2. Pengguna mengurutkan daftar berdasarkan tanggal atau durasi.
3. Aplikasi menampilkan ringkasan dari sesi selesai yang memenuhi filter yang sama.

# 12. Rencana Teknologi dan Data

Flutter dan Dart tetap digunakan untuk Android dengan Provider, kamera, GPS, OpenStreetMap dan notifikasi lokal. Backend Node.js menggunakan NestJS dengan TypeScript dan Prisma untuk mengakses PostgreSQL lokal yang dikelola tim.

Data awal kota dan mall disiapkan melalui seed PostgreSQL. Data contoh UTS dapat dipakai untuk pengembangan dan pengujian. Aplikasi demo mengambil data dari server.

**Data utama yang dikelola:**

1. **Pengguna:** Identitas akun, nama dan email. Server menyimpan hash kata sandi.
2. **Kota:** Identitas dan nama kota yang tersedia sebagai pilihan lokasi parkir.
3. **Tempat:** Identitas tempat, nama, kategori, dan kota terkait. Daftar mall dikelompokkan berdasarkan kota.
4. **Sesi Parkir:** Identitas sesi, pemilik akun, metode pencatatan, kota, kategori dan nama tempat jika tersedia, koordinat, waktu pencatatan, status, dan waktu penyelesaian.
5. **Foto Parkir:** Referensi berkas foto kendaraan dan foto patokan opsional pada server.
6. **Detail Area Parkir:** Kode lantai atau area parkir yang dipilih dari dropdown maupun diisi secara manual.
7. **Catatan Parkir:** Informasi tambahan mengenai lokasi kendaraan yang ditulis pengguna.
8. **Pengingat Parkir:** Durasi pengingat dan waktu notifikasi yang terkait dengan sesi parkir.
9. **Kendaraan:** Pemilik, nama, jenis, pelat, warna, pilihan utama dan status arsip.
10. **Tarif:** Jenis tarif, nominal, plafon opsional dan estimasi akhir per sesi.

Model bersama mengikuti [TECH_SPEC.md bagian 5](TECH_SPEC.md#5-shared-model-contracts). Draft menampung input sebelum konfirmasi. Server menetapkan identitas pemilik, waktu mulai dan status.

**Hubungan data utama:**

- Satu pengguna dapat memiliki banyak sesi parkir.
- Satu pengguna dapat memiliki banyak kendaraan. Setiap sesi mengacu pada satu kendaraan milik pengguna tersebut.
- Satu kota dapat memiliki banyak tempat.
- Satu tempat terstruktur dapat digunakan oleh banyak sesi parkir.
- Setiap sesi parkir wajib memiliki satu kota.
- Setiap sesi memiliki satu metode pencatatan, yaitu terstruktur atau bebas.
- Pada kategori Mall, sesi menggunakan referensi mall dari daftar sesuai kota.
- Pada kategori Event dan Lainnya, nama tempat dapat disimpan sebagai teks manual.
- Pada mode bebas, informasi nama tempat bersifat opsional.
- Setiap sesi parkir memiliki satu foto utama, maksimal satu foto patokan dan satu titik koordinat.
- Informasi lantai atau area parkir dan catatan tambahan bersifat opsional.
- Satu pengguna dapat memiliki beberapa sesi parkir aktif secara bersamaan untuk kendaraan berbeda.
- Setiap sesi memiliki status aktif atau selesai.
- Sesi selesai tetap dapat diakses melalui riwayat, termasuk setelah kendaraan diarsipkan.

**Rencana mekanisme penyimpanan data:**

1. Aplikasi mengambil data kendaraan, kota dan mall dari REST API.
2. Pengguna menentukan kendaraan, kota serta metode pencatatan.
3. Sistem menampilkan daftar mall yang sesuai dengan kota apabila kategori Mall dipilih.
4. Pengguna melengkapi informasi tempat, area parkir, dan catatan sesuai kebutuhan.
5. Aplikasi mengambil foto dan koordinat GPS.
6. Pengguna mengonfirmasi atau menyesuaikan titik lokasi pada Maps.
7. Aplikasi mengirimkan data dari `ParkingDraft` beserta file foto melalui `POST /api/sessions`.
8. Server memvalidasi permintaan, menyimpan file di direktori server dan mencatat referensi foto serta sesi dalam transaksi PostgreSQL.
9. Aplikasi memperbarui daftar parkir aktif serta menjadwalkan pengingat jika diaktifkan.
10. Setelah server mengonfirmasi penyelesaian, aplikasi membatalkan pengingat terkait dan memperbarui riwayat.

Sesi aktif dan riwayat menggunakan filter status pada `GET /api/sessions`. Detail memakai ID sesi. Lihat [kontrak API](contracts/API.md) untuk nama field dan respons.

# 13. Batasan Project

1. Spark – Spot My Park dikembangkan sebagai aplikasi mobile dengan target awal perangkat Android.
2. Pencatatan lokasi parkir dilakukan melalui tindakan pengguna dan tidak mendeteksi parkir secara otomatis.
3. Pengguna wajib memilih kota pada setiap sesi parkir, baik dalam metode pencatatan terstruktur maupun bebas.
4. Daftar tempat yang disediakan secara terstruktur dibatasi pada daftar mall berdasarkan kota yang telah disiapkan.
5. Untuk kategori Event dan Lainnya, nama tempat dimasukkan secara manual tanpa menyediakan daftar tempat terintegrasi.
6. Pengguna dapat memilih kode lantai atau area parkir yang tersedia atau mengisinya secara manual melalui opsi Lainnya. Informasi tersebut bersifat opsional pada seluruh kategori dan metode pencatatan.
7. Informasi lantai dan area parkir digunakan sebagai petunjuk manual untuk menemukan kendaraan. Aplikasi tidak melakukan penentuan posisi lantai secara otomatis atau menyediakan navigasi indoor presisi.
8. Koordinat lokasi diperoleh menggunakan GPS perangkat dan dapat disesuaikan melalui Maps.
9. Setiap sesi memuat satu foto utama dan satu foto patokan opsional.
10. Pengguna dapat menyimpan beberapa sesi parkir aktif secara bersamaan.
11. Perangkat harus dapat menjangkau server lokal untuk mengakses sesi. Tile OpenStreetMap dan petunjuk arah eksternal memerlukan internet.
12. Pengingat menggunakan local notification yang bergantung pada izin dan pengaturan perangkat.
13. Sesi parkir diselesaikan melalui konfirmasi pengguna setelah kendaraan ditemukan dan diambil, bukan berdasarkan deteksi otomatis sistem.
14. Estimasi biaya mengikuti aturan tarif yang diisi pengguna. Biaya aktual ditentukan oleh pengelola parkir.
15. Fitur pelacakan kendaraan real-time dan deteksi parkir otomatis tidak termasuk dalam cakupan pengembangan versi awal.
16. Struktur kode, repository, jadwal pengerjaan, dan demonstrasi mengikuti ketentuan Project Akhir PPB.
17. Tim menjalankan PostgreSQL lokal dan API sendiri tanpa BaaS. Akses sesi offline berada di luar cakupan UAS.

# 14. Kriteria Keberhasilan

1. Pengguna dapat mendaftar, masuk, memulihkan sesi login yang valid dan keluar. Akun lain tidak dapat mengakses data privatnya.
2. Pengguna dapat memilih kota pada saat membuat sesi parkir.
3. Pengguna dapat memilih metode pencatatan terstruktur atau bebas.
4. Pada metode terstruktur, pengguna dapat memilih kategori Mall, Event, atau Lainnya.
5. Sistem berhasil menampilkan daftar mall sesuai kota yang dipilih.
6. Pengguna dapat memasukkan nama tempat secara manual untuk kategori Event, Lainnya, dan pencatatan bebas.
7. Pengguna dapat memilih kode lantai atau area parkir melalui dropdown, mengisi kode manual melalui opsi Lainnya, atau membiarkan informasi tersebut kosong.
8. Pengguna dapat menambahkan catatan lokasi parkir.
9. Kamera perangkat berhasil mengambil foto kendaraan atau area parkir.
10. Aplikasi berhasil memperoleh koordinat GPS dan menampilkannya pada Maps.
11. Pengguna dapat menggeser pin untuk menyesuaikan titik lokasi sebelum disimpan.
12. Sistem berhasil menyimpan foto, koordinat, kota, informasi tempat, area, catatan, dan waktu pencatatan sesuai data yang diisi pengguna.
13. Pengguna dapat memuat ulang sesi dan foto setelah aplikasi ditutup dan dibuka kembali ketika server tersedia.
14. Pengguna dapat menyimpan lebih dari satu sesi parkir aktif secara bersamaan.
15. Detail sesi menampilkan informasi yang sebelumnya disimpan, termasuk lantai atau area parkir sebagai petunjuk ketika kendaraan berada di gedung bertingkat.
16. Pengguna dapat menentukan durasi pengingat dan menerima notifikasi ketika izin serta pengaturan perangkat mendukung.
17. Pengguna dapat mengonfirmasi penyelesaian sesi setelah kendaraan ditemukan dan diambil.
18. Sistem berhasil mengubah status sesi menjadi selesai dan mencatat waktu penyelesaian.
19. Pengingat yang belum muncul berhasil dibatalkan ketika sesi parkir terkait diselesaikan.
20. Sesi yang selesai tidak lagi muncul pada daftar aktif, tetapi tetap dapat diakses melalui riwayat.
21. Penyelesaian satu sesi tidak memengaruhi sesi parkir aktif lainnya.
22. Sistem dapat menangani peta gagal dimuat, izin perangkat ditolak, GPS tidak tersedia, input tidak valid, dan file foto lokal tidak tersedia tanpa menyebabkan aplikasi berhenti mendadak.
23. Tim dapat menunjukkan pertukaran data Flutter dengan REST API dan memeriksa hasil penyimpanan langsung di PostgreSQL lokal.
24. Halaman menggunakan model bersama, Provider dan komponen UI yang dapat digunakan kembali.
25. Dua kendaraan dapat aktif bersamaan. Pencatatan ganda atau pengarsipan kendaraan yang sedang parkir ditolak.
26. Saat izin lokasi ditolak, pengguna dapat mengonfirmasi pin manual dan melihat kembali foto patokan.
27. Pin pada detail, Temukan Kendaraan dan tautan yang dibagikan merujuk ke koordinat akhir yang sama.
28. Pengguna dapat mengganti atau mematikan pengingat tanpa membuat jadwal ganda.
29. Biaya akhir sesuai tarif pada saat sesi dibuat. Penyelesaian berulang tidak mengubah hasil pertama.
30. Hasil statistik dan daftar riwayat sesuai dengan filter yang dipilih, termasuk saat hasilnya kosong.

# 15. Progress Pengembangan

Bagian ini digunakan untuk memantau perkembangan implementasi fitur dan wajib diperbarui secara berkala selama pengerjaan project.

**Status Awal Project**

| Komponen | Status |
| --- | --- |
| Penyusunan PRD | Revisi Phase 0 UAS per 24 Desember 2026 |
| Persetujuan judul | Diterima dengan catatan revisi |
| Perancangan UI/UX | Delapan halaman UTS tersedia di kode. Konsistensi tampilan dan halaman tambahan perlu ditinjau. |
| Perancangan arsitektur | Kontrak Flutter, REST API dan PostgreSQL lokal telah dirancang dalam [TECH_SPEC.md](TECH_SPEC.md). |
| Pengembangan aplikasi | Implementasi UTS tersedia di [49ca505](https://github.com/solc1us/spark/tree/49ca505bcdbff098620b7a451ed2b0479cad3825). Pengembangan UAS dimulai setelah review. |
| Integrasi backend / REST API | Kontrak disusun. Implementasi fondasi masuk Phase 1. |
| Pengujian aplikasi | Status berikut berdasarkan pemeriksaan kode. Uji Android dan integrasi UAS belum diverifikasi. |
| Dokumentasi akhir | Belum dikerjakan |

**Progress Fitur**

| ID | Fitur | Prioritas | Status |
| --- | --- | --- | --- |
| FR-001 | Autentikasi pengguna | Must Have | Simulasi UTS. Ganti dengan autentikasi server |
| FR-002 | Pengambilan foto parkir | Must Have | Kamera dan pratinjau tersedia di kode UTS |
| FR-003 | Pengambilan koordinat GPS | Must Have | GPS dan retry tersedia. Tambahkan pin manual |
| FR-004 | Penyesuaian titik lokasi | Must Have | Pin OSM dapat digeser. Uji pembacaan dari API |
| FR-005 | Pembuatan sesi parkir | Must Have | Sesi masih lokal. Hubungkan API |
| FR-006 | Penyimpanan foto parkir | Must Have | Path lokal tersedia. Tambahkan penyimpanan dan upload |
| FR-007 | Penyimpanan data parkir | Must Have | Masih dalam memori. Siapkan PostgreSQL |
| FR-008 | Manajemen beberapa parkir aktif | Must Have | Beberapa sesi tersedia. Tambahkan batas per kendaraan |
| FR-009 | Detail lokasi parkir | Must Have | Detail UTS tersedia. Integrasikan foto dan biaya |
| FR-010 | Penyelesaian sesi parkir | Must Have | Penyelesaian lokal tersedia. Tambahkan transaksi server |
| FR-011 | Riwayat parkir | Must Have | Riwayat lokal tersedia. Hubungkan API |
| FR-012 | Pengingat durasi parkir | Must Have | Aktivasi manual di detail. Jadwalkan setelah simpan |
| FR-013 | Catatan lokasi parkir | Must Have | Form UTS tersedia |
| FR-018 | Pemilihan kota | Must Have | Kota dari data contoh |
| FR-019 | Metode pencatatan parkir | Must Have | Kedua metode tersedia di kode UTS |
| FR-020 | Pemilihan kategori tempat | Must Have | Kategori tersedia di kode UTS |
| FR-021 | Daftar mall berdasarkan kota | Must Have | Daftar lokal. Pindahkan ke API |
| FR-022 | Pengisian nama tempat manual | Must Have | Input tersedia di kode UTS |
| FR-023 | Informasi lantai dan area parkir | Must Have | Kode area tersedia. Pisahkan lantai, zona dan pilar |
| FR-015 | Identitas kendaraan | Must Have | Belum diimplementasikan |
| FR-014 | Navigasi menuju lokasi | Should Have | Belum diimplementasikan |
| FR-016 | Perubahan pengingat | Should Have | Belum diimplementasikan |
| FR-017 | Berbagi lokasi parkir | Should Have | Belum diimplementasikan |
| FR-024 | Estimasi biaya parkir | Should Have | Belum diimplementasikan |
| FR-025 | Bantuan parkir indoor | Should Have | Belum diimplementasikan |
| FR-026 | Pencarian dan statistik riwayat | Should Have | Belum diimplementasikan |

**Kendala dan Risiko Awal**

1. Kelayakan konsep dan revisi fitur masih memerlukan validasi akhir dosen.
2. Koordinat GPS tidak selalu dapat menunjukkan lantai atau zona parkir (vertikal) secara presisi.
3. Daftar mall pada server harus sesuai dengan kota yang dipilih.
4. Pemilihan area parkir harus mendukung kode standar, input manual, dan kondisi tanpa area.
5. Proses penyelesaian sesi perlu menjaga konsistensi riwayat dan pembatalan pengingat.
6. Pengelolaan beberapa sesi aktif harus memastikan perubahan satu sesi tidak memengaruhi sesi lainnya.
7. Perangkat Android mungkin tidak dapat menjangkau API lokal saat demonstrasi.
8. Gangguan koneksi saat unggah berisiko menyebabkan berkas tertinggal atau penyimpanan ganda.

**Rencana Penyelesaian Kendala**

1. Menyelaraskan PRD dengan seluruh catatan revisi dosen.
2. Menggunakan informasi lantai, zona, dan catatan sebagai petunjuk tambahan selain koordinat GPS.
3. Gunakan migrasi dan seed PostgreSQL yang sama pada setiap komputer anggota.
4. Menyediakan dropdown kode area dengan opsi Lainnya serta mendukung pengisian kosong.
5. Menggunakan konfirmasi pengguna untuk mengakhiri sesi, menyimpan waktu selesai, dan membatalkan pengingat.
6. Menggunakan identitas unik untuk setiap sesi parkir.
7. Uji koneksi API dari perangkat Android pada jaringan demo dan periksa health check sebelum presentasi.
8. Pertahankan draft saat gagal, bersihkan file yang gagal tersimpan dan muat ulang status kendaraan sebelum mencoba lagi.

**Ketentuan Pembaruan Progress**

Progress diperbarui berdasarkan fitur yang telah diselesaikan, fitur yang sedang dikerjakan, fitur yang belum dimulai, kendala yang ditemukan, serta langkah penyelesaian yang telah dilakukan.

**Catatan pembaruan**

- 5 November 2026 — Implementasi UTS tersedia di branch utama.
- 24 Desember 2026 — Revisi Phase 0 mencakup keputusan PostgreSQL lokal tanpa BaaS, FR-024 sampai FR-026 serta pembagian kerja di [roadmap UAS](ROADMAP-UAS.md).
