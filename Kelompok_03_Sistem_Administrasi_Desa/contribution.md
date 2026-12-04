# Pembagian Tugas & Kontribusi Anggota — Kelompok 3

Setiap anggota bertanggung jawab mengerjakan seluruh deliverable untuk modulnya masing-masing:
1. Aturan bisnis modul
2. Bagian ERD modul
3. DDL tabel modul (`02_schema.sql`)
4. Seed awal modul (`03_seed.sql`)
5. Satu query baseline (`04_queries.sql`)
6. Dua test case (`09_testing.sql`)

Koordinator gabungan bertugas menggabungkan hasil dari seluruh anggota dan melakukan verifikasi integrasi.

---

## 1. Matriks Pembagian Tugas

| No | Anggota (NIM) | Modul | Tabel yang Dikelola | Tugas Koordinator Gabungan |
| :-: | :--- | :--- | :--- | :--- |
| 1 | **Grace Yulia Sidabutar** (`41425053`) | Wilayah & KK | `dusun`, `kartu_keluarga` | ERD final (`erd.pdf`, `ERD_Sistem_Administrasi_Desa.png`) + `database/01_create_database.sql` |
| 2 | **Deanissa Margareth Sitorus** (`41425011`) | Warga & Mutasi | `warga`, `mutasi_penduduk` | Penggabungan `database/02_schema.sql` utuh |
| 3 | **Stefanie Nurhaini Harianja** (`41425014`) | Perangkat & Jenis Surat | `perangkat_desa`, `jenis_surat` | Penggabungan `database/03_seed.sql` utuh |
| 4 | **Apostel Mangara Simatupang** (`41425010`) | Layanan Surat | `permohonan_surat`, `pengaduan_warga` | Backup awal (`backup/`) + Performance baseline (`evidence/explain_analyze/`) |
| 5 | **Alusan Franciscus Simanjuntak** (`41425040`) | Bantuan Sosial | `program_bantuan`, `penerima_bantuan` | `README.md`, `contribution.md`, dan catatan AI (`AI_Use_Statement.pdf`) |

---

## 2. Pemetaan 10 Test Case Baseline (`database/09_testing.sql`)

| Test | Skenario | Modul / Penanggung Jawab | Hasil yang Diharapkan |
| :-: | :--- | :--- | :--- |
| 1 | Insert warga valid | Warga & Mutasi (Deanissa) | Berhasil |
| 2 | Insert warga dengan NIK duplikat | Warga & Mutasi (Deanissa) | Ditolak (`UNIQUE`) |
| 3 | Insert warga dengan NIK bukan 16 digit | Wilayah & KK / Warga (Grace / Deanissa) | Ditolak (`CHECK`) |
| 4 | Dua kepala keluarga pada satu KK | Wilayah & KK (Grace) | Ditolak (partial unique index) |
| 5 | Tanggal terbit lebih awal dari tanggal pengajuan | Layanan Surat (Apostel) | Ditolak (`CHECK`) |
| 6 | Nomor surat sama untuk jenis surat yang sama | Perangkat & Jenis Surat (Stefanie) | Ditolak (`UNIQUE`) |
| 7 | KK yang sama menerima program yang sama dua kali | Bantuan Sosial (Alusan) | Ditolak (`UNIQUE`) |
| 8 | Insert warga dengan `id_kk` yang tidak ada | Bantuan Sosial / Relasi KK (Alusan / Grace) | Ditolak (`FK`) |
| 9 | Seed dijalankan dua kali | Koordinator Seed (Stefanie) | Tanpa error, jumlah data tetap |
| 10 | `desa_viewer` mencoba `INSERT` | Layanan Surat & Keamanan (Apostel) | Ditolak (`permission denied`) |

---

## 3. Log Progres Mingguan

| Minggu | Target Deliverable | Status |
| :---: | :--- | :--- |
| **Minggu 13** | Inisiasi & Baseline (tema, aturan bisnis, ERD, schema awal, repo, seed awal, pembagian tugas, backup awal, performance baseline, checklist security & testing) | Struktur & script siap; eksekusi PostgreSQL menunggu verifikasi lokal |
| **Minggu 14** | Views, Functions, Triggers (Aturan 6 & 7), model data JSONB, optimasi index awal | Terjadwal |
| **Minggu 15** | Security (RBAC penuh, SQL injection check), optimasi lanjutan, transaksi & concurrency | Terjadwal |
| **Minggu 16** | Finalisasi `laporan.pdf`, `AI_Use_Statement.pdf`, `link_video_demo.txt`, dan pengumpulan | Terjadwal |
