# Sistem Administrasi Desa — Kelompok 3

Proyek Akhir Mata Kuliah **Sistem Basis Data (4142103)** · Program Studi D4 Teknologi Rekayasa Perangkat Lunak (TRPL) · TA 2026/2027.

- **Tema**: Sistem Administrasi Desa (kependudukan, layanan surat, pengaduan, dan bantuan sosial)
- **DBMS**: PostgreSQL (versi target modul: PostgreSQL 17 · database `sbd_desa` · schema `desa`)

---

## Anggota Kelompok 3

| No | Nama | NIM | Modul Utama |
| :-: | :--- | :---: | :--- |
| 1 | Apostel Mangara Simatupang | 41425010 | Layanan Surat (`permohonan_surat`, `pengaduan_warga`) |
| 2 | Grace Yulia Sidabutar | 41425053 | Wilayah & KK (`dusun`, `kartu_keluarga`) |
| 3 | Alusan Franciscus Simanjuntak | 41425040 | Bantuan Sosial (`program_bantuan`, `penerima_bantuan`) |
| 4 | Deanissa Margareth Sitorus | 41425011 | Warga & Mutasi (`warga`, `mutasi_penduduk`) |
| 5 | Stefanie Nurhaini Harianja | 41425014 | Perangkat & Jenis Surat (`perangkat_desa`, `jenis_surat`) |

---

## 1. Tema, Masalah, dan Batas Sistem

- **Masalah**: Data warga, Kartu Keluarga (KK), permohonan surat, dan penerima bantuan sosial masih dicatat secara manual sehingga rawan data ganda, sulit dicari, dan penerima bantuan berpotensi tercatat dobel.
- **Pengguna**: Kepala Desa, Perangkat Desa, Petugas Layanan, dan Warga.
- **Kebutuhan Data**: Data dusun, KK, warga, mutasi penduduk, perangkat desa, jenis surat, permohonan surat, pengaduan warga, program bantuan, dan penerima bantuan (total 10 tabel pada schema `desa`).
- **Batas Sistem**: Sistem hanya mencakup kependudukan, layanan surat, pengaduan warga, dan bantuan sosial. Pengelolaan keuangan/APBDes tidak termasuk dalam cakupan proyek ini.

---

## 2. Aturan Bisnis

| No | Aturan Bisnis | Penegakan |
| :-: | :--- | :--- |
| 1 | NIK dan No. KK harus unik dan terdiri dari 16 digit | `UNIQUE` + `CHECK (~ '^[0-9]{16}$')` |
| 2 | Satu KK hanya punya satu kepala keluarga | Partial unique index `uq_kepala_per_kk` |
| 3 | Tanggal terbit surat tidak boleh sebelum tanggal pengajuan | `CHECK (tanggal_terbit IS NULL OR tanggal_terbit >= tanggal_pengajuan)` |
| 4 | Nomor surat unik per jenis surat | `UNIQUE (id_jenis, nomor_surat)` |
| 5 | Satu KK hanya boleh menerima satu program bantuan satu kali | `UNIQUE (id_program, id_kk)` |
| 6 | Hanya warga berstatus `Aktif` yang boleh mengajukan surat | Trigger (Minggu 14) |
| 7 | Status surat berjalan berurutan: `Diajukan` → `Diproses` → `Disetujui`/`Ditolak` → `Selesai` | Trigger (Minggu 14) |

---

## 3. Struktur Repository

```text
Kelompok_03_Sistem_Administrasi_Desa/
├── README.md
├── laporan.pdf
├── erd.pdf
├── ERD_Sistem_Administrasi_Desa.png
├── contribution.md
├── AI_Use_Statement.pdf
├── link_video_demo.txt
├── run_baseline.ps1
├── database/
│   ├── 01_create_database.sql
│   ├── 02_schema.sql
│   ├── 03_seed.sql
│   ├── 04_queries.sql
│   ├── 05_views.sql
│   ├── 06_indexes.sql
│   ├── 07_functions_triggers.sql
│   ├── 08_security.sql
│   └── 09_testing.sql
├── migration/
├── backup/
└── evidence/
    ├── query_results/
    ├── explain_analyze/
    ├── transactions/
    ├── security/
    ├── testing/
    └── restore/
```

