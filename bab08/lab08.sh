#!/usr/bin/env bash
# Laboratorium Bab 8 (Bagian B): fork, upstream, tiga cara menggabung PR, tag, dan sinkronisasi fork.
# Semua "server" berupa repository bare di folder sementara; tidak butuh akun GitHub.
# Pemakaian (Git Bash, Terminal macOS, atau Linux):  bash lab08.sh
set -euo pipefail
kerja=$(mktemp -d); cd "$kerja"; echo "Folder latihan: $kerja"
id() { git config user.name "$1"; git config user.email "$2"; git config pull.rebase false; }

# Repository asli milik Rina
git init -q -b main rina; cd rina; id "Rina Wijaya" "rina@contoh.id"
mkdir resep; printf "# Resep Nusantara\n" > README.md; printf "# Rendang\n" > resep/rendang.md
git add .; git commit -q -m "Awal proyek resep"
git init -q --bare -b main ../asli.git; git remote add origin ../asli.git; git push -q -u origin main
cd ..

# Fork milik Dimas
git clone -q --bare asli.git fork-dimas.git
git clone -q fork-dimas.git dimas; cd dimas; id "Dimas Wijaya" "dimas@contoh.id"
git remote add upstream ../asli.git
git switch -q -c feat/resep-papeda
printf "# Papeda\n" > resep/papeda.md; git add .; git commit -q -m "feat(resep): tambah resep papeda"
printf "\n## Pelengkap\n" >> resep/papeda.md; git commit -q -am "feat(resep): tambah pelengkap papeda"
git push -q -u origin feat/resep-papeda
git switch -q main; git switch -q -c feat/resep-coto
printf "# Coto Makassar\n" > resep/coto.md; git add .; git commit -q -m "feat(resep): mulai resep coto makassar"
echo "- jeroan" >> resep/coto.md; git commit -q -am "wip"
echo "- kacang" >> resep/coto.md; git commit -q -am "perbaiki typo"
git push -q -u origin feat/resep-coto
git switch -q main; git switch -q -c docs/panduan-kontribusi
printf "# Panduan Kontribusi\n" > KONTRIBUSI.md; git add .; git commit -q -m "docs: tambah panduan kontribusi"
echo "1. Fork repository ini." >> KONTRIBUSI.md; git commit -q -am "docs: lengkapi langkah kontribusi"
git push -q -u origin docs/panduan-kontribusi
cd ../rina

# Rina menggabungkan tiga PR dengan tiga cara
git remote add dimas ../fork-dimas.git; git fetch -q dimas
git merge -q --no-ff -m "Merge pull request #1 from dimas/feat/resep-papeda" dimas/feat/resep-papeda
induk_pr1=$(git log -1 --format=%p | wc -w | tr -d " ")
git merge -q --squash dimas/feat/resep-coto >/dev/null 2>&1; git commit -q -m "feat(resep): tambah resep coto makassar (#2)"
git switch -q --no-track -c pr-3 dimas/docs/panduan-kontribusi; git rebase -q main
git switch -q main; git merge -q --ff-only pr-3; git branch -q -d pr-3
git push -q
git tag -a v1.0.0 -m "Rilis pertama"; git push -q origin v1.0.0
cd ../dimas

# Dimas menyinkronkan fork
git switch -q main; git fetch -q upstream --tags; git merge -q upstream/main; git push -q origin main

gagal=0
periksa() { if eval "$2"; then echo "[OK   ] $1"; else echo "[GAGAL] $1"; gagal=1; fi; }
cd ../rina
periksa "fork punya remote origin dan upstream"          '[ "$(git -C ../dimas remote | sort | tr "\n" " ")" = "origin upstream " ]'
periksa "PR #1 digabung dengan merge commit"              '[ "$induk_pr1" = 2 ]'
periksa "PR #2 dipadatkan jadi satu commit (squash)"      '! git log --format=%s | grep -qx "wip" && git log --format=%s | grep -qx "feat(resep): tambah resep coto makassar (#2)"'
periksa "PR #3 ditempel lurus (rebase), commit baru"      '[ "$(git log -1 --format=%s)" = "docs: lengkapi langkah kontribusi" ] && [ "$(git rev-parse HEAD)" != "$(git rev-parse dimas/docs/panduan-kontribusi)" ]'
periksa "pesan PR mengikuti Conventional Commits"        'git log --format=%s -3 | grep -Eq "^(feat|docs)(\(.+\))?: "'
periksa "tag v1.0.0 beranotasi dan ada di remote"        '[ "$(git cat-file -t v1.0.0)" = tag ] && git ls-remote --tags origin | grep -q v1.0.0'
periksa "fork sudah sama dengan repository asli"         '[ "$(git -C ../dimas rev-parse origin/main)" = "$(git rev-parse main)" ]'
git log --oneline --graph -7
cd / && rm -rf "$kerja"
exit $gagal
