#!/usr/bin/env bash
# Laboratorium Bab 9: rebase, interactive rebase, autosquash, cherry-pick, reflog, bisect, dan blame.
# Editor rebase diganti skrip (GIT_SEQUENCE_EDITOR) agar bisa berjalan otomatis.
# Pemakaian (Git Bash, Terminal macOS, atau Linux):  bash lab09.sh
set -euo pipefail
kerja=$(mktemp -d); cd "$kerja"; echo "Folder latihan: $kerja"
git init -q -b main resep; cd resep
git config user.name "Rina Wijaya"; git config user.email "rina@contoh.id"
mkdir resep
printf "# Rendang\n\n## Bahan\n- 400 ml santan\n" > resep/rendang.md
printf "# Klepon\n\n## Bahan\n- 100 g gula merah\n" > resep/klepon.md
git add .; git commit -q -m "Awal proyek resep"
git tag -a v1.0.0 -m "Rilis pertama"

# Branch fitur yang tertinggal
git switch -q -c fitur-rawon
printf "# Rawon\n\n## Bahan\n- 500 g daging sandung lamur\n- 5 butir kluwek\n" > resep/rawon.md; git add .; git commit -q -m "Tambah bahan rawon"
git switch -q main; echo "Kontribusi terbuka." > README.md; git add .; git commit -q -m "Tambah README"
git switch -q fitur-rawon
git rebase -q main
linear=$([ "$(git rev-list --merges main..fitur-rawon | wc -l | tr -d " ")" = 0 ] && git merge-base --is-ancestor main fitur-rawon && echo 1 || echo 0)

# Interactive rebase: fixup commit "typo"
printf "\n## Cara memasak\n1. Rebus dagig hingga empuk.\n" >> resep/rawon.md; git commit -q -am "Tambah cara memasak rawon"
sed "s/dagig/daging/" resep/rawon.md > x && mv x resep/rawon.md; git commit -q -am "typo"
echo "2. Tumis bumbu halus bersama kluwek." >> resep/rawon.md; git commit -q -am "Tambah langkah kedua rawon"
GIT_SEQUENCE_EDITOR='sed -i.bak "2s/^pick/fixup/"' git rebase -q -i HEAD~3

# Autosquash
sed "s/sandung lamur/sandung lamur, potong dadu/" resep/rawon.md > x && mv x resep/rawon.md
git commit -q -a --fixup ":/Tambah bahan rawon"
GIT_SEQUENCE_EDITOR=true git rebase -q -i --autosquash main
git switch -q main; git merge -q --ff-only fitur-rawon; git branch -q -d fitur-rawon

# Cherry-pick ke branch rilis
sed "s/100 g/150 g/" resep/klepon.md > x && mv x resep/klepon.md; git commit -q -am "fix(resep): perbaiki takaran gula merah klepon"
git switch -q -c rilis-1.0 v1.0.0; git cherry-pick -x main >/dev/null
cp_hash=$(git rev-parse HEAD)
git switch -q main

# Reflog: branch terhapus lalu dipulihkan
git branch -q -D rilis-1.0
git branch rilis-1.0 "$(git reflog --format=%H --grep-reflog=cherry-pick -1)"

# Bisect
for r in a b c d e f g h; do echo "$r" >> catatan.txt; git add catatan.txt
  [ "$r" = e ] && sed "s/400 ml/40 ml/" resep/rendang.md > x && mv x resep/rendang.md && git add resep/rendang.md
  git commit -q -m "Catatan $r"; done
git bisect start HEAD v1.0.0 >/dev/null
hasil=$(git bisect run grep -q "400 ml santan" resep/rendang.md 2>&1 || true)
pelaku=$(printf "%s\n" "$hasil" | sed -n "s/^\([0-9a-f]*\) is the first 'bad' commit$/\1/p")
git bisect reset >/dev/null 2>&1

gagal=0
periksa() { if eval "$2"; then echo "[OK   ] $1"; else echo "[GAGAL] $1"; gagal=1; fi; }
periksa "rebase membuat riwayat fitur lurus di atas main" '[ "$linear" = 1 ]'
periksa "commit \"typo\" sudah dilebur (fixup)"           '! git log --format=%s | grep -qx typo'
periksa "commit fixup! sudah dilebur (autosquash)"       '! git log --format=%s | grep -q "^fixup!"'
periksa "isi akhir rawon benar"                           'grep -q "potong dadu" resep/rawon.md && grep -q "Rebus daging" resep/rawon.md'
periksa "riwayat main tanpa merge commit"                 '[ -z "$(git rev-list --merges main)" ]'
periksa "cherry-pick -x mencatat asal commit"             'git log -1 --format=%b "$cp_hash" | grep -q "cherry picked from commit"'
periksa "reflog memulihkan branch rilis-1.0"              '[ "$(git rev-parse rilis-1.0)" = "$cp_hash" ]'
periksa "bisect menemukan commit penyebab"                '[ "$(git log -1 --format=%s "$pelaku")" = "Catatan e" ]'
periksa "blame menunjuk commit yang sama"                 '[ "$(git blame -L 4,4 --porcelain resep/rendang.md | head -1 | cut -c1-40)" = "$(git rev-parse "$pelaku")" ]'
git log --oneline -5
cd / && rm -rf "$kerja"
exit $gagal
