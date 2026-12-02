# tools/nextrun.py - CPC SID's Next player (NEXTSID.BIN) run on a ZX Spectrum Next made of the parts
# it uses, for testing: the Z80 (pip z80) at 28MHz with 64K of RAM (the stub's MMU writes taken as
# done: TUNE.BIN and the player are put where SIDXLAT's pages put them, &0200 and &4000), the
# NextRegs (#243B / #253B), the ULA's interrupt at each frame's start (legacy IM 2: the vector at
# I x 256 + #FF), the zxnDMA (its program parsed: port A's start and length, the prescaler, burst,
# auto restart; a byte to port B each 28MHz / (875 kHz / prescaler); port A's address read back as
# the read mask says), the DAC on port #DF (each byte the DMA sends, as a WAV at the DMA's rate), the
# AY on #FFFD / #BFFD (its registers). RAM dumped at frames asked for.
# (c) 2026 Cyborg Unicorn Pty Ltd
#   python3 tools/nextrun.py TUNE.BIN NEXTSID.BIN frames [--mask=m] [--song=s] [--wav=f] [--dump=f,f] [--out=prefix]
#     [--aylog=f.json]   (the AY's registers 0-13 at each frame's end)
import sys, z80

args = [a for a in sys.argv[1:] if not a.startswith('--')]
opt = dict((a[2:].split('=') + [''])[:2] for a in sys.argv[1:] if a.startswith('--'))
tune = open(args[0], 'rb').read(); player = open(args[1], 'rb').read(); FRAMES = int(args[2])
MASK = int(opt.get('mask', '0')); SONG = int(opt.get('song', '0'))
DUMPS = set(int(x) for x in opt['dump'].split(',')) if opt.get('dump') else set()
OUT = opt.get('out', 'nx')

m = z80.Z80Machine()
mem = bytearray(65536)
mem[0x0200:0x0200 + len(tune)] = tune
mem[0x4000:0x4000 + len(player)] = player
mem[0x4003] = MASK; mem[0x4004] = SONG; mem[0x4005] = 1
m.set_memory_block(0, bytes(mem))
m.pc = 0x4000; m.sp = 0xFF00

regs = {0x07: 0, 0x08: 0}; sel = [0]; ay = [0] * 16; aysel = [0]
CLK = 28000000
dma = {'state': None, 'bytes': [], 'start': 0, 'len': 0, 'pre': 0, 'on': False, 't0': 0, 'mask': 0x7F, 'rdq': [], 'restart': False, 'port': 0}
T = [0]
out_samples = []; dac_writes = [0]

def dma_pos(t):
    # the DMA's place in its block at T t: a byte each CLK / (875000 / pre) T
    if not dma['on'] or dma['pre'] == 0: return 0
    per = CLK * dma['pre'] / 875000.0
    n = int((t - dma['t0']) / per)
    if dma['restart']: return n % dma['len']
    return min(n, dma['len'])

def dma_write(v):
    st = dma['state']
    if st:
        st[1].append(v)
        if len(st[1]) >= st[2]:
            name = st[0]; b = st[1]; dma['state'] = None
            if name == 'wr0':
                i = 0
                if st[3] & 0x08: dma['start'] = (dma['start'] & 0xFF00) | b[i]; i += 1
                if st[3] & 0x10: dma['start'] = (dma['start'] & 0xFF) | b[i] << 8; i += 1
                if st[3] & 0x20: dma['len'] = (dma['len'] & 0xFF00) | b[i]; i += 1
                if st[3] & 0x40: dma['len'] = (dma['len'] & 0xFF) | b[i] << 8; i += 1
            elif name == 'wr2t':
                if b[0] & 0x20: dma['state'] = ('pre', [], 1, 0)
            elif name == 'pre': dma['pre'] = b[0]
            elif name == 'wr4':
                dma['port'] = b[0] | (b[1] << 8 if len(b) > 1 else 0)
            elif name == 'mask': dma['mask'] = b[0]
        return
    if not v & 0x80 and v & 3:                      # WR0
        n = bin(v & 0x78).count('1')
        dma['state'] = ('wr0', [], n, v) if n else None
    elif not v & 0x80 and (v & 7) == 4:             # WR1 (port A): a timing byte may follow
        if v & 0x40: dma['state'] = ('wr1t', [], 1, v)
    elif not v & 0x80 and (v & 7) == 0:             # WR2 (port B): a timing byte, then maybe the prescaler
        if v & 0x40: dma['state'] = ('wr2t', [], 1, v)
    elif v & 0x83 == 0x81:                          # WR4
        n = bin(v & 0x0C).count('1')
        if n: dma['state'] = ('wr4', [], n, v)
    elif v & 0xC7 == 0x82:                          # WR5
        dma['restart'] = bool(v & 0x20)
    elif v & 0x83 == 0x83:                          # WR6
        if v == 0x83: dma['on'] = False
        elif v == 0x87: dma['on'] = True; dma['t0'] = T[0] + (CLK - m.ticks_to_stop if False else 0)
        elif v == 0xBB: dma['state'] = ('mask', [], 1, v)
        elif v == 0xA7:
            a = dma['start'] + dma_pos(T[0])
            vals = [0, 0, 0, a & 255, a >> 8, 0, 0]
            dma['rdq'] = [vals[k] for k in range(7) if dma['mask'] >> k & 1]

