#!/bin/sh
# Bangun ulang berkas website: sh bangun.sh <folder aset>
set -e
cd "$(dirname "$0")"
python ekspor_part.py ../BendunganPerjaya.rbxlx data
node ekspor_medan.mjs data
node kemas.mjs data "$1/dunia.gz"
npx esbuild src/cerita.js --bundle --minify --format=esm --target=es2022 --legal-comments=none --define:UJI=false --banner:js="/* Bendung Perjaya 3D, (c) 2026 Bagaskara Amukti Palapa. Memakai three.js (MIT), (c) three.js authors. */" --outfile="$1/cerita.js"
