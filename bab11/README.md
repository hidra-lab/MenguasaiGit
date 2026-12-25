# Bab 11 — Laboratorium: Fitur Lanjutan dan Otomatisasi

Folder `githooks/` berisi hook `pre-commit` (menolak TODO) dan `commit-msg` (Conventional Commits) dari Langkah 2.

```bash
cd ~/resep-nusantara
# Langkah 2–3: hooks
cp /path/ke/MenguasaiGit/bab11/githooks/* .git/hooks/ && chmod +x .git/hooks/pre-commit .git/hooks/commit-msg
mkdir .githooks && mv .git/hooks/pre-commit .git/hooks/commit-msg .githooks/
git config core.hooksPath .githooks
git add .githooks && git commit -m "chore: bagikan hooks lewat folder .githooks"

# Langkah 4–5: submodule (protocol.file.allow hanya perlu untuk jalur lokal)
cd ~ && git init -q pustaka-bumbu && cd pustaka-bumbu
printf "# Bumbu Dasar\n\n## Bumbu putih\n- bawang merah, bawang putih, kemiri\n" > bumbu-dasar.md
git add . && git commit -q -m "feat: bumbu dasar putih"
git clone -q --bare . ~/server/pustaka-bumbu.git && git remote add origin ~/server/pustaka-bumbu.git && git fetch -q && git branch -q -u origin/main
cd ~/resep-nusantara
git -c protocol.file.allow=always submodule add ~/server/pustaka-bumbu.git bumbu
git commit -q -m "chore: tambah submodule pustaka-bumbu" && git push -q
cd ~ && git -c protocol.file.allow=always clone -q --recurse-submodules ~/server/resep-nusantara.git klon-submodule

# Langkah 6: worktree
cd ~/resep-nusantara
git worktree add ../resep-hotfix -b fix/typo-soto
# ... edit dan commit di ../resep-hotfix ...
git merge --ff-only fix/typo-soto && git worktree remove ../resep-hotfix && git branch -d fix/typo-soto

# Langkah 7: partial clone, shallow clone, sparse checkout
git -C ~/server/resep-nusantara.git config uploadpack.allowFilter true
cd ~ && git clone --filter=blob:none file://$HOME/server/resep-nusantara.git klon-ringan
git clone --depth 1 file://$HOME/server/resep-nusantara.git klon-dangkal
cd klon-ringan && git sparse-checkout set resep && ls -A && git sparse-checkout disable

# Langkah 8: Git LFS
cd ~ && git init -q aset-resep && cd aset-resep && git lfs install && git lfs track "*.psd"
head -c 2000000 /dev/urandom > sampul.psd && git add .gitattributes sampul.psd && git commit -q -m "feat: tambah desain sampul"
git show HEAD:sampul.psd

# Langkah 9: tanda tangan SSH
cd ~/resep-nusantara
git config gpg.format ssh && git config user.signingkey ~/.ssh/id_ed25519.pub
echo "rina@contoh.id $(cat ~/.ssh/id_ed25519.pub)" > ~/.ssh/allowed_signers
git config gpg.ssh.allowedSignersFile ~/.ssh/allowed_signers
git commit -S --allow-empty -m "docs: uji tanda tangan" && git log --show-signature -1

# Langkah 10: alias
git config --global alias.st "status --short --branch"
git config --global alias.lg "log --oneline --graph --decorate -8"
git config --global push.autoSetupRemote true
```

Periksa: `bash lab11.sh`
