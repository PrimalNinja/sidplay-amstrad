#!/bin/sh
# tools/nexttest.sh Name mask [frames] [song] - the tune's TUNE.BIN for the Next (tools/sidxlat_ref.js
# --next, byte for byte what SIDXLATN makes) played by NEXTSID.BIN in tools/nextrun.py for that many
# frames (RAM dumped every 250, the DAC as a WAV), then tools/nextcheck.py: frames run, the SID's
# registers against py65's (build/tunes/Name_regs.json), the DAC's level
# (c) 2026 Cyborg Unicorn Pty Ltd
n=$1; m=$2; f=${3:-1000}; s=${4:-0}
d=build/nt; mkdir -p $d
[ -f build/tunes/${n}_regs.json ] || python3 tools/siddump.py assets/$n.sid build/tunes/${n}_regs.json 80 >/dev/null
cr=$(node tools/sidxlat_ref.js assets/$n.sid $d/$n.BIN --next | sed 's/.*CODE_RUN \([0-9A-F]*\).*/\1/')
rm -f $d/${n}${m}_*.ram
timeout 3000 python3 tools/nextrun.py $d/$n.BIN build/NEXTSID.BIN $f --mask=$m --song=$s --wav=$d/$n$m.wav --dump=$(seq -s, 250 250 $f) --out=$d/$n$m >/dev/null
python3 tools/nextcheck.py $d/$n$m 0x$cr build/tunes/${n}_regs.json $d/$n$m.wav
