# Kontrak REST Spark UAS · v1

Host dikonfigurasi lewat API_BASE_URL dengan awalan /api. Semua endpoint privat memakai Authorization Bearer token kecuali health, register dan login. Sukses JSON dibungkus dalam data. Pengecualian adalah konten foto biner. Bentuk lengkap setiap request dan respons terdapat di [examples.json](examples.json), termasuk contoh error. Semua nilai simulasi.

| Operasi | Pemilik | Sukses | Aturan |
|---|---|---|---|
| GET /health | Jeremy | 200 | Periksa database. Gagal koneksi memberi 503. |
| POST /auth/register | Petra | 201 | name, email dan password. Kembalikan akun dan token. |
| POST /auth/login | Petra | 200 | email dan password. Respons sama dengan register. |
| GET /auth/me | Petra | 200 | Akun pemilik token. Logout dilakukan lokal. |
| GET /vehicles | Petra | 200 | Daftar kendaraan. Sertakan arsip untuk filter riwayat dengan includeArchived=true. |
| POST /vehicles | Petra | 201 | name, type car atau motorcycle, plate, color dan isPrimary. Kendaraan pertama menjadi utama. |
| GET /vehicles/:id | Petra | 200 | Kendaraan milik akun. |
| PATCH /vehicles/:id | Petra | 200 | Ubah field yang dikirim. archived=true mengarsipkan, isPrimary=true memindahkan pilihan utama. |
| GET /cities | Meizar | 200 | Daftar kota dan posisi tengah. |
| GET /places | Meizar | 200 | cityId wajib. Untuk form UAS, daftar mall sesuai kota. |
| POST /sessions | Meizar | 201 | Multipart berisi payload JSON sebagai teks, vehiclePhoto wajib dan landmarkPhoto opsional. Tolak duplikasi sesi aktif dengan 409. |
| GET /photos/:id | Jeremy | 200 | Periksa pemilik sesi sebelum membaca file. Kembalikan byte gambar dengan Content-Type sesuai file. |
| GET /sessions/:id | Dhaifullah | 200 | Sesi, nama kendaraan, kota, tempat, daftar foto dan tarif. |
| PATCH /sessions/:id/reminder | Dhaifullah | 200 | reminderAt UTC mendatang atau null untuk menonaktifkan. Sesi harus aktif. |
| PATCH /sessions/:id/complete | Dhaifullah | 200 | Server menetapkan waktu, menghitung biaya dan mengosongkan reminderAt. Aman diulang. |
| GET /sessions | Ariz | 200 | status active atau completed, q, vehicleId, from, to, sort date atau duration dan order asc atau desc. Default active, date, desc. |
| GET /statistics | Ariz | 200 | Sesi selesai saja, q, vehicleId, from dan to. Terapkan filter yang sama dengan riwayat. |

## Konsistensi field

- ID string. Waktu ISO 8601 UTC. Untuk filter, from inklusif dan to eksklusif. Flutter mengubah batas hari lokal ke UTC. Daftar aktif memakai startedAt, riwayat memakai completedAt. Durasi dalam detik kecuali reminderMinutes saat membuat sesi. Nilai rupiah integer.
- mode structured atau free. Untuk structured pilih category mall berikut placeId, atau event maupun other dengan placeName. Untuk free, kosongkan category dan placeId. environment indoor atau outdoor. Pin akhir wajib, locationSource gps atau manual. Field floor, zone, pillar dan notes opsional.
- tariff.type free tanpa parameter, flat dengan flatFee, atau hourly dengan firstHour, nextHour dan maxPerSession opsional. Saat membuat sesi gunakan reminderMinutes positif atau null. Untuk pengingat sebelum kenaikan tarif, hitung menit atau waktu target dari aturan tarif, lalu simpan perubahan via PATCH. Jangan menggunakan dua jadwal per sesi.
- GET daftar menggunakan struktur sesi yang sama dengan detail. GET statistik menghasilkan count, totalDurationSeconds, averageDurationSeconds dibulatkan ke detik terdekat, totalEstimatedCost, favoritePlace. Jika seri, pilih nama teratas menurut urutan alfabet. Abaikan nama kosong. Bila kosong, semua nilai numerik nol dan favoritePlace null.
- 401 kredensial tidak valid, 403 akses ditolak, 404 tidak ditemukan atau bukan milik akun, 409 konflik data, 413 payload terlalu besar, 422 input salah (termasuk JSON rusak), 500 kesalahan internal, 503 layanan tidak tersedia. Respons gagal memiliki error.code dan error.message. Jika penyimpanan gagal setelah berkas diterima, bersihkan berkas baru dan pertahankan draft perangkat.
