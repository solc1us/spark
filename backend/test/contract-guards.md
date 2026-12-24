# Penggantian tes sementara

Tes `app.test.ts` mencatat rute yang masih mengembalikan 501 pada Phase 1. Saat mengimplementasikan rute, tambahkan operasi persis seperti di `docs/contracts/examples.json` ke `implemented` di file tes dan sertakan tes sukses, input salah serta akses akun lain dalam PR yang sama. Pemeriksaan 401 tetap berjalan untuk semua rute privat. Override `RequireUserGuard` hanya pada Nest TestingModule. Gunakan pengujian integrasi di PostgreSQL lokal untuk memeriksa transaksi dan relasi.
