# Bab 9 — Laboratorium: Menulis Ulang dan Menelusuri Riwayat

Lanjutan repository `resep-nusantara` dari Bab 8. Di macOS ganti `sed -i` dengan `sed -i ""`.

```bash
cd ~/resep-nusantara

# 1. rebase
git switch fitur-rawon
git log --oneline main..fitur-rawon
git rebase main
git push                       # ditolak (non-fast-forward)
git push --force-with-lease

# 2–3. interactive rebase: fixup "typo"
printf "\n## Cara memasak\n1. Rebus dagig hingga empuk.\n" >> resep/rawon.md && git commit -q -am "Tambah cara memasak rawon"
sed -i "s/dagig/daging/" resep/rawon.md && git commit -q -am "typo"
echo "2. Tumis bumbu halus bersama kluwek." >> resep/rawon.md && git commit -q -am "Tambah langkah kedua rawon"
git rebase -i HEAD~3           # ubah "pick" baris kedua menjadi "fixup"

# 4. autosquash
sed -i "s/sandung lamur/sandung lamur, potong dadu/" resep/rawon.md
git commit -a --fixup HEAD~2
git rebase -i --autosquash main   # simpan dan tutup editor

# 5. masukkan ke main
git push --force-with-lease -q
git switch main && git merge --ff-only fitur-rawon && git push -q
git branch -d fitur-rawon && git push origin --delete fitur-rawon

# 6. cherry-pick ke branch rilis
git switch -c rilis-1.0 v1.0.0
git switch main
sed -i "s/100 g gula merah/150 g gula merah/" resep/klepon.md
git commit -am "fix(resep): perbaiki takaran gula merah klepon"
git switch rilis-1.0 && git cherry-pick -x main
git tag -a v1.0.1 -m "Perbaikan takaran klepon"
git push -q -u origin rilis-1.0 && git push -q origin v1.0.1
git switch main && git push -q

# 7. reflog
git branch -D rilis-1.0
git reflog -6
git branch rilis-1.0 <hash-cherry-pick>     # baris "cherry-pick:" di reflog

# 8–9. bisect
bash ~/MenguasaiGit/bab09/siapkan-bisect.sh
git bisect start
git bisect bad
git bisect good v1.0.0
grep santan resep/rendang.md   # 400 ml -> git bisect good, 40 ml -> git bisect bad
git bisect run grep -q "400 ml santan" resep/rendang.md
git bisect reset
sed -i "s/- 40 ml santan/- 400 ml santan/" resep/rendang.md
git commit -am "fix(resep): kembalikan takaran santan rendang"
git push -q

# 10. blame dan pencarian
git blame resep/rendang.md
git blame -L 4,5 resep/rendang.md
git log -S "kluwek" --oneline
git log -G "^- [0-9]+ ml" --oneline -- resep/
git grep -n "santan"
```

Periksa hasil Anda:

```bash
bash lab09.sh
```
