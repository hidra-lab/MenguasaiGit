#!/usr/bin/env bash
# Laboratorium Bab 10: menelusuri objek Git (blob, tree, commit, tag), referensi, packfile, dan SHA-256.
# Pemakaian (Git Bash, Terminal macOS, atau Linux):  bash lab10.sh
set -euo pipefail
kerja=$(mktemp -d); cd "$kerja"; echo "Folder latihan: $kerja"
git init -q -b main objek-git; cd objek-git
git config user.name "Rina Wijaya"; git config user.email "rina@contoh.id"
blob=$(echo "Rendang" | git hash-object -w --stdin)
manual=$(printf "blob 8\0Rendang\n" | (sha1sum 2>/dev/null || shasum) | cut -c1-40)
mkdir resep; echo "Rendang" > resep/rendang.md; echo "Rendang" > salinan.md; printf "# Resep\n" > README.md
git add .; git commit -q -m "Awal"
jumlah1=$(git count-objects | cut -d" " -f1)
echo "Rendang Padang" > resep/rendang.md; git commit -q -am "Ubah judul rendang"
git tag -a v1 -m "Versi 1"; git tag v1-ringan
git switch -q --detach HEAD~1; head_lepas=$(cat .git/HEAD); git switch -q main
git gc -q

gagal=0
periksa() { if eval "$2"; then echo "[OK   ] $1"; else echo "[GAGAL] $1"; gagal=1; fi; }
periksa "hash blob = SHA-1 dari \"blob 8\\0Rendang\\n\""   '[ "$blob" = "$manual" ]'
periksa "isi sama disimpan sekali (5 objek, bukan 6)"   '[ "$jumlah1" = 5 ]'
periksa "commit menunjuk tree dan parent"              'git cat-file -p HEAD | grep -q "^tree " && git cat-file -p HEAD | grep -q "^parent "'
periksa "tree akar memuat subtree resep"               'git cat-file -p "HEAD^{tree}" | grep -q "tree .*	resep$"'
periksa "README.md tidak berubah: blob sama"           '[ "$(git rev-parse HEAD:README.md)" = "$(git rev-parse HEAD~1:README.md)" ]'
periksa "HEAD adalah referensi simbolik ke main"       '[ "$(git symbolic-ref HEAD)" = refs/heads/main ]'
periksa "detached HEAD berisi hash langsung"           '[ "$head_lepas" = "$(git rev-parse HEAD~1)" ]'
periksa "tag beranotasi = objek tag; ringan = commit"  '[ "$(git cat-file -t v1)" = tag ] && [ "$(git cat-file -t v1-ringan)" = commit ]'
periksa "gc memadatkan objek ke packfile"              '[ "$(git count-objects -v | sed -n "s/^count: //p")" = 0 ] && ls .git/objects/pack/*.pack >/dev/null'
periksa "fsck: repository utuh"                         'git fsck --full >/dev/null 2>&1'
cd ..; git init -q --object-format=sha256 -b main objek-sha256 2>/dev/null && cd objek-sha256 \
  && git config user.name "Rina Wijaya" && git config user.email "rina@contoh.id" && echo x > x && git add x && git commit -q -m x \
  && periksa "repository SHA-256: hash 64 karakter"       '[ "$(git rev-parse HEAD | tr -d "\n" | wc -c | tr -d " ")" = 64 ]'
cd / && rm -rf "$kerja"
exit $gagal
