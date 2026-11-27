# tools/zprof.py - where CPC SID's time goes: a RAM dump (from tools/cpcrun.py --dump) loaded into
# a Z80 emulator (pip z80), the player's fill (the DMA interrupt's work) and frame (the main loop's)
# called as they would be, each instruction's time rounded up to the CPC's microseconds (4T), the
# microseconds added up by routine (the nearest label below each instruction).
# (c) 2026 Cyborg Unicorn Pty Ltd
#   python3 tools/zprof.py dump.ram [thirds=30] [frames=10]     (SYM=its layout's symbols, default build/CPCSID.sym)
import sys, re, collections, z80
ram = bytearray(open(sys.argv[1], 'rb').read()[:65536])
thirds = int(sys.argv[2]) if len(sys.argv) > 2 else 30
frames = int(sys.argv[3]) if len(sys.argv) > 3 else 10
syms = {}
for name, v in re.findall(r'^(\w+): EQU 0x([0-9A-F]+)', open(__import__('os').environ.get('SYM', 'build/CPCSID.sym')).read(), re.M):
    syms[name] = int(v, 16)
code = sorted((v, k) for k, v in syms.items() if 0x4000 <= v < 0x6000 or 0xD000 <= v < 0xE000)
import bisect
keys = [v for v, k in code]
def where(pc):
    i = bisect.bisect_right(keys, pc) - 1
    return code[i][1] if i >= 0 else '?'
m = z80.Z80Machine()
m.set_memory_block(0, bytes(ram))
m.set_input_callback(lambda port: 0xFF)
m.set_output_callback(lambda port, v: None)
STOP = 0x3FF0
m.memory[STOP] = 0x76
def call(addr, a=0):
    m.sp = 0x0F00 - 2; m.memory[m.sp] = STOP & 255; m.memory[m.sp + 1] = STOP >> 8
    m.pc = addr; m.a = a
    us = collections.Counter(); total = 0
    while m.pc != STOP:
        pc = m.pc; t0 = m.ticks_to_stop = 1
        before = m.frame_tick if hasattr(m, 'frame_tick') else 0
        m.run()
        dt = m.frame_tick - before if m.frame_tick >= before else 4
        u = (dt + 3) // 4
        us[where(pc)] += u; total += u
    return total, us
for name, n in (('fill', thirds), ('frame', frames)):
    tot = 0; us = collections.Counter(); worst = 0
    for i in range(n):
        t, u = call(syms[name]); tot += t; us.update(u); worst = max(worst, t)
    print('%s: %d calls, %.0f us each (worst %d)' % (name, n, tot / n, worst))
    for k, v in us.most_common(14): print('   %-14s %7.0f us a call' % (k, v / n))
    if name == 'frame':
        mine = [(k, v) for k, v in us.items() if k in syms and syms[k] < 0x6000]
        print('   the player\'s own part: %.0f us a call (the rest the 6510 emulation)' % (sum(v for k, v in mine) / n))
        for k, v in sorted(mine, key=lambda x: -x[1])[:12]: print('      %-14s %6.0f' % (k, v / n))
