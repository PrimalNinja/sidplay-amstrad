#!/bin/sh
# tools/tunetest.sh Name DISCNAME mask frames [rate] - the tune's player built (tools/mkplayer.js),
# run with that mask (its own song; rate 1: 15625 Hz) in Caprice32 for that many frames, RAM
# dumped every 250: the timing
# (tools/runcheck.py) and the SID's registers against py65's (build/tunes/Name_regs.json)
n=$1; d=$2; m=$3; f=${4:-3500}; r=${5:-0}
if [ "$r" = 1 ]; then m15=${m}h; else m15=$m; fi
mkdir -p build/tt
[ -f build/tunes/${n}_regs.json ] || python3 tools/siddump.py assets/$n.sid build/tunes/${n}_regs.json 80 >/dev/null
node tools/mkplayer.js assets/$n.sid build/tunes/$n.json build/discs/$d.DSK >/dev/null
cp build/CPCSID_layout.sym build/tt/$d.sym
printf '10 MEMORY &3FFF:LOAD"CPCSID.BIN",&4000\r\n20 POKE &4003,%s:POKE &4006,%s:CALL &4000\r\n' $m $r > build/tt/T.BAS
node tools/mkdsk.js build/tt/$d$m15.dsk T.BAS=build/tt/T.BAS@ascii TUNE.BIN=build/TUNE.BIN@200 CPCSID.BIN=build/CPCSID.BIN@4000,4000 >/dev/null
rm -f build/tt/$d${m15}_*.ram
timeout 3000 python3 tools/cpcrun.py build/tt/$d$m15.dsk --model=6128+ --frames=$f --wav=build/tt/$d$m15.wav --dump=$(seq -s, 500 250 $f) --out=build/tt/$d$m15 >/dev/null 2>&1
python3 - build/tt/$d$m15 build/tt/$d.sym build/tunes/${n}_regs.json <<'PY'
import re, glob, sys, json
s = open(sys.argv[2]).read(); g = lambda n: int(re.search(r'^' + n + r': EQU 0x([0-9A-F]+)', s, re.M).group(1), 16)
w = lambda r, n: r[g(n)] | r[g(n) + 1] << 8
ref = json.load(open(sys.argv[3]))['frames']
prev = None; worst = 999; due = 0; match = 0; tot = 0; ints = 999
for f in sorted(glob.glob(sys.argv[1] + '_*.ram')):
    b = open(f, 'rb').read(); v = (w(b, 'frames_run'), w(b, 'fills')); due = max(due, b[g('frames_due')])
    if prev: worst = min(worst, (v[0] - prev[0]) & 0xFFFF); ints = min(ints, (v[1] - prev[1]) & 0xFFFF)
    prev = v
    n = v[0]
    if 0 < n <= len(ref): tot += 1; match += list(b[0xD400:0xD419]) == ref[n - 1]
print('%s: frames run %d; each 5 s at worst %d frames (125) and %d interrupts (305); most due %d; skipped halves %d; SID registers as py65 at %d of %d dumps'
      % (sys.argv[1].split('/')[-1], prev[0], worst, ints, due, w(b, 'skips'), match, tot))
PY
