# Bab 6 — Laboratorium: Branching dan Merging

Lanjutan repository `resep-nusantara` dari Bab 5. Di macOS ganti `sed -i` dengan `sed -i ""`.

```bash
cd ~/resep-nusantara
git branch -a

# Langkah 1–3: branch baru, isolasi, fast-forward
git switch -c fitur-sambal
printf "# Sambal Matah\n\n## Bahan\n- 10 bawang merah\n- 5 cabai rawit\n- 2 batang serai\n" > resep/sambal-matah.md
git add resep/sambal-matah.md
git commit -m "Tambah resep sambal matah"
git switch main && ls resep          # sambal-matah.md tidak ada
git switch fitur-sambal && ls resep  # muncul lagi
git switch main
git merge fitur-sambal               # Fast-forward
git branch -d fitur-sambal

# Langkah 4: 3-way merge
git switch -c fitur-pempek
printf "# Pempek\n\n## Bahan\n- 500 g ikan tenggiri\n- 250 g tepung sagu\n" > resep/pempek.md
git add resep/pempek.md
git commit -m "Tambah resep pempek"
git switch main
printf "\n## Daftar resep\nLihat folder resep/.\n" >> README.md
git commit -am "Tambah bagian daftar resep di README"
git merge fitur-pempek               # editor terbuka: simpan dan tutup
git log --oneline --graph -5
git branch -d fitur-pempek

# Langkah 5: --no-ff
git switch -c fitur-gudeg
printf "# Gudeg\n" > resep/gudeg.md
git add resep/gudeg.md
git commit -q -m "Tambah kerangka resep gudeg"
git switch main
git merge --no-ff -m "Gabungkan fitur-gudeg" fitur-gudeg
git branch -d fitur-gudeg

# Langkah 6–8: konflik, batal, selesaikan
git switch -c fitur-takaran
sed -i "s/1,2 kg daging sapi/1,5 kg daging sapi/" resep/rendang.md
git commit -qam "Naikkan takaran daging menjadi 1,5 kg"
git switch main
sed -i "s/1,2 kg daging sapi/1 kg daging sapi has dalam/" resep/rendang.md
git commit -qam "Pakai daging has dalam untuk rendang"
git merge fitur-takaran              # CONFLICT
git status
cat resep/rendang.md
git merge --abort
git merge fitur-takaran
# edit resep/rendang.md: hapus penanda, tulis "- 1,5 kg daging sapi has dalam"
grep -c "<<<<<<<" resep/rendang.md   # harus 0
git add resep/rendang.md
git commit --no-edit
git branch -d fitur-takaran

# Langkah 9: pindah branch dengan perubahan belum disimpan
git switch -c eksperimen
echo "Catatan eksperimen." >> README.md
git commit -qam "Uji catatan di README"
git switch main
echo "Catatan lokal." >> README.md
git switch eksperimen                # ditolak (Kasus 10)
git restore README.md

# Langkah 10: ganti nama dan hapus
git branch -m eksperimen coba-readme
git branch -d coba-readme            # ditolak: belum di-merge
git branch -D coba-readme

# Langkah 11: branch di remote (biarkan fitur-rawon untuk Bab 7)
git push
git switch -c fitur-rawon
printf "# Rawon\n" > resep/rawon.md
git add resep/rawon.md
git commit -q -m "Tambah kerangka resep rawon"
git push -u origin fitur-rawon
git branch -a
git switch main
```

Periksa hasil Anda:

```bash
bash lab06.sh
```
