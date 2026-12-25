# Bab 10 — Laboratorium: Internal Git

```bash
cd ~ && git init -q objek-git && cd objek-git
find .git/objects -type f | wc -l                 # 0

# 1. blob dan hash-nya
echo "Rendang" | git hash-object --stdin
echo "Rendang" | git hash-object -w --stdin
find .git/objects -type f
git cat-file -t 22e295a && git cat-file -p 22e295a
printf "blob 8\0Rendang\n" | sha1sum              # macOS: shasum

# 2–3. commit pertama dan penelusurannya
mkdir resep && echo "Rendang" > resep/rendang.md && echo "Rendang" > salinan.md && printf "# Resep\n" > README.md
git add . && git commit -q -m "Awal"
find .git/objects -type f | sort && git count-objects   # 5 objek
git cat-file -p HEAD
git cat-file -p HEAD^{tree}
git ls-tree -r HEAD
git cat-file -p HEAD:resep

# 4. commit kedua
echo "Rendang Padang" > resep/rendang.md && git commit -q -am "Ubah judul rendang"
git cat-file -p HEAD && git ls-tree -r HEAD

# 5–6. referensi dan tag
cat .git/HEAD && cat .git/refs/heads/main && git symbolic-ref HEAD
git branch fitur && cat .git/refs/heads/fitur
git switch -q --detach HEAD~1 && cat .git/HEAD && git switch -q main
git tag v1-ringan && git tag -a v1 -m "Versi 1"
git cat-file -t v1 && git cat-file -p v1

# 7. perawatan
git count-objects -vH && git gc -q && git count-objects -vH
ls .git/objects/pack && cat .git/packed-refs && git fsck --full

# 8. SHA-256 dan reftable
cd ~ && git init -q --object-format=sha256 objek-sha256
cd objek-sha256 && echo "Rendang" > rendang.md && git add . && git commit -q -m "Awal" && git rev-parse HEAD
cd ~ && git init -q --ref-format=reftable objek-reftable && ls objek-reftable/.git
```

Periksa: `bash lab10.sh`
