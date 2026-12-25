# Bab 2 — Laboratorium: Instalasi dan Konfigurasi Awal

```bash
git --version
git config --global user.name "Nama Anda"
git config --global user.email "email@anda.id"
git config --global init.defaultBranch main
git config --global core.editor "nano"        # atau "code --wait"
git config --global color.ui auto
git config --global core.autocrlf input       # Windows: true
git config --global pull.rebase false
git config --global --list
cat ~/.gitconfig
git config --list --show-origin

cd ~
git init -q proyek-kantor && cd proyek-kantor
git config user.email "nama@kantor.co.id"
git config --show-scope --get-all user.email
echo "Rencana proyek" > rencana.md && git add rencana.md && git commit -q -m "Mulai rencana"
git log -1 --format="%an <%ae>"

cd ~
git init -q pribadi && cd pribadi
echo x > a.md && git add a.md && git commit -q -m "Catatan pribadi"
git log -1 --format="%an <%ae>"
```

Periksa konfigurasi Anda (hanya membaca, tidak mengubah apa pun):

```bash
bash lab02.sh
```
