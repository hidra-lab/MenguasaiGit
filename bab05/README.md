# Bab 5 — Laboratorium: Bekerja dengan GitHub

## Bagian A — Terhubung ke GitHub (butuh akun GitHub)

```bash
ls ~/.ssh                                     # sudah punya id_ed25519.pub? lewati ssh-keygen
ssh-keygen -t ed25519 -C "email-anda@contoh.com"
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
cat ~/.ssh/id_ed25519.pub                     # salin ke GitHub: Settings > SSH and GPG keys
ssh -T git@github.com                         # Hi <nama>! You've successfully authenticated, ...

# Buat repository kosong "resep-nusantara" di GitHub (tanpa README), lalu:
cd ~/resep-nusantara
git remote add origin git@github.com:<nama-anda>/resep-nusantara.git
git push -u origin main

# Edit README.md di situs GitHub, commit, lalu:
git pull
git log --oneline -2
```

## Bagian B — Dua laptop, satu remote (tanpa internet)

```bash
cd ~/resep-nusantara
git remote rename origin github               # hanya bila Bagian A sudah dikerjakan

cd ~
git init --bare -q server/resep-nusantara.git
cd ~/resep-nusantara
git remote add origin ~/server/resep-nusantara.git
git push -u origin main
git branch -vv

# Laptop kantor
cd ~
git clone ~/server/resep-nusantara.git laptop-kantor/resep-nusantara
cd laptop-kantor/resep-nusantara
printf "# Gado-gado\n\n## Bahan\n- kangkung, tauge, kentang\n" > resep/gado-gado.md
git add resep/gado-gado.md
git commit -m "Tambah resep gado-gado"
git push

# Laptop rumah: fetch, lihat, pull
cd ~/resep-nusantara
git status
git fetch
git status                                    # behind by 1 commit
git log --oneline main..origin/main
git diff --stat main origin/main
git pull

# Push ditolak
cd ~/laptop-kantor/resep-nusantara
git pull -q
echo "- bumbu kacang" >> resep/gado-gado.md
git commit -qam "Tambah bumbu kacang pada gado-gado"
git push -q
cd ~/resep-nusantara
echo "Resep dikumpulkan sejak 2026." >> README.md
git commit -qam "Tambah keterangan tahun di README"
git push                                      # ! [rejected] (fetch first)
git pull                                      # simpan pesan merge di editor
git log --oneline --graph -5
git push

# Mengelola remote
git remote show origin
git remote rename origin github && git remote -v && git remote rename github origin

# Bila Bagian A sudah dikerjakan: kembalikan GitHub sebagai origin
git remote remove origin
git remote rename github origin
git push
```

Periksa Bagian B secara otomatis (bekerja di folder sementara, tidak mengubah repository Anda):

```bash
bash lab05.sh
```
