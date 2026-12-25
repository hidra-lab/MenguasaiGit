# Bab 8 — Laboratorium: Kolaborasi Tim

## Bagian A — Pull Request pertama Anda (GitHub)

1. Fork repositori ini: tombol **Fork → Create fork**.
2. Lalu:

```bash
git clone git@github.com:<nama-anda>/MenguasaiGit.git
cd MenguasaiGit
git remote add upstream git@github.com:hidra-lab/MenguasaiGit.git
git switch -c docs/pembaca-<nama-anda>
printf "# <Nama Anda>\n\nKota: <kota>\nSelesai Bab 8 pada: <tanggal>\n" > pembaca/<nama-anda>.md
git add pembaca/<nama-anda>.md
git commit -m "docs(pembaca): tambah <nama-anda>"
git push -u origin docs/pembaca-<nama-anda>
```

3. Di GitHub klik **Compare & pull request**, pastikan arahnya
   `hidra-lab/MenguasaiGit:main` ← `<nama-anda>/MenguasaiGit:docs/pembaca-<nama-anda>`, lalu **Create pull request**.

Tag dan rilis di repository Anda sendiri:

```bash
cd ~/resep-nusantara
git tag -a v0.1.0 -m "Rilis latihan Bab 8"
git push github v0.1.0      # nama remote yang menunjuk ke GitHub
```

## Bagian B — Simulasi tim (tanpa internet)

```bash
cd ~
git clone --bare -q server/resep-nusantara.git server/fork-dimas.git      # "fork"
git clone ~/server/fork-dimas.git adik/resep-nusantara
cd ~/adik/resep-nusantara
git config user.name "Dimas Wijaya"; git config user.email "dimas@contoh.id"; git config pull.rebase false
git remote add upstream ~/server/resep-nusantara.git

# PR #1
git switch -c feat/resep-papeda
printf "# Papeda\n\n## Bahan\n- 250 g sagu\n- 1 liter air mendidih\n" > resep/papeda.md
git add resep/papeda.md && git commit -m "feat(resep): tambah resep papeda"
printf "\n## Pelengkap\n- ikan kuah kuning\n" >> resep/papeda.md && git commit -am "feat(resep): tambah pelengkap papeda"
git push -u origin feat/resep-papeda

# PR #2 (berantakan)
git switch main && git switch -c feat/resep-coto
printf "# Coto Makassar\n" > resep/coto.md && git add resep/coto.md && git commit -q -m "feat(resep): mulai resep coto makassar"
printf "\n## Bahan\n- 500 g jeroan sapi\n- kacang tanah sangrai\n" >> resep/coto.md && git commit -qam "wip"
sed -i "s/sangrai/sangrai, haluskan/" resep/coto.md && git commit -qam "perbaiki typo"     # macOS: sed -i ""
git push -q -u origin feat/resep-coto

# PR #3
git switch main && git switch -c docs/panduan-kontribusi
printf "# Panduan Kontribusi\n\n1. Fork repository ini.\n2. Buat branch: feat/resep-<nama>.\n" > KONTRIBUSI.md
git add KONTRIBUSI.md && git commit -q -m "docs: tambah panduan kontribusi"
printf "3. Tulis pesan commit dengan format Conventional Commits.\n4. Buka Pull Request ke branch main.\n" >> KONTRIBUSI.md
git commit -qam "docs: lengkapi langkah kontribusi"
git push -q -u origin docs/panduan-kontribusi

# Rina meninjau dan menggabung dengan tiga cara
cd ~/resep-nusantara
git remote add dimas ~/server/fork-dimas.git && git fetch dimas
git log --oneline main..dimas/feat/resep-papeda
git diff --stat main...dimas/feat/resep-papeda
git merge --no-ff -m "Merge pull request #1 from dimas/feat/resep-papeda" dimas/feat/resep-papeda
git merge --squash dimas/feat/resep-coto && git commit -m "feat(resep): tambah resep coto makassar (#2)"
git switch --no-track -c pr-3 dimas/docs/panduan-kontribusi && git rebase main
git switch main && git merge --ff-only pr-3 && git branch -d pr-3
git push

# Tag dan rilis
git tag -a v1.0.0 -m "Rilis pertama: 10 resep nusantara"
git push origin v1.0.0
git describe

# Dimas menyamakan fork
cd ~/adik/resep-nusantara
git switch main && git fetch upstream && git merge upstream/main && git push origin main
git branch -d feat/resep-papeda docs/panduan-kontribusi
git branch -D feat/resep-coto
git push origin --delete feat/resep-papeda feat/resep-coto docs/panduan-kontribusi
```

Periksa Bagian B secara otomatis:

```bash
bash lab08.sh
```
