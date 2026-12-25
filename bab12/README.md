# Bab 12 — Laboratorium: Klinik Git

Semua skenario dikerjakan di `~/klinik` (lihat buku, 12.9). Ringkasan:

| Skenario | Kasus | Cara memicu |
|---|---|---|
| 1 | 2 | `HOME=/tmp/kosong-klinik git commit` di repo baru |
| 2 | 6 | `git push -u origin main` sebelum ada commit; branch bernama `master` |
| 3 | 7, 8 | remote berisi README, repo lokal dibuat terpisah |
| 4 | 9, 10 | `pull.rebase` belum diatur; perubahan lokal pada berkas yang sama |
| 5 | 13 | `git checkout HEAD~1` lalu commit |
| 6 | 14, 15 | commit di `main` yang salah tempat; `git branch -D` |
| 7 | 18 | `.env` ter-commit; sebelum dan sesudah push (`git filter-repo`) |
| 8 | 20, 21 | `touch .git/index.lock`; folder milik pengguna lain |
| 9 | 22, 23 | `git remote add origin` dua kali; push branch baru tanpa `-u` |
| 10 | 24 | hook `pre-receive` di server menolak push ke `main` |

Reproduksi otomatis 12 kasus: `bash lab12.sh`
