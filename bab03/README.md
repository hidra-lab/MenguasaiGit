# Bab 3 — Laboratorium: Proyek resep-nusantara

```bash
cd ~
mkdir resep-nusantara && cd resep-nusantara
git init
printf "# Resep Nusantara\n\nKumpulan resep masakan daerah.\n" > README.md
git status
git add README.md
git commit -m "Tambah README proyek resep"

printf "# Rendang\n\n## Bahan\n- 1 kg daging sapi\n" > rendang.md
printf "# Soto Betawi\n" > soto.md
echo "Dikelola oleh Rina." >> README.md
git status --short
git add README.md rendang.md
echo "- 400 ml santan" >> rendang.md
git status --short            # rendang.md: AM
git add rendang.md
git commit -m "Tambah resep rendang dan nama pengelola"

echo "- 3 lembar daun jeruk" >> rendang.md
echo "Kontribusi terbuka." >> README.md
git commit -a -m "Lengkapi bahan rendang"   # jebakan: README.md ikut

git add .
git commit -m "Tambah kerangka resep soto Betawi"

printf "\n## Bahan\n- 500 g daging sapi\n- 1 liter susu cair\n" >> soto.md
git add soto.md
git commit -m "Tambah bahan soto Betawi" -m "Kuah memakai susu cair, bukan santan, sesuai resep keluarga."

echo "ide resep rahasia" > draf.txt
git add draf.txt
git restore --staged draf.txt
rm draf.txt
git log --oneline
```

Periksa hasil Anda:

```bash
bash lab03.sh
```
