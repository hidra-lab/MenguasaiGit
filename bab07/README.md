# Bab 7 — Laboratorium: Membatalkan Perubahan

Lanjutan repository `resep-nusantara` dari Bab 6. Ganti `ad94e06` dengan *hash* commit gudeg di komputer Anda
(`git log --oneline -- resep/gudeg.md`).

```bash
cd ~/resep-nusantara

# 1. Buang edit yang belum di-add
echo "- 1 kg garam (salah ketik!)" >> resep/rendang.md
git diff
git restore resep/rendang.md

# 2. Batalkan git add
echo "- 2 butir telur" >> resep/soto.md
git add resep/soto.md
git restore --staged resep/soto.md
git restore resep/soto.md

# 3–4. amend
printf "# Klepon\n\n## Bahan\n- 250 g tepung ketan\n- 100 g gula merah\n" > resep/klepon.md
git add resep/klepon.md
git commit -m "Tamabh resp klepon"
git commit --amend -m "Tambah resep klepon"
echo "- Klepon" >> README.md
git add README.md
git commit --amend --no-edit

# 5. reset --soft: tiga commit jadi satu
printf "# Es Cendol\n" > resep/es-cendol.md
git add resep/es-cendol.md
git commit -q -m "Mulai resep es cendol"
echo "- cendol hijau" >> resep/es-cendol.md
git commit -qam "tambah cendol"
echo "- santan dan gula merah cair" >> resep/es-cendol.md
git commit -qam "tambah kuah"
git reset --soft HEAD~3
git commit -m "Tambah resep es cendol"

# 6. reset (mixed): pecah satu commit jadi dua
echo "- 1 sdm kecap manis" >> resep/sambal-matah.md
echo "- tetesan jeruk nipis" >> resep/pempek.md
git commit -qam "Perbarui resep"
git reset HEAD~1
git add resep/sambal-matah.md && git commit -q -m "Tambah kecap manis pada sambal matah"
git add resep/pempek.md && git commit -q -m "Tambah jeruk nipis pada pempek"

# 7. reset --hard lalu selamatkan dengan reflog
printf "# Bika Ambon\n" > resep/bika-ambon.md
git add resep/bika-ambon.md
git commit -q -m "Tambah kerangka bika ambon"
git reset --hard HEAD~1
git reflog -4
git reset --hard HEAD@{1}

# 8. revert commit yang sudah di-push
git push -q
git log --oneline --all -- resep/gudeg.md
git revert --no-edit ad94e06
git push

# 9. versi lama satu berkas
git restore --source=$(git rev-list --max-parents=0 HEAD) README.md   # versi di commit pertama
git restore README.md

# 10. stash
git switch fitur-rawon
printf "\n## Bahan\n- 500 g daging sandung lamur\n- 5 butir kluwek\n" >> resep/rawon.md
echo "draf foto" > resep/rawon-foto.txt
git stash push -u -m "setengah jadi: bahan rawon"
git switch main
sed -i "s/Kumpulan resep masakan daerah./Kumpulan resep masakan daerah Indonesia./" README.md   # macOS: sed -i ""
git commit -qam "Perjelas deskripsi di README"
git push -q
git switch fitur-rawon
git stash pop
git add resep/rawon.md
git commit -q -m "Tambah bahan rawon"
rm resep/rawon-foto.txt
git push -q
git switch main

# 11. clean
mkdir -p tmp && echo x > tmp/uji.txt && echo y > catatan.tmp
git clean -nd
git clean -fd
```

Periksa hasil Anda:

```bash
bash lab07.sh
```
