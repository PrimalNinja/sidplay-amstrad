# tools/xtest.py - a translated tune (tools/xbuild.js) run in a Z80 emulator (pip z80): init, then
# play once a frame; the SID registers after each frame against py65's (tools/siddump.py), the
# Z80 time each frame takes, and how often the emulation had to take over
# (c) 2026 Cyborg Unicorn Pty Ltd
#   python3 tools/xtest.py name tune.sid [seconds] [song] [--emul]   (--emul: Simon's emulation only, to compare)
import sys, json, struct, subprocess, z80
name, sidf = sys.argv[1], sys.argv[2]
secs = float(sys.argv[3]) if len(sys.argv) > 3 else 20
info = json.load(open('build/xt/%s.json' % name))
song = int(sys.argv[4]) if len(sys.argv) > 4 and not sys.argv[4].startswith('-') else info['start']
emulonly = '--emul' in sys.argv
ref = 'build/xt/%s_ref%d.json' % (name, song)
import os
if not os.path.exists(ref) or json.load(open(ref)).get('secs', 0) < secs:
    subprocess.run(['python3', 'tools/siddump.py', sidf, ref, str(secs), str(song)], check=True, stdout=subprocess.DEVNULL)
    r = json.load(open(ref)); r['secs'] = secs; json.dump(r, open(ref, 'w'))
R = json.load(open(ref))['frames']
d = open(sidf, 'rb').read(); off = struct.unpack('>H', d[6:8])[0]; data = d[off:]
if struct.unpack('>H', d[8:10])[0] == 0: data = data[2:]
m = z80.Z80Machine()
mem = bytearray(65536)
h = open('build/xt/%s_hlo.bin' % name, 'rb').read(); mem[info['rt']:info['rt'] + len(h)] = h
h = open('build/xt/%s_hhi.bin' % name, 'rb').read(); mem[0xD000:0xE000] = h
mem[info['load']:info['load'] + len(data)] = data
c = open('build/xt/%s_code.bin' % name, 'rb').read(); mem[info['code']:info['code'] + len(c)] = c
mp = open('build/xt/%s_map.bin' % name, 'rb').read(); mem[info['map']:info['map'] + len(mp)] = mp
m.set_memory_block(0, bytes(mem))
for bp in (info['x_emul'], info['drv_init_end'], info['drv_exec_end']): m.set_breakpoint(bp)
emuls = [0]
ENDS = (info['drv_init_end'], info['drv_exec_end'])
def run(pc, hl=0, a=0):
    # to the driver's end: the Z80 T states it took
    m.sp = 0x0F00; m.pc = pc; m.hl = hl; m.a = a; m.halted = False
    used = 0
    while True:
        m.ticks_to_stop = 10000000
        ev = m.run()
        used += 10000000 - m.ticks_to_stop
        if m.pc in ENDS: return used
        if m.pc == info['x_emul']:
            emuls[0] += 1; m.step_over_breakpoint(); continue
        if used > 50000000: raise Exception('runaway at %04X' % m.pc)
run(info['drv_init'])
start_pc = info['init']
if emulonly:
    # Simon's execute: at its own address
    pass
run(info['drv_exec'], info['init'], song - 1)
T = []; bad = 0; first_bad = None; n = int(secs * 50); emul_frames = 0
import time
for f in range(min(n, len(R))):
    e0 = emuls[0]
    tt = run(info['drv_exec'], info['play'], 0)
    T.append(tt)
    if emuls[0] != e0: emul_frames += 1
    regs = list(m.memory[0xD400:0xD419])
    if regs != R[f]:
        bad += 1
        if first_bad is None: first_bad = (f, [i for i in range(25) if regs[i] != R[f][i]], regs, R[f])
print('%s song %d: %d frames, SID registers as py65 in %d, differ in %d; the emulation took over in %d frames (%d times)' % (name, song, min(n, len(R)), min(n, len(R)) - bad, bad, emul_frames, emuls[0]))
print('  Z80 time a frame: mean %.0f T (about %.1f ms on a CPC), most %d T' % (sum(T) / len(T), sum(T) / len(T) / 4 * 1.15 / 1000, max(T)))
if first_bad: print('  first difference at frame %d, registers %s' % (first_bad[0], first_bad[1]))
