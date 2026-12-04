# Security Checklist — Minggu 13 (Rencana Implementasi Penuh di Minggu 15)

| No | Item Keamanan | Detail Kebijakan | Status |
| :-: | :--- | :--- | :---: |
| 1 | Role `desa_admin` | Semua hak (`ALL PRIVILEGES`) atas schema `desa`, tabel, dan sequence | Disiapkan di `08_security.sql` |
| 2 | Role `desa_petugas` | `SELECT` pada `warga` & `kartu_keluarga`; `SELECT, INSERT, UPDATE` pada `permohonan_surat` & `pengaduan_warga` | Disiapkan di `08_security.sql` |
| 3 | Role `desa_viewer` | Hanya `SELECT` pada seluruh tabel schema `desa` | Disiapkan di `08_security.sql` |
| 4 | Kebersihan Credential | Tidak ada password, token, atau credential yang masuk ke repository Git maupun layanan AI | Terpenuhi (role `NOLOGIN`, `.gitignore` mengecualikan `.env`/`*.pgpass`) |
| 5 | Pencegahan SQL Injection | Seluruh query aplikasi wajib memakai parameterized queries / prepared statements | Terjadwal Minggu 15 |
