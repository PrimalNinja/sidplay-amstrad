#!/bin/sh
# tools/longcheck.sh mask frames - runs test/T<mask>.BAS's disc for that many frames, RAM dumped
# every 100 frames: the frames run, DMA interrupts and idle HALTs each 2 seconds, the worst of them
m=$1; n=${2:-3300}
rm -f build/L${m}_*.ram
timeout 2400 python3 tools/cpcrun.py build/t$m.dsk --model=6128+ --frames=$n --wav=build/L$m.wav --dump=$(seq -s, 400 100 $n) --out=build/L$m >/dev/null 2>&1
python3 - "$m" <<'PY'
import re,glob,sys
m=sys.argv[1]
s=open('build/CPCSID.sym').read(); g=lambda n:int(re.search(r'^'+n+r': EQU 0x([0-9A-F]+)',s,re.M).group(1),16)
w=lambda r,n: r[g(n)]|r[g(n)+1]<<8
fs=sorted(glob.glob('build/L%s_*.ram'%m)); prev=None; worst=[999,999,99999]; maxdue=0
for f in fs:
    b=open(f,'rb').read(); v=(w(b,'frames_run'),w(b,'fills'),w(b,'idles')); maxdue=max(maxdue,b[g('frames_due')])
    if prev:
        d=[(x-y)&0xFFFF for x,y in zip(v,prev)]
        worst=[min(a,c) for a,c in zip(worst,d)]
    prev=v
print('mask %s: %d dumps; worst 2 s: frames %d (100 due), DMA ints %d (244), idle %d; most frames due %d'%(m,len(fs),worst[0],worst[1],worst[2],maxdue))
PY
rm -f build/L${m}_*.ram
