#!/usr/bin/env bash
# Laboratorium Bab 3: proyek "resep-nusantara".
# Mengulang semua langkah laboratorium di folder sementara lalu memeriksa hasilnya.
# Pemakaian (Git Bash, Terminal macOS, atau Linux):  bash lab03.sh
set -euo pipefail
kerja=$(mktemp -d); cd "$kerja"; echo "Folder latihan: $kerja"
git init -q -b main resep-nusantara; cd resep-nusantara
git config user.name "Rina Wijaya"; git config user.email "rina@contoh.id"

printf "# Resep Nusantara\n\nKumpulan resep masakan daerah.\n" > README.md
git add README.md
git commit -q -m "Tambah README proyek resep"

printf "# Rendang\n\n## Bahan\n- 1 kg daging sapi\n" > rendang.md
printf "# Soto Betawi\n" > soto.md
echo "Dikelola oleh Rina." >> README.md
git add README.md rendang.md
echo "- 400 ml santan" >> rendang.md
git add rendang.md
git commit -q -m "Tambah resep rendang dan nama pengelola"

echo "- 3 lembar daun jeruk" >> rendang.md
echo "Kontribusi terbuka." >> README.md
git commit -q -a -m "Lengkapi bahan rendang"

git add .
git commit -q -m "Tambah kerangka resep soto Betawi"

printf "\n## Bahan\n- 500 g daging sapi\n- 1 liter susu cair\n" >> soto.md
git add soto.md
git commit -q -m "Tambah bahan soto Betawi" -m "Kuah memakai susu cair, bukan santan, sesuai resep keluarga."

gagal=0
periksa() { if eval "$2"; then echo "[OK   ] $1"; else echo "[GAGAL] $1"; gagal=1; fi; }
periksa "ada lima commit"                       '[ "$(git rev-list --count HEAD)" = 5 ]'
periksa "commit kedua memuat santan"            'git show HEAD~3:rendang.md | grep -q santan'
periksa "commit -a ikut membawa README.md"      'git show --name-only --format= HEAD~2 | grep -q README.md'
periksa "pesan commit terakhir punya badan"     '[ -n "$(git log -1 --format=%b)" ]'
periksa "working tree bersih"                   '[ -z "$(git status --porcelain)" ]'
git log --oneline
cd / && rm -rf "$kerja"
exit $gagal
