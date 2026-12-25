#!/usr/bin/env bash
# Laboratorium Bab 5 (Bagian B): dua "laptop" berbagi satu remote.
# Remote berupa repository bare di folder sementara, sehingga skrip ini tidak butuh akun GitHub.
# Pemakaian (Git Bash, Terminal macOS, atau Linux):  bash lab05.sh
set -euo pipefail
kerja=$(mktemp -d); cd "$kerja"; echo "Folder latihan: $kerja"
export GIT_AUTHOR_NAME="Rina Wijaya" GIT_AUTHOR_EMAIL="rina@contoh.id"
export GIT_COMMITTER_NAME="Rina Wijaya" GIT_COMMITTER_EMAIL="rina@contoh.id"

git init -q --bare -b main server/resep-nusantara.git

# Laptop rumah: repository lokal yang sudah berisi commit
git init -q -b main rumah; cd rumah; git config pull.rebase false
printf "# Resep Nusantara\n" > README.md; mkdir resep; printf "# Rendang\n" > resep/rendang.md
git add .; git commit -q -m "Awal proyek resep"
git remote add origin "$kerja/server/resep-nusantara.git"
git push -q -u origin main
cd ..

# Laptop kantor: clone, commit, push
git clone -q server/resep-nusantara.git kantor; cd kantor; git config pull.rebase false
printf "# Gado-gado\n\n## Bahan\n- kangkung, tauge, kentang\n" > resep/gado-gado.md
git add .; git commit -q -m "Tambah resep gado-gado"; git push -q
cd ../rumah

# fetch: melihat dulu
git fetch -q
behind=$(git rev-list --count main..origin/main)
git pull -q

# commit di kedua laptop -> push ditolak -> pull (merge) -> push
cd ../kantor; git pull -q; echo "- bumbu kacang" >> resep/gado-gado.md; git commit -q -am "Tambah bumbu kacang pada gado-gado"; git push -q
cd ../rumah; echo "Resep dikumpulkan sejak 2026." >> README.md; git commit -q -am "Tambah keterangan tahun di README"
if git push -q 2>/dev/null; then ditolak=0; else ditolak=1; fi
git pull -q --no-edit
git push -q
cd ../kantor; git pull -q

gagal=0
periksa() { if eval "$2"; then echo "[OK   ] $1"; else echo "[GAGAL] $1"; gagal=1; fi; }
cd ../rumah
periksa "origin menunjuk ke repository server"      'git remote get-url origin | grep -q "server/resep-nusantara.git"'
periksa "main melacak origin/main (upstream)"       '[ "$(git rev-parse --abbrev-ref main@{upstream})" = origin/main ]'
periksa "setelah fetch, rumah tertinggal 1 commit"  '[ "$behind" = 1 ]'
periksa "push tanpa pull lebih dulu ditolak"        '[ "$ditolak" = 1 ]'
periksa "pull membuat merge commit (dua induk)"     '[ "$(git log -1 --format=%p | wc -w | tr -d " ")" = 2 ]'
periksa "rumah dan server sama persis"              '[ "$(git rev-parse main)" = "$(git rev-parse origin/main)" ]'
periksa "kantor dan rumah sama persis"              '[ "$(git rev-parse main)" = "$(git -C ../kantor rev-parse main)" ]'
git log --oneline --graph -5
cd / && rm -rf "$kerja"
exit $gagal
