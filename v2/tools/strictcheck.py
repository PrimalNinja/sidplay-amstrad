# tools/strictcheck.py - the RAM dumps of tools/alltest.sh's runs: each dump's SID registers must
# be py65's from just before, at or after that frame (a dump can land mid-frame)
# (c) 2026 Cyborg Unicorn Pty Ltd
#   python3 tools/strictcheck.py DISC:Name ...
import re, glob, json, sys
for arg in sys.argv[1:]:
    d, n = arg.split(':')
    s = open('build/tt/%s.sym' % d).read(); g = lambda k: int(re.search(r'^' + k + r': EQU 0x([0-9A-F]+)', s, re.M).group(1), 16)
    ref = json.load(open('build/tunes/%s_regs.json' % n))['frames']
    for m in '70':
        ok = tot = 0
        for f in sorted(glob.glob('build/tt/%s%s_*.ram' % (d, m))):
            b = open(f, 'rb').read(); fr = b[g('frames_run')] | b[g('frames_run') + 1] << 8
            if not 2 <= fr < len(ref): continue
            tot += 1; regs = b[0xD400:0xD419]
            ok += all(regs[i] in (ref[fr - 1][i], ref[fr][i], ref[fr - 2][i]) for i in range(25))
        print('%-9s mask %s: %d of %d dumps consistent with py65' % (d, m, ok, tot))
