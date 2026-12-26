#!/bin/sh
# Zet de shaders om (nodig na een wijziging in bron/).
cd "$(dirname "$0")" || exit 1
for f in hemel woord klok kernen meter deel; do
    t=$(mktemp -d); awk 'FNR==NR{g=g $0 "\n"; next} /^\/\/GEMEEN/{printf "%s", g; next} {print}' gemeen.glsl $f.frag > "$t/$f.frag"
    /usr/lib/qt6/bin/qsb --glsl "100 es,120,150" --hlsl 50 --msl 12 -o ../shaders/$f.qsb "$t/$f.frag" || { echo "FOUT in $f"; }
    rm -rf "$t"
done
