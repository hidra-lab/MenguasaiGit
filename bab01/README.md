# Bab 1 — Laboratorium: Mesin Waktu Pertama Anda

Perintah yang diketik di laboratorium, berurutan (Git Bash di Windows, Terminal di macOS/Linux):

```bash
git --version
mkdir belajar-git
cd belajar-git
git init -b main
git config user.name "Nama Anda"
git config user.email "email@anda.id"
echo "# Catatan Belajar Git" > catatan.md
echo "Hari 1: mengenal Git." >> catatan.md
git status
git add catatan.md
git status
git commit -m "Mulai catatan belajar Git"
echo "Hari 2: tiga area kerja." >> catatan.md
git status --short
git diff
git add catatan.md
git commit -m "Tambah catatan hari 2"
echo "ups, isinya tertimpa" > catatan.md
git restore catatan.md
cat catatan.md
git log --oneline
git show HEAD~1:catatan.md
```

Periksa hasil Anda dengan:

```bash
bash lab01.sh
```

Keluaran yang benar diakhiri empat baris `[OK   ]`.
