#!/bin/sh
# tools/sxtest.sh NAME.SID file.sid "keys typed after the file name" frames - SIDXLAT run on a
# 6128 Plus (Caprice32): the file name typed, then the keys (| Return), RAM dumped at the end;
# the TUNE.BIN it made (found in the RAM pages) against tools/sidxlat_ref.js's, and screenshots
# (c) 2026 Cyborg Unicorn Pty Ltd
n=$1; f=$2; k=$3; fr=${4:-3000}
b=build/sx/$(basename $n .SID)
node tools/mksidxlat.js $b.DSK $n=$f >/dev/null || exit 1
node tools/sidxlat_ref.js $f $b.ref >/dev/null
K=$(node tools/keys.js 600 8 "$(basename $n .SID)|" "$k")
rm -f ${b}_*.png ${b}_*.ram
timeout 3000 python3 tools/cpcrun.py $b.DSK --model=6128+ --frames=$fr --key=$K --shots=$(seq -s, 700 100 $fr) --dump=$fr --wav=$b.wav --out=$b >/dev/null 2>&1
python3 - $b $fr <<'PY'
import sys, glob
from PIL import Image
b, fr = sys.argv[1], int(sys.argv[2])
ref = open(b + '.ref', 'rb').read(); ram = open('%s_%05d.ram' % (b, fr), 'rb').read()
i = ram.find(ref[:200])
same = i >= 0 and ram[i:i + len(ref)] == ref
if i >= 0 and not same:
    d = [j for j in range(len(ref)) if ram[i + j] != ref[j]]
    print('differs at', len(d), 'bytes, first', [hex(x) for x in d[:8]])
print('TUNE.BIN', 'found at &%X' % i if i >= 0 else 'not found', 'same as the reference' if same else '')
# the first screenshot with the player's red border
for s in sorted(glob.glob(b + '_*.png')):
    im = Image.open(s).convert('RGB'); px = im.getpixel((5, 5))
    if px[0] > 150 and px[1] < 80: print('playing by frame', s[-9:-4], '(%.1f s after the keys)' % ((int(s[-9:-4]) - 680) / 50)); break
PY
