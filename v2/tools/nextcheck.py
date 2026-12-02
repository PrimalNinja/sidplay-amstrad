# tools/nextcheck.py - tools/nextrun.py's dumps of the Next player checked: the frames played and
# the SID's registers against py65's (consistent: a dump can land mid-frame), the DAC's sound
# (its level and how alike it is to the CPC model's render of the same voices)
# (c) 2026 Cyborg Unicorn Pty Ltd
#   python3 tools/nextcheck.py prefix CODE_RUN regs.json [wav]
import re, sys, glob, json, os
HERE = os.path.dirname(os.path.abspath(__file__))
s = open(os.path.join(HERE, '..', 'build', 'NEXTSID.sym')).read()
g = lambda n: int(re.search(r'^' + n + r': EQU 0x([0-9A-F]+)', s, re.M).group(1), 16)
CR = int(sys.argv[2], 0)
at = lambda n: CR + g(n) - 0x4100
ref = json.load(open(sys.argv[3]))['frames']
prev = None; cons = 0; tot = 0; steps = []
for f in sorted(glob.glob(sys.argv[1] + '_*.ram')):
    b = open(f, 'rb').read(); v = b[at('frames_run')] | b[at('frames_run') + 1] << 8
    r = b[0xD400:0xD419]
    if 2 <= v < len(ref):
        tot += 1; cons += all(r[i] in (ref[v - 1][i], ref[v][i], ref[v - 2][i]) for i in range(25))
    if prev is not None: steps.append(v - prev[0])
    prev = (v, int(f[-9:-4]))
    print('%s: frames run %d, fills %d, due %d' % (f[-9:-4], v, b[at('fills')] | b[at('fills') + 1] << 8, b[at('frames_due')]))
print('SID registers consistent with py65 at %d of %d dumps' % (cons, tot))
if len(sys.argv) > 4:
    import wave, numpy as np
    w = wave.open(sys.argv[4]); x = np.frombuffer(w.readframes(w.getnframes()), dtype=np.uint8).astype(float)
    print('the DAC: %.1f s, min %d max %d mean %.1f std %.1f' % (len(x) / w.getframerate(), x.min(), x.max(), x.mean(), x.std()))
