# Bab 4 — Laboratorium: Memeriksa Perubahan dan Riwayat

Lanjutan repository `resep-nusantara` dari Bab 3.

```bash
cd ~/resep-nusantara
git log --oneline                 # lima commit dari Bab 3

# Langkah 1–3: diff sebelum dan sesudah git add
sed -i "s/1 kg daging sapi/1,2 kg daging sapi/" rendang.md   # macOS: sed -i "" ...
printf "\n## Cara memasak\n1. Tumis bumbu halus hingga harum.\n" >> rendang.md
git diff
git add rendang.md
git diff                          # kosong
git diff --staged
git diff --staged --stat
git diff --staged --word-diff
git commit -m "Ubah takaran daging dan tambah cara memasak rendang"

# Langkah 4: membandingkan dua commit
git diff HEAD~1 HEAD --stat
git diff HEAD~4 HEAD -- soto.md

# Langkah 5–6: menyaring riwayat dan mengintip masa lalu
git log --oneline --graph
git log -n 2
git log --oneline --grep="soto"
git log --oneline -- README.md
git log --oneline --since="2026-12-21 00:00"   # ganti dengan tanggal Anda
git log --pretty=format:"%h %ad %an %s" --date=short
git show --stat HEAD~2
git show HEAD~4:rendang.md

# Langkah 7: .gitignore
echo "API_KEY=rahasia-123" > .env
echo "catatan" > catatan-pribadi.txt
mkdir -p build && echo "pdf" > build/resep.pdf
echo "log" > debug.log
git status --short
printf "# Rahasia dan berkas lokal\n.env\ncatatan-pribadi.txt\n\n# Hasil build dan log\nbuild/\n*.log\n" > .gitignore
git status --short
git check-ignore -v .env build/resep.pdf debug.log
git add .gitignore
git commit -m "Tambah .gitignore untuk rahasia, build, dan log"
git status --ignored --short

# Langkah 8: berkas yang terlanjur dipantau (Kasus 17)
echo "warna_tema=gelap" > pengaturan.local
git add pengaturan.local
git commit -q -m "Tambah pengaturan lokal"
echo "pengaturan.local" >> .gitignore
git rm --cached pengaturan.local
git add .gitignore
git commit -m "Berhenti memantau pengaturan.local"

# Langkah 9–10: mv, rm, dan --follow
mkdir resep
git mv rendang.md resep/rendang.md
git mv soto.md resep/
git commit -m "Pindahkan resep ke folder resep/"
echo "draf lama" > resep/draf.md
git add resep/draf.md
git commit -q -m "Tambah draf"
git rm resep/draf.md
git commit -m "Hapus draf yang tidak dipakai"
git log --oneline -- resep/rendang.md
git log --oneline --follow -- resep/rendang.md
```

Periksa hasil Anda:

```bash
bash lab04.sh
```
