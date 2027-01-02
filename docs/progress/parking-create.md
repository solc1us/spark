# Progres Parking Creation & Cost

## 2027-01-01

- Kalkulator tarif gratis, tetap, dan per jam tersedia di Flutter dan NestJS.
- Delapan kasus tarif bersama, validasi input, dan registrasi provider diuji.
- Komponen pilihan kendaraan menyimpan pilihan pada draft UAS dan menangani
  daftar kosong atau gagal dimuat.
- API katalog kota dan mall menyediakan data dari database, dengan validasi
  kota dan pengujian tanpa koneksi database.
- Komponen pilihan kota mengambil katalog melalui API dan mereset mall saat
  kota berubah.
- Komponen metode dan kategori memperbarui draft serta membersihkan pilihan
  tempat yang tidak lagi relevan saat metode atau kategori berubah.
- Penyimpanan sesi dan integrasi dengan modul lain belum dikerjakan.
- Pengujian backend memerlukan dependensi dan Prisma Client yang sudah dibuat.

## 2027-01-02

- Komponen tempat menyediakan pilihan mall berdasarkan kota atau input nama
  manual.
- Komponen lingkungan dan area menyimpan indoor/outdoor, lantai atau kode area,
  zona, dan pilar pada draft UAS.
- Komponen catatan dan durasi pengingat menyimpan input opsional di draft,
  dengan validasi menit positif.
- Komponen tarif mendukung gratis, tetap, dan progresif dengan batas opsional;
  estimasi awal memakai kalkulator.
- Halaman form UAS menggabungkan komponen, memvalidasi input, dan meneruskan
  draft yang sama ke route foto UAS. Route dari dashboard belum disambungkan.
- Validasi payload pembuatan sesi di backend disiapkan dan diuji.
- Pemeriksaan kendaraan milik pengguna, status arsip/sesi aktif, kota, dan
  mall disiapkan untuk transaksi pembuatan sesi. Penguncian kendaraan perlu
  dikoordinasikan dengan modul kendaraan.
- Penyimpanan data sesi dan referensi foto dalam satu transaksi disiapkan.
  Pengujian memakai database tiruan.
- Penyimpanan foto dan sesi disiapkan dengan pembersihan saat kegagalan yang
  pasti. Jika hasil transaksi tidak diketahui, foto dipertahankan untuk
  diperiksa melalui log agar sesi yang mungkin tersimpan tidak kehilangan foto.
  Implementasi `PhotoStorage` perlu membersihkan file jika `save` gagal
  sebelum mengembalikan referensi.
- Endpoint `POST /sessions` menerima multipart dengan foto JPEG, PNG, atau
  WebP hingga 10 MiB per foto dan payload hingga 128 KiB. Validasi foto baru
  memeriksa tipe dan signature awal; autentikasi dan penyimpanan foto asli
  masih placeholder. Pengujian memakai layanan tiruan.
- Flutter menyiapkan payload multipart dan memvalidasi draft serta berkas
  sebelum dikirim. Pengiriman ke endpoint dan pengingat belum dihubungkan.
