#!/usr/bin/env bash
# Laboratorium Bab 2: memeriksa instalasi dan konfigurasi Git Anda.
# Skrip ini hanya MEMBACA konfigurasi; tidak ada yang diubah.
# Pemakaian (Git Bash, Terminal macOS, atau Linux):  bash lab02.sh
gagal=0
periksa() { if eval "$2"; then echo "[OK   ] $1"; else echo "[GAGAL] $1"; echo "        -> $3"; gagal=1; fi; }

versi=$(git --version 2>/dev/null | sed -E 's/^git version ([0-9]+)\.([0-9]+).*/\1 \2/')
periksa "Git terpasang"                    '[ -n "$versi" ]' 'Pasang Git (subbab 2.1), lalu buka ulang terminal.'
utama=${versi% *}; minor=${versi#* }
periksa "Versi Git >= 2.28 ($(git --version 2>/dev/null))" '[ "${utama:-0}" -gt 2 ] || { [ "${utama:-0}" -eq 2 ] && [ "${minor:-0}" -ge 28 ]; }' 'Perbarui Git (subbab 2.1).'
periksa "user.name global terisi"          '[ -n "$(git config --global user.name)" ]'  'git config --global user.name "Nama Anda"'
periksa "user.email global terisi"         '[ -n "$(git config --global user.email)" ]' 'git config --global user.email "email@anda.id"'
periksa "init.defaultBranch = main"        '[ "$(git config --global init.defaultBranch)" = main ]' 'git config --global init.defaultBranch main'
periksa "core.editor terisi"               '[ -n "$(git config --global core.editor)" ]' 'git config --global core.editor "nano"  (atau "code --wait")'
periksa "pull.rebase terisi"               '[ -n "$(git config --global pull.rebase)" ]' 'git config --global pull.rebase false'
echo
echo "Konfigurasi global Anda:"
git config --global --list
exit $gagal
