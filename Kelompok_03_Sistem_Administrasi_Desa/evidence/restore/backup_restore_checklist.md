# Checklist Backup & Restore Awal — Minggu 13

## Perintah Backup & Restore

```bash
pg_dump -U postgres -d sbd_desa -F c -f backup/sbd_desa_baseline.dump
createdb -U postgres sbd_desa_restore
pg_restore -U postgres -d sbd_desa_restore backup/sbd_desa_baseline.dump
```

## Verifikasi Konsistensi Baris (`sbd_desa` vs `sbd_desa_restore`)

| Tabel | Target Seed | Jumlah di `sbd_desa` | Jumlah di `sbd_desa_restore` | Status |
| :--- | :---: | :---: | :---: | :---: |
| `desa.dusun` | 4 | *(verifikasi lokal)* | *(verifikasi lokal)* | Pending |
| `desa.kartu_keluarga` | 100 | *(verifikasi lokal)* | *(verifikasi lokal)* | Pending |
| `desa.warga` | 300 | *(verifikasi lokal)* | *(verifikasi lokal)* | Pending |
| `desa.mutasi_penduduk` | 100 | *(verifikasi lokal)* | *(verifikasi lokal)* | Pending |
| `desa.perangkat_desa` | 5 | *(verifikasi lokal)* | *(verifikasi lokal)* | Pending |
| `desa.jenis_surat` | 4 | *(verifikasi lokal)* | *(verifikasi lokal)* | Pending |
| `desa.permohonan_surat` | 500 | *(verifikasi lokal)* | *(verifikasi lokal)* | Pending |
| `desa.pengaduan_warga` | 30 | *(verifikasi lokal)* | *(verifikasi lokal)* | Pending |
| `desa.program_bantuan` | 3 | *(verifikasi lokal)* | *(verifikasi lokal)* | Pending |
| `desa.penerima_bantuan` | 60 | *(verifikasi lokal)* | *(verifikasi lokal)* | Pending |
