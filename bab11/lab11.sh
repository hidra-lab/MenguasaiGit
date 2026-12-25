#!/usr/bin/env bash
# Laboratorium Bab 11: hooks, submodule, worktree, shallow/partial clone, sparse checkout, LFS, signing, alias.
# Bagian yang butuh alat tambahan (git-lfs, ssh-keygen) dilewati bila alat itu tidak terpasang.
# Pemakaian (Git Bash, Terminal macOS, atau Linux):  bash lab11.sh
set -euo pipefail
kerja=$(mktemp -d); cd "$kerja"; echo "Folder latihan: $kerja"
export GIT_CONFIG_GLOBAL="$kerja/gitconfig"; : > "$GIT_CONFIG_GLOBAL"
git config --global user.name "Rina Wijaya"; git config --global user.email "rina@contoh.id"
git config --global init.defaultBranch main; git config --global protocol.file.allow always
gagal=0
periksa() { if eval "$2"; then echo "[OK   ] $1"; else echo "[GAGAL] $1"; gagal=1; fi; }
lewati() { echo "[LEWAT] $1"; }

git init -q resep; cd resep; mkdir resep .githooks; echo "# Rendang" > resep/rendang.md
cat > .githooks/pre-commit <<'H'
#!/bin/sh
if git diff --cached -U0 -- . ':!.githooks' | grep -q "^+.*TODO"; then echo "pre-commit: masih ada TODO"; exit 1; fi
H
cat > .githooks/commit-msg <<'H'
#!/bin/sh
head -1 "$1" | grep -Eq '^(feat|fix|docs|style|refactor|test|chore)(\([a-z0-9-]+\))?!?: .+' || { echo "commit-msg: format salah"; exit 1; }
H
chmod +x .githooks/*; git config core.hooksPath .githooks
git add .; git commit -q -m "chore: awal proyek"
echo "TODO foto" >> resep/rendang.md; git add .
periksa "pre-commit menolak TODO"              '! git commit -q -m "docs: foto" >/dev/null 2>&1'
git restore --staged resep/rendang.md; git restore resep/rendang.md
echo "- santan" >> resep/rendang.md; git add .
periksa "commit-msg menolak pesan tanpa format" '! git commit -q -m "tambah santan" >/dev/null 2>&1'
periksa "commit-msg menerima Conventional Commits" 'git commit -q -m "feat(resep): tambah santan" >/dev/null 2>&1'

git init -q --bare ../server.git; git remote add origin ../server.git; git push -q -u origin main
git init -q ../pustaka; (cd ../pustaka && echo "bumbu" > bumbu.md && git add . && git commit -q -m "feat: bumbu" && git init -q --bare ../pustaka.git && git remote add origin ../pustaka.git && git push -q -u origin main)
git submodule add -q ../pustaka.git bumbu 2>/dev/null || git submodule add ../pustaka.git bumbu >/dev/null 2>&1
git commit -q -m "chore: tambah submodule bumbu"; git push -q
periksa "submodule tercatat sebagai gitlink (160000)" 'git ls-tree HEAD bumbu | grep -q "^160000 commit"'
git clone -q --recurse-submodules ../server.git ../klon >/dev/null 2>&1
periksa "clone --recurse-submodules mengisi submodule" '[ -f ../klon/bumbu/bumbu.md ]'

git worktree add -q ../hotfix -b fix/cepat >/dev/null 2>&1
(cd ../hotfix && echo "- garam" >> resep/rendang.md && git commit -q -am "fix(resep): tambah garam")
periksa "worktree: dua branch aktif sekaligus"   '[ "$(git worktree list | wc -l | tr -d " ")" = 2 ]'
git merge -q --ff-only fix/cepat; git worktree remove ../hotfix; git branch -q -d fix/cepat; git push -q
periksa "commit dari worktree masuk ke main"     'grep -q garam resep/rendang.md'

git -C ../server.git config uploadpack.allowFilter true
git clone -q --depth 1 "file://$kerja/server.git" ../dangkal
periksa "shallow clone hanya 1 commit"           '[ "$(git -C ../dangkal rev-list --count HEAD)" = 1 ]'
git clone -q --filter=blob:none "file://$kerja/server.git" ../ringan
periksa "partial clone mencatat filter blob:none" '[ "$(git -C ../ringan config remote.origin.partialclonefilter)" = blob:none ]'
git -C ../ringan sparse-checkout set resep
periksa "sparse checkout menyembunyikan .githooks" '[ ! -e ../ringan/.githooks ] && [ -d ../ringan/resep ]'

if command -v git-lfs >/dev/null 2>&1; then
  git init -q ../aset; (cd ../aset && git lfs install --local >/dev/null && git lfs track "*.psd" >/dev/null \
    && head -c 200000 /dev/urandom > sampul.psd && git add .gitattributes sampul.psd && git commit -q -m "feat: sampul")
  periksa "LFS menyimpan penunjuk, bukan isi berkas" 'git -C ../aset show HEAD:sampul.psd | grep -q "^oid sha256:"'
else lewati "git-lfs belum terpasang (lihat 11.5)"; fi

if command -v ssh-keygen >/dev/null 2>&1; then
  ssh-keygen -q -t ed25519 -N "" -C rina@contoh.id -f "$kerja/kunci" >/dev/null
  git config gpg.format ssh; git config user.signingkey "$kerja/kunci.pub"
  echo "rina@contoh.id $(cat "$kerja/kunci.pub")" > "$kerja/allowed"; git config gpg.ssh.allowedSignersFile "$kerja/allowed"
  echo "diuji" >> README.md; git add README.md; git commit -q -S -m "docs: catatan uji"
  periksa "commit bertanda tangan terverifikasi (G)" '[ "$(git log -1 --format=%G?)" = G ]'
else lewati "ssh-keygen tidak tersedia"; fi

git config --global alias.lg "log --oneline --graph --decorate"
periksa "alias git lg bekerja"                    'git lg -1 >/dev/null'
git log --oneline -4
cd / && rm -rf "$kerja"
exit $gagal
