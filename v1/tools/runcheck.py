# tools/runcheck.py prefix - the RAM dumps of a long run (prefix_NNNNN.ram): the frames run and DMA
# interrupts between dumps, the DMA restarts, the most frames ever due at a dump
import re, glob, sys
s = open('build/CPCSID.sym').read(); g = lambda n: int(re.search(r'^' + n + r': EQU 0x([0-9A-F]+)', s, re.M).group(1), 16)
w = lambda r, n: r[g(n)] | r[g(n) + 1] << 8
prev = None; out = []; due = 0
for f in sorted(glob.glob(sys.argv[1] + '_*.ram')):
    b = open(f, 'rb').read(); v = (w(b, 'frames_run'), w(b, 'fills')); due = max(due, b[g('frames_due')])
    if prev: out.append('%d/%d' % tuple((x - y) & 0xFFFF for x, y in zip(v, prev)))
    prev = v; last = b
print(sys.argv[1], 'frames/ints between dumps:', ' '.join(out), '| DMA restarts', w(last, 'rearms'), '| most due', due)
