#!/usr/bin/env bash
# Laboratorium Bab 1: Mesin Waktu Pertama Anda.
# Menjalankan semua langkah laboratorium di folder sementara lalu memeriksa hasilnya.
# Pemakaian (Git Bash, Terminal macOS, atau Linux):  bash lab01.sh
set -euo pipefail

kerja=$(mktemp -d)
cd "$kerja"
echo "Folder latihan: $kerja"

git init -q -b main belajar-git
cd belajar-git
git config user.name "Rina Wijaya"
git config user.email "rina@contoh.id"

echo "# Catatan Belajar Git" > catatan.md
echo "Hari 1: mengenal Git." >> catatan.md
git add catatan.md
git commit -q -m "Mulai catatan belajar Git"

echo "Hari 2: tiga area kerja." >> catatan.md
git add catatan.md
git commit -q -m "Tambah catatan hari 2"

echo "ups, isinya tertimpa" > catatan.md
git restore catatan.md

periksa() { if eval "$2"; then echo "[OK   ] $1"; else echo "[GAGAL] $1"; gagal=1; fi; }
gagal=0
periksa "ada dua commit"                       '[ "$(git rev-list --count HEAD)" = 2 ]'
periksa "catatan.md pulih (3 baris)"           '[ "$(wc -l < catatan.md | tr -d " ")" = 3 ]'
periksa "versi lama punya 2 baris"             '[ "$(git show HEAD~1:catatan.md | wc -l | tr -d " ")" = 2 ]'
periksa "working tree bersih"                  '[ -z "$(git status --porcelain)" ]'
git log --oneline
rm -rf "$kerja"
exit $gagal
