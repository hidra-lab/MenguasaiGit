#!/usr/bin/env bash
# Laboratorium Bab 7: restore, amend, reset (soft/mixed/hard), reflog, revert, stash, dan clean.
# Mengulang langkah-langkah inti di folder sementara lalu memeriksa hasilnya.
# Pemakaian (Git Bash, Terminal macOS, atau Linux):  bash lab07.sh
set -euo pipefail
kerja=$(mktemp -d); cd "$kerja"; echo "Folder latihan: $kerja"
git init -q --bare -b main server.git
git clone -q server.git resep 2>/dev/null; cd resep
git config user.name "Rina Wijaya"; git config user.email "rina@contoh.id"
git switch -q -c main 2>/dev/null || true
mkdir resep
printf "# Resep Nusantara\n" > README.md
printf "# Rendang\n" > resep/rendang.md
git add .; git commit -q -m "Awal proyek resep"
printf "# Gudeg\n" > resep/gudeg.md; git add .; git commit -q -m "Tambah kerangka resep gudeg"
git push -q -u origin main

# restore
echo "- 1 kg garam (salah ketik!)" >> resep/rendang.md
git restore resep/rendang.md
restore_ok=$([ -z "$(git status --porcelain)" ] && echo 1 || echo 0)

# amend
printf "# Klepon\n" > resep/klepon.md; git add .; git commit -q -m "Tamabh resp klepon"
lama=$(git rev-parse HEAD)
git commit -q --amend -m "Tambah resep klepon"
echo "- Klepon" >> README.md; git add README.md; git commit -q --amend --no-edit

# reset --soft: tiga commit jadi satu
printf "# Es Cendol\n" > resep/es-cendol.md; git add .; git commit -q -m "Mulai resep es cendol"
echo "- cendol hijau" >> resep/es-cendol.md; git commit -q -am "tambah cendol"
echo "- santan" >> resep/es-cendol.md; git commit -q -am "tambah kuah"
git reset -q --soft HEAD~3; git commit -q -m "Tambah resep es cendol"

# reset --hard lalu reflog
printf "# Bika Ambon\n" > resep/bika-ambon.md; git add .; git commit -q -m "Tambah kerangka bika ambon"
git reset -q --hard HEAD~1
hilang=$([ ! -e resep/bika-ambon.md ] && echo 1 || echo 0)
git reset -q --hard "HEAD@{1}"

# revert commit yang sudah di-push
git push -q
target=$(git log --format=%h -1 -- resep/gudeg.md)
git revert --no-edit "$target" >/dev/null
git push -q

# stash
echo "- kluwek" >> resep/rendang.md; echo "foto" > foto.txt
git stash push -q -u -m "setengah jadi"
bersih_stash=$([ -z "$(git status --porcelain)" ] && echo 1 || echo 0)
git stash pop -q
kembali=$([ -f foto.txt ] && grep -q kluwek resep/rendang.md && echo 1 || echo 0)
git restore resep/rendang.md

# clean
mkdir -p tmp; echo x > tmp/uji.txt
git clean -q -fd

gagal=0
periksa() { if eval "$2"; then echo "[OK   ] $1"; else echo "[GAGAL] $1"; gagal=1; fi; }
periksa "restore membuang edit yang belum di-add"     '[ "$restore_ok" = 1 ]'
periksa "amend mengganti hash dan memperbaiki pesan" '[ "$(git rev-parse HEAD)" != "$lama" ] && git log --format=%s | grep -qx "Tambah resep klepon"'
periksa "amend --no-edit menyertakan README.md"      'git show --name-only --format= ":/Tambah resep klepon" | grep -qx README.md'
periksa "reset --soft: tiga commit menjadi satu"      '! git log --format=%s | grep -q "^tambah " && git log --format=%s | grep -qx "Tambah resep es cendol"'
periksa "reset --hard sempat membuang bika ambon"     '[ "$hilang" = 1 ]'
periksa "reflog menyelamatkan bika ambon"             'git log --format=%s | grep -qx "Tambah kerangka bika ambon"'
periksa "revert membuat commit pembalik"              'git log -1 --format=%s | grep -q "^Revert " && [ ! -e resep/gudeg.md ]'
periksa "server sama dengan lokal setelah revert"     '[ "$(git rev-parse main)" = "$(git rev-parse origin/main)" ]'
periksa "stash menyimpan lalu mengembalikan pekerjaan" '[ "$bersih_stash" = 1 ] && [ "$kembali" = 1 ]'
periksa "clean menghapus folder tmp/ untracked"       '[ ! -e tmp ]'
rm -f foto.txt
periksa "working tree bersih"                         '[ -z "$(git status --porcelain)" ]'
git log --oneline -6
cd / && rm -rf "$kerja"
exit $gagal
