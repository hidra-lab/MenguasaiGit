# Menguasai Git Itu Mudah — Repositori Latihan

Repositori pendamping buku **Menguasai Git Itu Mudah: Buku Saku untuk Pemula hingga Mahir** karya Hidra Amnur.
Isinya berkas awal dan skrip pemeriksa untuk laboratorium setiap bab.

| Folder | Isi |
|---|---|
| `bab01/` | Bab 1 — Mengenal Git dan Version Control: laboratorium "Mesin Waktu Pertama Anda" |
| `bab02/` | Bab 2 — Instalasi dan Konfigurasi Awal: skrip pemeriksa konfigurasi |
| `bab03/` | Bab 3 — Alur Kerja Dasar: proyek `resep-nusantara` |
| `bab04/` | Bab 4 — Memeriksa Perubahan dan Riwayat: `diff`, `log`, `.gitignore`, `rm`/`mv` |
| `bab05/` | Bab 5 — Bekerja dengan GitHub: SSH key, remote, dan simulasi dua laptop |
| `bab06/` | Bab 6 — Branching dan Merging: fast-forward, 3-way, `--no-ff`, dan konflik |
| `bab07/` | Bab 7 — Membatalkan Perubahan: `restore`, `amend`, `reset`, `reflog`, `revert`, `stash`, `clean` |
| `bab08/` | Bab 8 — Kolaborasi Tim: Pull Request, fork, tiga cara merge, tag dan rilis |
| `bab09/` | Bab 9 — Menulis Ulang dan Menelusuri Riwayat: `rebase`, `cherry-pick`, `reflog`, `bisect`, `blame` |
| `bab10/` | Bab 10 — Internal Git: objek, referensi, packfile, SHA-256 |
| `bab11/` | Bab 11 — Fitur Lanjutan: hooks, submodule, worktree, partial clone, LFS, signing, alias |
| `bab12/` | Bab 12 — Troubleshooting: Klinik Git (reproduksi 25 kasus) |


## Cara memakai

1. Pasang Git 2.28 atau lebih baru (buku diuji dengan Git 2.98.0).
2. Ikuti laboratorium di buku dengan mengetik sendiri setiap perintah.
3. Setelah selesai, jalankan skrip pemeriksa bab itu untuk membandingkan hasil, misalnya:

```bash
bash bab01/lab01.sh
```

Skrip bekerja di folder sementara dan tidak mengubah repositori Anda. Di Windows, jalankan dari **Git Bash**.

## Berlatih Pull Request

Di Bab 8 Anda akan mem-*fork* repositori ini, menambahkan satu berkas di folder `pembaca/`, lalu membuka Pull Request.

## Lisensi

Kode dan skrip: MIT. Lihat `LICENSE`.
