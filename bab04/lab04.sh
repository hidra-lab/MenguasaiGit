#!/usr/bin/env bash
# Laboratorium Bab 4: memeriksa perubahan dan riwayat di proyek "resep-nusantara".
# Membangun ulang hasil Bab 3, mengulang langkah Bab 4 di folder sementara, lalu memeriksa hasilnya.
# Pemakaian (Git Bash, Terminal macOS, atau Linux):  bash lab04.sh
set -euo pipefail
kerja=$(mktemp -d); cd "$kerja"; echo "Folder latihan: $kerja"
git init -q -b main resep-nusantara; cd resep-nusantara
git config user.name "Rina Wijaya"; git config user.email "rina@contoh.id"

# --- Hasil Bab 3 (lima commit) ---
printf "# Resep Nusantara\n\nKumpulan resep masakan daerah.\n" > README.md
git add README.md; git commit -q -m "Tambah README proyek resep"
printf "# Rendang\n\n## Bahan\n- 1 kg daging sapi\n- 400 ml santan\n" > rendang.md
echo "Dikelola oleh Rina." >> README.md
git add .; git commit -q -m "Tambah resep rendang dan nama pengelola"
echo "- 3 lembar daun jeruk" >> rendang.md; echo "Kontribusi terbuka." >> README.md
git commit -q -a -m "Lengkapi bahan rendang"
printf "# Soto Betawi\n" > soto.md; git add .; git commit -q -m "Tambah kerangka resep soto Betawi"
printf "\n## Bahan\n- 500 g daging sapi\n- 1 liter susu cair\n" >> soto.md
git commit -q -a -m "Tambah bahan soto Betawi" -m "Kuah memakai susu cair, bukan santan, sesuai resep keluarga."

# --- Bab 4 ---
sed "s/1 kg daging sapi/1,2 kg daging sapi/" rendang.md > rendang.tmp && mv rendang.tmp rendang.md
printf "\n## Cara memasak\n1. Tumis bumbu halus hingga harum.\n" >> rendang.md
git add rendang.md
git commit -q -m "Ubah takaran daging dan tambah cara memasak rendang"

echo "API_KEY=rahasia-123" > .env
echo "catatan" > catatan-pribadi.txt
mkdir -p build && echo "pdf" > build/resep.pdf
echo "log" > debug.log
printf "# Rahasia dan berkas lokal\n.env\ncatatan-pribadi.txt\n\n# Hasil build dan log\nbuild/\n*.log\n" > .gitignore
git add .gitignore; git commit -q -m "Tambah .gitignore untuk rahasia, build, dan log"

echo "warna_tema=gelap" > pengaturan.local
git add pengaturan.local; git commit -q -m "Tambah pengaturan lokal"
echo "pengaturan.local" >> .gitignore
git rm -q --cached pengaturan.local; git add .gitignore
git commit -q -m "Berhenti memantau pengaturan.local"

mkdir resep; git mv rendang.md resep/rendang.md; git mv soto.md resep/
git commit -q -m "Pindahkan resep ke folder resep/"
echo "draf lama" > resep/draf.md; git add resep/draf.md; git commit -q -m "Tambah draf"
git rm -q resep/draf.md; git commit -q -m "Hapus draf yang tidak dipakai"

gagal=0
periksa() { if eval "$2"; then echo "[OK   ] $1"; else echo "[GAGAL] $1"; gagal=1; fi; }
periksa "ada dua belas commit"                    '[ "$(git rev-list --count HEAD)" = 12 ]'
periksa "takaran daging berubah menjadi 1,2 kg"   'git show HEAD:resep/rendang.md | grep -q "1,2 kg"'
periksa ".env diabaikan dan tidak terpantau"      'git check-ignore -q .env && [ -z "$(git ls-files .env)" ]'
periksa "*.log dan build/ diabaikan"              'git check-ignore -q debug.log && git check-ignore -q build/resep.pdf'
periksa "pengaturan.local tidak lagi terpantau"   '[ -z "$(git ls-files pengaturan.local)" ] && [ -f pengaturan.local ]'
periksa "riwayat rendang tersambung (--follow)"   '[ "$(git log --oneline --follow -- resep/rendang.md | wc -l | tr -d " ")" = 4 ]'
periksa "draf.md sudah dihapus dari repository"   '[ ! -e resep/draf.md ] && [ -z "$(git ls-files resep/draf.md)" ]'
periksa "working tree bersih"                     '[ -z "$(git status --porcelain)" ]'
git log --oneline -5
cd / && rm -rf "$kerja"
exit $gagal
