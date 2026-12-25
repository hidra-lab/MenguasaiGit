#!/usr/bin/env bash
# Laboratorium Bab 6: branch, fast-forward, 3-way merge, --no-ff, dan konflik.
# Mengulang langkah-langkah inti di folder sementara lalu memeriksa hasilnya.
# Pemakaian (Git Bash, Terminal macOS, atau Linux):  bash lab06.sh
set -euo pipefail
kerja=$(mktemp -d); cd "$kerja"; echo "Folder latihan: $kerja"
git init -q -b main resep; cd resep
git config user.name "Rina Wijaya"; git config user.email "rina@contoh.id"
mkdir resep
printf "# Resep Nusantara\n" > README.md
printf "# Rendang\n\n## Bahan\n- 1,2 kg daging sapi\n- 400 ml santan\n" > resep/rendang.md
git add .; git commit -q -m "Awal proyek resep"

# Fast-forward
git switch -q -c fitur-sambal
printf "# Sambal Matah\n" > resep/sambal-matah.md; git add .; git commit -q -m "Tambah resep sambal matah"
git switch -q main
ff_sebelum=$(git rev-parse HEAD)
git merge -q fitur-sambal
ff_ok=$([ "$(git rev-parse HEAD)" = "$(git rev-parse fitur-sambal)" ] && echo 1 || echo 0)
git branch -q -d fitur-sambal

# 3-way merge
git switch -q -c fitur-pempek
printf "# Pempek\n" > resep/pempek.md; git add .; git commit -q -m "Tambah resep pempek"
git switch -q main
printf "\n## Daftar resep\n" >> README.md; git commit -q -am "Tambah bagian daftar resep di README"
git merge -q --no-edit fitur-pempek
induk_3w=$(git log -1 --format=%p | wc -w | tr -d " ")
git branch -q -d fitur-pempek

# --no-ff
git switch -q -c fitur-gudeg
printf "# Gudeg\n" > resep/gudeg.md; git add .; git commit -q -m "Tambah kerangka resep gudeg"
git switch -q main
git merge -q --no-ff -m "Gabungkan fitur-gudeg" fitur-gudeg
induk_noff=$(git log -1 --format=%p | wc -w | tr -d " ")
git branch -q -d fitur-gudeg

# Konflik
git switch -q -c fitur-takaran
sed "s/1,2 kg daging sapi/1,5 kg daging sapi/" resep/rendang.md > x && mv x resep/rendang.md
git commit -q -am "Naikkan takaran daging menjadi 1,5 kg"
git switch -q main
sed "s/1,2 kg daging sapi/1 kg daging sapi has dalam/" resep/rendang.md > x && mv x resep/rendang.md
git commit -q -am "Pakai daging has dalam untuk rendang"
if git merge -q fitur-takaran >/dev/null 2>&1; then konflik=0; else konflik=1; fi
penanda=$(grep -c "<<<<<<<" resep/rendang.md || true)
git merge --abort
abort_ok=$([ -z "$(git status --porcelain)" ] && echo 1 || echo 0)
git merge -q fitur-takaran >/dev/null 2>&1 || true
printf "# Rendang\n\n## Bahan\n- 1,5 kg daging sapi has dalam\n- 400 ml santan\n" > resep/rendang.md
git add resep/rendang.md; git commit -q --no-edit
git branch -q -d fitur-takaran

gagal=0
periksa() { if eval "$2"; then echo "[OK   ] $1"; else echo "[GAGAL] $1"; gagal=1; fi; }
periksa "merge fitur-sambal adalah fast-forward"     '[ "$ff_ok" = 1 ]'
periksa "merge fitur-pempek membuat merge commit"    '[ "$induk_3w" = 2 ]'
periksa "--no-ff tetap membuat merge commit"          '[ "$induk_noff" = 2 ]'
periksa "merge fitur-takaran menimbulkan konflik"    '[ "$konflik" = 1 ] && [ "$penanda" = 1 ]'
periksa "merge --abort mengembalikan keadaan bersih"  '[ "$abort_ok" = 1 ]'
periksa "hasil penyelesaian: 1,5 kg has dalam"        'grep -q "1,5 kg daging sapi has dalam" resep/rendang.md'
periksa "tidak ada penanda konflik tersisa"           '! grep -q "^<<<<<<<\|^=======\|^>>>>>>>" resep/rendang.md'
periksa "hanya branch main yang tersisa"              '[ "$(git branch --format="%(refname:short)")" = main ]'
periksa "working tree bersih"                         '[ -z "$(git status --porcelain)" ]'
git log --oneline --graph -9
cd / && rm -rf "$kerja"
exit $gagal
