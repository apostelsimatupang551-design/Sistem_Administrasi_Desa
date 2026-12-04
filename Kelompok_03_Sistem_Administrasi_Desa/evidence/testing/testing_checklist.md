# Testing Checklist — 10 Test Case Baseline (`database/09_testing.sql`)

| No | Skenario | Hasil yang Diharapkan | Jenis | Status Verifikasi |
| :-: | :--- | :--- | :--- | :--- |
| 1 | Insert warga valid | Berhasil | Normal | Siap di `09_testing.sql` |
| 2 | Insert warga dengan NIK duplikat | Ditolak (`UNIQUE`) | Duplikasi | Siap di `09_testing.sql` |
| 3 | Insert warga dengan NIK bukan 16 digit | Ditolak (`CHECK`) | Batas | Siap di `09_testing.sql` |
| 4 | Dua kepala keluarga pada satu KK | Ditolak (unique index) | Constraint | Siap di `09_testing.sql` |
| 5 | Tanggal terbit lebih awal dari tanggal pengajuan | Ditolak (`CHECK`) | Constraint | Siap di `09_testing.sql` |
| 6 | Nomor surat sama untuk jenis surat yang sama | Ditolak (`UNIQUE`) | Duplikasi | Siap di `09_testing.sql` |
| 7 | KK yang sama menerima program yang sama dua kali | Ditolak (`UNIQUE`) | Duplikasi | Siap di `09_testing.sql` |
| 8 | Insert warga dengan `id_kk` yang tidak ada | Ditolak (`FK`) | Gagal | Siap di `09_testing.sql` |
| 9 | Seed dijalankan dua kali | Tanpa error, jumlah data tetap | Normal | Siap di `03_seed.sql` + `09_testing.sql` |
| 10 | `desa_viewer` mencoba `INSERT` | Ditolak (`permission denied`) | Hak akses | Siap di `09_testing.sql` |
