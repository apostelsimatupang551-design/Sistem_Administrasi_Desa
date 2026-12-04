# Performance Baseline — Minggu 13

Pengukuran dijalankan **sebelum** penambahan index optimasi (`06_indexes.sql`), menggunakan `EXPLAIN (ANALYZE, BUFFERS)` pada database `sbd_desa` schema `desa`.

| Query | Deskripsi | Jenis Scan | Execution Time | File Output |
| :---: | :--- | :--- | :---: | :--- |
| **Q1** | Cari warga per nama (`LIKE 'Warga 5-%'`) | *(isi setelah menjalankan `04_queries.sql`)* | *(isi ms)* | `q1_warga_nama.txt` |
| **Q2** | Surat per status `'Diproses'` dan rentang tanggal | *(isi setelah menjalankan `04_queries.sql`)* | *(isi ms)* | `q2_surat_status_tanggal.txt` |
| **Q3** | Rekap penerima bantuan per dusun | *(isi setelah menjalankan `04_queries.sql`)* | *(isi ms)* | `q3_rekap_bantuan_dusun.txt` |

> Jalankan `.\run_baseline.ps1` (atau `psql -U postgres -d sbd_desa -f database/04_queries.sql`) dan salin hasil aktual `EXPLAIN (ANALYZE, BUFFERS)` ke tabel di atas sebagai acuan pembanding optimasi Minggu 14–15.
