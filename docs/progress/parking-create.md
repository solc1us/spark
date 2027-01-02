# Progres Parking Creation & Cost

## 2027-01-01

- Kalkulator tarif gratis, tetap, dan per jam tersedia di Flutter dan NestJS.
- Delapan kasus tarif bersama, validasi input, dan registrasi provider diuji.
- Komponen pilihan kendaraan menyimpan pilihan pada draft UAS dan menangani
  daftar kosong atau gagal dimuat; koneksi ke form UAS menunggu integrasi.
- API katalog kota dan mall menyediakan data dari database, dengan validasi
  kota dan pengujian tanpa koneksi database.
- Komponen pilihan kota mengambil katalog melalui API dan mereset mall saat
  kota berubah; koneksi ke form UAS menunggu integrasi.
- Komponen metode dan kategori memperbarui draft serta membersihkan pilihan
  tempat yang tidak lagi relevan saat metode atau kategori berubah.
- Penyimpanan sesi dan integrasi dengan modul lain belum dikerjakan.
- Pengujian backend memerlukan dependensi dan Prisma Client yang sudah dibuat.

## 2027-01-02

- Komponen tempat menyediakan pilihan mall berdasarkan kota atau input nama
  manual; integrasi ke form UAS belum dilakukan.
- Komponen lingkungan dan area menyimpan indoor/outdoor, lantai atau kode area,
  zona, dan pilar pada draft UAS.
- Komponen catatan dan durasi pengingat menyimpan input opsional di draft,
  dengan validasi menit positif; integrasi ke form UAS belum dilakukan.
- Komponen tarif mendukung gratis, tetap, dan progresif dengan batas opsional;
  estimasi awal memakai kalkulator, integrasi ke form UAS belum dilakukan.
