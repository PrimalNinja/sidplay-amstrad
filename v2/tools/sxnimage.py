#!/usr/bin/env python3
# tools/sxnimage.py NTC_folder out.bin file.bas typed - runs a SIDXLATN test build under NTC's Next
# test host (test/ntcrun.py --platform=zxn) and, when it stops, writes the 64K the player's stub
# would map: the eight pages SIDXLATN put in the stub's table (#4008-#400F of page 80)
# (c) 2026 Cyborg Unicorn Pty Ltd
import sys, os
ntc, out = sys.argv[1], sys.argv[2]
sys.path.insert(0, os.path.join(ntc, 'test'))
import zxnrun
orig = zxnrun.Next.run
def run(s, limit=30000):
    orig(s, limit)
    for k in range(8): s.store(k)
    st = s.page(80)[8:16]
    open(out, 'wb').write(b''.join(bytes(s.page(p)) for p in st))
    print('--- stub pages', ' '.join(str(p) for p in st))
zxnrun.Next.run = run
sys.argv = ['ntcrun.py'] + sys.argv[3:]
import ntcrun
ntcrun.main()