def out(port, v):
    if port == 0x243B: sel[0] = v
    elif port == 0x253B: regs[sel[0]] = v
    elif port & 0xFF == 0x6B: dma_write(v)
    elif port == 0xFFFD:
        if v >= 0xFC: pass                          # (TurboSound: a chip chosen)
        else: aysel[0] = v & 15
    elif port == 0xBFFD: ay[aysel[0]] = v
    elif port & 0xFF == 0xDF: dac_writes[0] += 1
def inp(port):
    if port == 0x253B: return regs.get(sel[0], 0)
    if port & 0xFF == 0x6B:
        if dma['rdq']:
            v = dma['rdq'].pop(0); dma['rdq'].append(v); return v
        return 0
    return 0xFF
m.set_output_callback(out); m.set_input_callback(inp)

def frame_t(): return 69888 << (regs.get(0x07, 0) & 3)

m.set_get_int_vector_callback(lambda: 0xFF)        # (legacy IM 2: the bus floats, #FF)
def irq():
    # the ULA's interrupt at the frame's start: taken when the Z80 lets it in (within 2000 T)
    for _ in range(500):
        if m.iff1 and not m.int_disabled and m.on_handle_active_int(): return True
        m.ticks_to_stop = 4; m.run(); T[0] += 4
    return False

def run_for(n):
    # n T on: in steps of the DMA's byte time, each byte the DMA sends taken from RAM then
    while n > 0:
        per = int(CLK * dma['pre'] / 875000.0) if (dma['on'] and dma['pre']) else 4096
        step = min(n, per)
        m.ticks_to_stop = step; m.run()
        T[0] += step; n -= step
        if dma['on'] and dma['pre']:
            idx = dma_pos(T[0])
            last = dma.get('last', -1)
            if idx != last:
                dma['last'] = idx
                out_samples.append(m.memory[dma['start'] + (idx - 1) % dma['len']])

import re, json
frames_seen = []; aylog = []
for f in range(FRAMES):
    ft = frame_t()
    irq()
    run_for(ft)
    aylog.append(list(ay[:14]))
    if f in DUMPS: open('%s_%05d.ram' % (OUT, f), 'wb').write(bytes(m.memory[0:65536]))
print('nextrun: %d frames, %.1f s at %dMHz; DMA %s, port %04X, %d bytes, prescaler %d (%.1f Hz), auto restart %s; %d DAC samples'
      % (FRAMES, T[0] / CLK, 28 if regs.get(7) == 3 else 3.5, 'on' if dma['on'] else 'off', dma['port'], dma['len'], dma['pre'],
         875000.0 / dma['pre'] if dma['pre'] else 0, dma['restart'], len(out_samples)))
print("pc %04X sp %04X iff1 %d halted %d i %02X" % (m.pc, m.sp, m.iff1, m.halted, m.i))
print("nextregs: " + ' '.join('%02X=%02X' % (k, v) for k, v in sorted(regs.items())) + '   AY: ' + ' '.join('%02X' % v for v in ay))
if opt.get('aylog'): json.dump(aylog, open(opt['aylog'], 'w'))
if opt.get('wav'):
    import wave
    w = wave.open(opt['wav'], 'wb'); w.setnchannels(1); w.setsampwidth(1); w.setframerate(int(875000 / dma['pre']) if dma['pre'] else 15625)
    w.writeframes(bytes(out_samples)); w.close()