---

## 4. Cara Menjalankan dari Database Kosong

> **Catatan Keamanan**: Jangan pernah menyimpan password atau credential PostgreSQL di dalam repository Git.

### A. Menggunakan pgAdmin 4

GitHub menyimpan file proyek dan skrip SQL; GitHub bukan server database dan tidak terhubung langsung ke pgAdmin. Clone atau unduh repository ke komputer terlebih dahulu, lalu gunakan pgAdmin untuk terhubung ke server PostgreSQL.

1. Pastikan PostgreSQL berjalan. Di pgAdmin, klik kanan **Servers** → **Register** → **Server**.
2. Pada tab **General**, isi nama koneksi, misalnya `PostgreSQL Lokal`.
3. Pada tab **Connection**, isi **Host name/address** (`localhost` untuk server lokal), **Port** (`5432` jika tidak diubah), **Maintenance database** (`postgres`), dan username PostgreSQL. Masukkan password PostgreSQL yang dibuat saat instalasi; password GitHub tidak digunakan di sini.
4. Klik **Save**, lalu buka koneksi server. Jika PostgreSQL berada di layanan hosting, gunakan nilai host, port, database, dan username dari penyedia layanan tersebut.
5. Klik kanan database `postgres` → **Query Tool**. Gunakan tombol **Open File** untuk membuka `database/01_create_database.sql` dari salinan lokal repository, lalu jalankan dengan **Execute** (ikon ▶ / F5).
6. Refresh **Databases**, lalu pilih database `sbd_desa` → **Query Tool**. Buka dan jalankan skrip berikut satu per satu sesuai urutan:
   `02_schema.sql`, `03_seed.sql`, `04_queries.sql`, `05_views.sql`, `06_indexes.sql`, `07_functions_triggers.sql`, `08_security.sql`, dan `09_testing.sql`.

Jalankan `01_create_database.sql` saat terhubung ke database `postgres`, bukan `sbd_desa`. Jalankan skrip lainnya pada `sbd_desa`. Untuk pemakaian biasa, `03_seed.sql` cukup dijalankan sekali; menjalankannya dua kali hanya diperlukan saat menguji idempotensi seed.

### B. Menggunakan `psql` secara berurutan

1. Buat database `sbd_desa`:
   ```bash
   psql -U postgres -f database/01_create_database.sql
   ```
2. Jalankan schema awal, seed awal, dan query/testing pada database `sbd_desa`:
   ```bash
   psql -U postgres -d sbd_desa -f database/02_schema.sql
   psql -U postgres -d sbd_desa -f database/03_seed.sql
   # Uji idempotensi seed (Test Case 9): jalankan 03_seed.sql sekali lagi
   psql -U postgres -d sbd_desa -f database/03_seed.sql
   psql -U postgres -d sbd_desa -f database/04_queries.sql
   psql -U postgres -d sbd_desa -f database/05_views.sql
   psql -U postgres -d sbd_desa -f database/06_indexes.sql
   psql -U postgres -d sbd_desa -f database/07_functions_triggers.sql
   psql -U postgres -d sbd_desa -f database/08_security.sql
   psql -U postgres -d sbd_desa -f database/09_testing.sql
   ```

### C. Backup & Restore Baseline

```bash
pg_dump -U postgres -d sbd_desa -F c -f backup/sbd_desa_baseline.dump
createdb -U postgres sbd_desa_restore
pg_restore -U postgres -d sbd_desa_restore backup/sbd_desa_baseline.dump
```

Verifikasi pada kedua database (`sbd_desa` dan `sbd_desa_restore`):
```sql
SELECT count(*) FROM desa.warga; -- Hasil harus sama: 300
```

### D. Script Otomatis (Windows PowerShell)

Jalankan `.\run_baseline.ps1` untuk mengeksekusi seluruh rangkaian `01`–`09`, `pg_dump`, `pg_restore`, verifikasi baris, serta menyimpan log hasil ke folder `evidence/`.

---

## 5. Kebijakan Commit Git

Setiap anggota kelompok melakukan commit menggunakan akun Git masing-masing sesuai modul dan tanggung jawab koordinator pada [contribution.md](contribution.md).
