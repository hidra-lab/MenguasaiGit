#!/usr/bin/env bash
# Menyiapkan 10 commit untuk latihan git bisect di repository resep-nusantara (Bab 9, Langkah 7).
# Jalankan dari dalam folder resep-nusantara, di branch main, dengan working tree bersih:
#   bash /path/ke/MenguasaiGit/bab09/siapkan-bisect.sh
# Salah satu commit diam-diam mengubah "400 ml santan" pada rendang menjadi "40 ml santan".
set -euo pipefail
[ -f resep/rendang.md ] || { echo "Jalankan dari folder resep-nusantara."; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "Working tree belum bersih. Commit atau stash dulu."; exit 1; }
tambah() {  # tambah <berkas> <asal>
  printf "\n## Asal\n%s\n" "$2" >> "resep/$1.md"
}
tambah soto         "Jakarta";               git commit -q -am "Tambah asal soto Betawi"
tambah gado-gado    "Jakarta";               git commit -q -am "Tambah asal gado-gado"
tambah klepon       "Jawa";                  git commit -q -am "Tambah asal klepon"
tambah pempek       "Palembang";             git commit -q -am "Tambah asal pempek"
tambah papeda       "Maluku dan Papua";      git commit -q -am "Tambah asal papeda"
tambah rendang      "Sumatera Barat"
sed "s/400 ml santan/40 ml santan/" resep/rendang.md > resep/rendang.tmp && mv resep/rendang.tmp resep/rendang.md
git commit -q -am "Tambah asal rendang"
tambah coto         "Makassar";              git commit -q -am "Tambah asal coto Makassar"
tambah es-cendol    "Jawa Barat";            git commit -q -am "Tambah asal es cendol"
tambah bika-ambon   "Medan";                 git commit -q -am "Tambah asal bika ambon"
tambah sambal-matah "Bali";                  git commit -q -am "Tambah asal sambal matah"
echo "Selesai: 10 commit ditambahkan."
git log --oneline -10
