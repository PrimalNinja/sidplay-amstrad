#!/bin/sh
# tools/sxcpc.sh Name keys mask frames - SIDXLAT on a 6128 Plus (Caprice32) from its disc: the
# tune's file name typed, then the keys (| Return: the song, then L / S for each voice), RAM dumped
# every 250 frames once it plays; the tempo and the SID's registers against py65's (as
# tools/tunetest.sh, tools/strictcheck.py), with this layout's symbols (tools/mkplayer.js --static: the same TUNE.BIN)
# V=2: SIDXLAT2 (SIDXLAT2.BAS, the BASIC loader; the keys after the file name typed at frame $5,
# once the translation is done, as BASIC asks for them then)
# (c) 2026 Cyborg Unicorn Pty Ltd
n=$1; k=$2; m=$3; f=${4:-6000}; k2=${5:-2500}
s=$(echo $n | tr -d '_' | cut -c1-8 | tr a-z A-Z)
b=build/sx/$s
[ -f build/tunes/${n}_regs.json ] || python3 tools/siddump.py assets/$n.sid build/tunes/${n}_regs.json 80 >/dev/null
node tools/mksidxlat.js $b.DSK $s.SID=assets/$n.sid --noplay $([ "$V" = 2 ] || echo --only1) >/dev/null || exit 1
node tools/mkplayer.js assets/$n.sid build/tunes/$n.json --static >/dev/null && cp build/CPCSID_layout.sym $b.sym
if [ "$V" = 2 ]; then
	K=$(node tools/keys.js 900 8 "$s|"),$(node tools/keys.js $k2 8 "$k")
else
	K=$(node tools/keys.js 600 8 "$s|" "$k")
fi
rm -f ${b}_*.ram ${b}_*.png
timeout 5000 python3 tools/cpcrun.py $b.DSK --model=6128+ --frames=$f --key=$K --wav=$b.wav --shots=$f --dump=$(seq -s, 2000 250 $f) --out=$b >/dev/null 2>&1
python3 - $b $b.sym build/tunes/${n}_regs.json <<'PY'
import re, glob, sys, json
s = open(sys.argv[2]).read(); g = lambda n: int(re.search(r'^' + n + r': EQU 0x([0-9A-F]+)', s, re.M).group(1), 16)
w = lambda r, n: r[g(n)] | r[g(n) + 1] << 8
ref = json.load(open(sys.argv[3]))['frames']
prev = None; worst = 999; match = 0; tot = 0; first = None; cons = 0
for f in sorted(glob.glob(sys.argv[1] + '_*.ram')):
    b = open(f, 'rb').read(); v = w(b, 'frames_run')
    if first is None and not (0 < v < 600): continue     # (before the player is there: other bytes)
    if v == 0 or v > 60000: continue
    if first is None: first = f[-9:-4]
    if prev is not None: worst = min(worst, (v - prev) & 0xFFFF)
    prev = v
    if 2 <= v < len(ref):
        tot += 1; r = b[0xD400:0xD419]; match += list(r) == ref[v - 1]
        cons += all(r[i] in (ref[v - 1][i], ref[v][i], ref[v - 2][i]) for i in range(25))
print('%s: playing by frame %s, frames run %d; each 5 s at worst %d frames (250); SID registers as py65 at %d of %d dumps, consistent with py65 (a dump can land mid-frame) at %d' % (sys.argv[1].split('/')[-1], first, prev or 0, worst, match, tot, cons))
PY
