#!/bin/sh
# tools/sxnharness.sh [Name ...] - SIDXLATN (src/sidxlatn.bas, the Next's) run under NTC's own Next
# test host (the NTC folder's test/ntcrun.py --platform=zxn: no card there), a test build of it:
# the tune and tools/sidxlat_ref.js's TUNE.BIN for the Next inside the NEX (Option SaveNex), the
# tune read from its page in place of the file, and at the end the TUNE.BIN it made compared with
# the reference, byte for byte, in place of starting the player
# (c) 2026 Cyborg Unicorn Pty Ltd
NTC=${NTC:-$(cd "$(dirname "$0")/../.." && pwd)/ntc}
export PATH=/home/claude/tools/sjasmplus:$PATH
F=build/sxnh; rm -rf $F; mkdir -p $F
python3 -c "
d=open('build/NEXTSID.BIN','rb').read(); open('$F/NEXTSID.BIN','wb').write(d+bytes(32768-len(d)))
d=open('build/XTEMPLN.BIN','rb').read(); open('$F/XTEMPLN.BIN','wb').write(d+bytes(16384-len(d)))"
ok=0; bad=0
for n in ${@:-$(ls assets/*.sid | xargs -n1 basename | sed 's/\.sid$//')}; do
	node tools/sidxlat_ref.js assets/$n.sid $F/REF.BIN --next >/dev/null
	python3 - assets/$n.sid $F <<'PY'
import sys, re
sid = open(sys.argv[1], 'rb').read(); F = sys.argv[2]; ref = open(F + '/REF.BIN', 'rb').read()
open(F + '/TSID.BIN', 'wb').write(sid + bytes(16384 - len(sid)))
open(F + '/TREF.BIN', 'wb').write(ref + bytes(16384 - len(ref)))
s = open('src/sidxlatn.bas').read()
s = s.replace('Option SaveNex "XTEMPLN.BIN", 42            \' its templates\n',
	'Option SaveNex "XTEMPLN.BIN", 42            \' its templates\nOption SaveNex "TSID.BIN", 43\nOption SaveNex "TREF.BIN", 44\nDim tpos As Integer\n', 1)
# the file's reads from page 43
s = s.replace('j = FileSystem.Open(f, FileSystem.ForRead)', 'j = 0 : tpos = 0', 1)
s = re.sub(r'FileSystem\.Read\(j, ([^,]+), ([^\n]+)\)\n', r'TRead(\1, \2)\n', s)
s = s.replace('If FileSystem.ReadByte(j) >= 0 Then', 'If False Then', 1)
s = s.replace('r = FileSystem.Close(j)', 'r = 0', 1)
# no card in the test host: no folder listing
s = s.replace('f = FileSystem.DirEntry(i)', 'f = ""', 1)
s = s.replace("' ---------------------------------------------------------------- the walk", """Function TRead(ByVal a As Integer, ByVal n As Integer) As Integer
	' (the test: the tune's file from page 43)
	Dim d As Long, c As Integer
	If tpos + n > %d Then n = %d - tpos
	If a >= &H4000 And a < &H7FFF Then d = CLng(pT) * 65536 + a Else d = CLng(a) And 65535&
	c = Memory.Copy(CLng(43) * 65536 + &H4000 + tpos, d, n)
	tpos = tpos + n
	TRead = n
End Function

' ---------------------------------------------------------------- the walk""" % (len(sid), len(sid)), 1)
# the end: compared, not started
a = s.index("' ---- the 64K:")
s = s[:a] + """' (the test: TUNE.BIN against the reference in page 44)
k = -1
For i = 0 To %d - 1
	r = Memory.SelectPage(pT)
	o = Peek(TT + i)
	r = Memory.SelectPage(44)
	If k < 0 And o <> Peek(TB + i) Then k = i
Next
If k < 0 Then Print "TUNE.BIN SAME" Else Print "TUNE.BIN DIFFERS AT "; k
End
""" % len(ref)
open(F + '/sidxlatn.bas', 'w').write(s)
PY
	out=$(cd $F && NTC_LIMIT=200000 timeout 3000 python3 $NTC/test/ntcrun.py sidxlatn.bas "$(echo $n | tr -d _ | cut -c1-8 | tr a-z A-Z)\\n\\nLSL" --platform=zxn 2>&1)
	if echo "$out" | grep -q "TUNE.BIN SAME"; then echo "$n: SIDXLATN's TUNE.BIN as the reference"; ok=$((ok+1)); else echo "$n: DIFFERENT"; echo "$out" | tail -12; bad=$((bad+1)); fi
done
echo "sxnharness: $ok the same, $bad different"
