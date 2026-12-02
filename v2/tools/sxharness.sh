#!/bin/sh
# tools/sxharness.sh - SIDXLAT (src/sidxlat.bas) run under NTC's own CPC test host (the NTC
# folder's test/ntcrun.py: cpcfw, 128K, the firmware's file calls on a folder) for each tune: the
# TUNE.BIN it saves against tools/sidxlat_ref.js's, byte for byte, and the time from the start
# (the host's T states at 4 MHz: the UI, the files and the translation)
# (c) 2026 Cyborg Unicorn Pty Ltd
#   tools/sxharness.sh [Name ...]      (default: every tune in assets/)
#   V=2 tools/sxharness.sh ...          SIDXLAT2 (src/sidxlat2.bas): a copy with the file name put in
#                                       the block at #0F80 itself, as SIDXLAT2.BAS would, and AMSDOS
#                                       started (BASIC's CALL keeps it; the host starts it as RUN")
NTC=${NTC:-$(cd "$(dirname "$0")/../.." && pwd)/ntc}
export PATH=/home/claude/tools/sjasmplus:$PATH
F=build/sxh; rm -rf $F; mkdir -p $F/A
node tools/mkxtbin.js >/dev/null
python3 - $F/A <<'PY'
import sys, struct
def hdr(d, load):
    h = bytearray(128); h[1:12] = b'X'.ljust(11); h[18] = 2
    struct.pack_into('<HHHH', h, 21, load, len(d), 0, 0); h[24:26] = struct.pack('<H', len(d)); h[64:67] = struct.pack('<I', len(d))[:3]
    struct.pack_into('<H', h, 67, sum(h[:67])); return bytes(h)
d = open('build/XTEMPL.BIN', 'rb').read(); open(sys.argv[1] + '/XTEMPL.BIN', 'wb').write(hdr(d, 0x4000) + d)
d = bytes([0xF3, 0x76]); open(sys.argv[1] + '/CPCSID.BIN', 'wb').write(hdr(d, 0x4000) + d)   # (stands in for the player: stop there)
PY
cp src/sidxlat.bas $F/sidxlat.bas
ok=0; bad=0
for n in ${@:-$(ls assets/*.sid | xargs -n1 basename | sed 's/\.sid$//')}; do
	s=$(echo $n | tr -d '_' | cut -c1-8 | tr a-z A-Z)
	python3 -c "
import sys; sys.path.insert(0, '$NTC/test'); from ntcrun import amsdos_header
d = open('assets/$n.sid', 'rb').read(); open('$F/A/$s.SID', 'wb').write(amsdos_header(d, 0) + d)"
	node tools/sidxlat_ref.js assets/$n.sid $F/$s.ref >/dev/null
	rm -f $F/A/TUNE.BIN
	if [ "$V" = 2 ]; then
		python3 - $s $F/sidxlat.bas <<'PY'
import sys
n = sys.argv[1] + '.SID'; s = open('src/sidxlat2.bas').read()
pk = 'Poke PB + 2, %d\n' % len(n) + ''.join('Poke PB + %d, %d\n' % (3 + i, ord(c)) for i, c in enumerate(n))
# what SIDXLAT2.BAS's loader does: XTEMPL.BIN into the second 64K's &C4, the .SID into &C5 (its
# length at PB + 110), and at the end TUNE.BIN saved from main RAM's #4000
ld = '''#asm
	ld bc, #7FC4
	out (c), c
#endasm
r = FileSystem.Load("XTEMPL.BIN", &H4000, &H4000)
#asm
	ld bc, #7FC5
	out (c), c
#endasm
j = FileSystem.Open("%s", FileSystem.ForReadRaw)
o = FileSystem.Read(j, &H4000, 16384)
r = FileSystem.Close(j)
#asm
	ld bc, #7FC0
	out (c), c
#endasm
Doke PB + 110, o
''' % n
s = s.replace("' ================================================================ the program\nPoke PB, 1\n", "' ================================================================ the program\nPoke PB, 1\n" + pk + ld, 1)
s = s.replace("Poke PB, 0\nEnd", '''#asm
	ld bc, #7FC0
	out (c), c
#endasm
r = FileSystem.Save("TUNE.BIN", &H4000, Deek(PB + 108))
Poke PB, 0
End''', 1)
s = s.replace('Option Org &H1000\n', 'Option Org &H1000\nOption ROM Enable 7\n', 1)   # (the host starts it as RUN" would: no AMSDOS)
open(sys.argv[2], 'w').write(s)
PY
	fi
	out=$(cd $F && NTC_FILES=$PWD NTC_LIMIT=40000 timeout 3000 python3 $NTC/test/ntcrun.py sidxlat.bas "$s\\n\\nLSL1" --platform=cpcfw --ram=128 2>&1)
	t=$(echo "$out" | grep -o 'T=[0-9]*' | tail -1 | awk -F= '{printf "%.1f s", $2 / 4000000}')
	if [ -f $F/A/TUNE.BIN ] && python3 -c "import sys; sys.exit(0 if open('$F/A/TUNE.BIN','rb').read()[128:] == open('$F/$s.ref','rb').read() else 1)"; then
		echo "$n: TUNE.BIN as the reference ($t)"; ok=$((ok+1))
	else
		echo "$n: DIFFERENT ($t)"; echo "$out" | tail -8; bad=$((bad+1))
	fi
done
echo "sxharness: $ok the same, $bad different"
