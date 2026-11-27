# tools/xdbg.py - a translated tune (tools/xbuild.js) checked step by step against py65: both
# run init (same song), then play frame by frame; the 6502 instructions each one runs (the Z80
# side through the map) compared, and at the first difference the two paths shown
# (c) 2026 Cyborg Unicorn Pty Ltd
#   python3 tools/xdbg.py name [frames] [song]           - lockstep
#   python3 tools/xdbg.py name trace 6502addr [n]         - the Z80 path from that 6502 instruction
import sys, json, struct, z80
from py65.devices.mpu6502 import MPU
from py65.memory import ObservableMemory
from py65.disassembler import Disassembler

def load(name):
    info = json.load(open('build/xt/%s.json' % name))
    d = open('assets/%s.sid' % name, 'rb').read()
    _, ver, off, ld, init, play, songs, start, speed = struct.unpack('>4sHHHHHHHI', d[:22]); data = d[off:]
    if ld == 0: ld = data[0] | data[1] << 8; data = data[2:]
    m = z80.Z80Machine(); mem = bytearray(65536)
    h = open('build/xt/%s_hlo.bin' % name, 'rb').read(); mem[info['rt']:info['rt'] + len(h)] = h
    mem[0xD000:0xE000] = open('build/xt/%s_hhi.bin' % name, 'rb').read()
    mem[ld:ld + len(data)] = data
    c = open('build/xt/%s_code.bin' % name, 'rb').read(); mem[info['code']:info['code'] + len(c)] = c
    mp = open('build/xt/%s_map.bin' % name, 'rb').read(); mem[info['map']:info['map'] + len(mp)] = mp
    m.set_memory_block(0, bytes(mem))
    inv = {int(k): v for k, v in json.load(open('build/xt/%s_at.json' % name)).items()}
    pm = ObservableMemory()
    for i, b in enumerate(data): pm._subject[ld + i] = b
    cpu = MPU(memory=pm)
    return info, m, inv, pm, cpu

def zstep_to(m, info, pc, hl=0, a=0, inv=None, limit=2000000):
    # the Z80 from pc (the driver) to its end, one instruction at a time; the 6502 path as seen
    m.sp = 0x0F00; m.pc = pc; m.hl = hl; m.a = a
    Z = []; n = 0
    while m.pc not in (info['drv_exec_end'], info['drv_init_end']) and n < limit:
        if inv is not None:
            if m.pc in inv: Z.append((inv[m.pc], m.b, m.iyh, m.iyl))
            elif m.pc == info['x_emul']: Z.append(('EMUL', m.de))
        m.ticks_to_stop = 1; m.run(); n += 1
    return Z

def pcall(cpu, pm, addr, a=0):
    P = []
    cpu.pc = addr; cpu.a = a; pm._subject[0x1FF] = 0xFF; pm._subject[0x1FE] = 0xFE; cpu.sp = 0xFD
    while cpu.pc != 0xFFFF: P.append((cpu.pc, cpu.a, cpu.x, cpu.y)); cpu.step()
    return P

if __name__ == '__main__':
    name = sys.argv[1]
    info, m, inv, pm, cpu = load(name)
    dis = Disassembler(cpu)
    def show6(a): n, t = dis.instruction_at(a); return '%04X %-14s %s' % (a, t, ' '.join('%02X' % pm._subject[a + k] for k in range(n)))
    zstep_to(m, info, info['drv_init'])
    if len(sys.argv) > 2 and sys.argv[2] == 'trace':
        a6 = int(sys.argv[3], 16); n = int(sys.argv[4]) if len(sys.argv) > 4 else 60
        z = [k for k, v in inv.items() if v == a6][0]
        m.sp = 0x0F00; m.pc = info['drv_exec']; m.hl = info['init']; m.a = info['start'] - 1
        while m.pc != z: m.ticks_to_stop = 1; m.run()
        for s in range(n):
            print('%04X %s' % (m.pc, show6(inv[m.pc]) if m.pc in inv else ''))
            m.ticks_to_stop = 1; m.run()
            if m.pc == info['drv_exec_end']: print('END'); break
        sys.exit()
    frames = int(sys.argv[2]) if len(sys.argv) > 2 else 2
    song = int(sys.argv[3]) if len(sys.argv) > 3 else info['start']
    zstep_to(m, info, info['drv_exec'], info['init'], song - 1); pcall(cpu, pm, info['init'], song - 1)
    for f in range(frames):
        P = pcall(cpu, pm, info['play']); Z = zstep_to(m, info, info['drv_exec'], info['play'], 0, inv)
        for k in range(max(len(P), len(Z))):
            p = P[k] if k < len(P) else None; z = Z[k] if k < len(Z) else None
            if p is None or z is None or p[0] != z[0]:
                print('frame %d: differ at step %d (py65 ran %d, the Z80 %d)' % (f, k, len(P), len(Z)))
                for j in range(max(0, k - 6), min(k + 3, len(P))): print('   py65 %s  A=%02X X=%02X Y=%02X' % (show6(P[j][0]), P[j][1], P[j][2], P[j][3]), '   z80:', ('%04X A=%02X X=%02X Y=%02X' % Z[j]) if j < len(Z) and isinstance(Z[j][0], int) else (Z[j] if j < len(Z) else '-'))
                sys.exit(1)
        print('frame %d: the same, %d instructions' % (f, len(P)))
