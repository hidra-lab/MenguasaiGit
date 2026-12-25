#!/usr/bin/env bash
# Laboratorium Bab 12 "Klinik Git": mereproduksi beberapa kasus troubleshooting lalu memeriksa penyelesaiannya.
# Pemakaian (Git Bash, Terminal macOS, atau Linux):  bash lab12.sh
set -uo pipefail
kerja=$(mktemp -d); cd "$kerja"; echo "Folder latihan: $kerja"
export GIT_CONFIG_GLOBAL="$kerja/gitconfig"; : > "$GIT_CONFIG_GLOBAL"
git config --global init.defaultBranch main; git config --global pull.rebase false
gagal=0
periksa() { if eval "$2"; then echo "[OK   ] $1"; else echo "[GAGAL] $1"; gagal=1; fi; }
id() { git config user.name "Rina Wijaya"; git config user.email "rina@contoh.id"; }

mkdir bukan-repo; out=$(cd bukan-repo && git status 2>&1)
periksa "Kasus 3: not a git repository terdeteksi"   'printf "%s" "$out" | grep -q "not a git repository"'

git init -q k2; cd k2; echo a > a; git add a
out=$(HOME="$kerja/kosong" GIT_CONFIG_GLOBAL=/dev/null git -c user.useConfigOnly=true commit -q -m "feat: a" 2>&1); id
periksa "Kasus 2: identitas kosong ditolak, lalu diperbaiki" '[ -n "$out" ] && git commit -q -m "feat: a" && [ "$(git log -1 --format=%an)" = "Rina Wijaya" ]'
cd ..

git init -q --bare s6.git; git init -q k6; cd k6; id; git remote add origin ../s6.git
out=$(git push -u origin main 2>&1)
echo x > x; git add x; git commit -q -m "feat: x"
periksa "Kasus 6: src refspec, lalu push setelah commit" 'printf "%s" "$out" | grep -q "src refspec main does not match" && git push -q -u origin main'
cd ..

git init -q --bare s8.git; git clone -q s8.git t8 2>/dev/null; (cd t8 && id && echo "# Proyek" > README.md && git add . && git commit -q -m "Initial commit" && git push -q origin HEAD:main)
git init -q k8; cd k8; id; echo "<h1>Halo</h1>" > index.html; git add .; git commit -q -m "feat: awal"; git remote add origin ../s8.git
out=$(git pull origin main 2>&1)
periksa "Kasus 8: unrelated histories, lalu --allow-unrelated-histories" 'printf "%s" "$out" | grep -q "unrelated histories" && git pull -q --no-edit origin main --allow-unrelated-histories && [ -f README.md ]'
git push -q -u origin main
out=$(git remote add origin ../s8.git 2>&1)
periksa "Kasus 22: remote origin already exists"     'printf "%s" "$out" | grep -q "already exists"'
git switch -q -c docs/x; echo y > y; git add y; git commit -q -m "docs: y"
out=$(git push 2>&1)
periksa "Kasus 23: no upstream, lalu push -u"        'printf "%s" "$out" | grep -q "no upstream branch" && git push -q -u origin docs/x'
git switch -q main
git checkout -q HEAD~1 2>/dev/null; echo u > u; git add u; git commit -q -m "test: u"; lepas=$(git rev-parse HEAD); git switch -q main 2>/dev/null
git branch selamat "$lepas"
periksa "Kasus 13: commit di detached HEAD diselamatkan" '[ "$(git rev-parse selamat)" = "$lepas" ]'
echo k > k; git add k; git commit -q -m "feat: kontak"; git branch feat/kontak; git reset -q --hard HEAD~1
periksa "Kasus 14: commit dipindah ke branch yang benar" '[ ! -f k ] && git cat-file -e feat/kontak:k'
h=$(git rev-parse feat/kontak); git branch -q -D feat/kontak; git branch feat/kontak "$h"
periksa "Kasus 15: branch terhapus dipulihkan"       '[ "$(git rev-parse feat/kontak)" = "$h" ]'
echo "DB_PASSWORD=rahasia" > .env; git add .env; git commit -q -m "feat: config"
git rm -q --cached .env; echo ".env" >> .gitignore; git add .gitignore; git commit -q --amend --no-edit
periksa "Kasus 18: .env keluar dari commit (belum push)" '[ -z "$(git log --all --format=%h -- .env)" ] && [ -f .env ]'
touch .git/index.lock; out=$(git add .gitignore 2>&1); rm -f .git/index.lock
periksa "Kasus 20: index.lock terdeteksi lalu dihapus" 'printf "%s" "$out" | grep -q "index.lock" && git add .gitignore'
cd ..

git clone -q s8.git a; git clone -q s8.git b
(cd a && id && echo a > a.txt && git add . && git commit -q -m "feat: a" && git push -q)
cd b; id; echo b > b.txt; git add .; git commit -q -m "feat: b"
git config --global --unset pull.rebase; out=$(git pull 2>&1); git config pull.rebase true
periksa "Kasus 9: divergent branches, lalu pull.rebase" 'printf "%s" "$out" | grep -qi "divergent" && git pull -q && [ -z "$(git rev-list --merges HEAD~2..HEAD)" ]'
cd ..

echo "--- Kasus lain (1, 4, 5, 7, 10–12, 16, 17, 19, 21, 24, 25) dipraktikkan di buku."
cd / && rm -rf "$kerja"
exit $gagal
