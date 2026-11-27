# tools/sidprof.py - every 6502 address a tune executes (all its songs, init and play, some seconds
# each) in py65: the entry points for tools/sid2z80.js beyond init and play (code reached through
# computed jumps, RTS tricks)
# (c) 2026 Cyborg Unicorn Pty Ltd
#   python3 tools/sidprof.py tune.sid out.json [seconds a song]   (and out_dyn.json: the addresses RTS, RTI, JMP led to)
import sys, struct, json
from py65.devices.mpu6502 import MPU
from py65.memory import ObservableMemory
d = open(sys.argv[1], 'rb').read()
_, ver, off, load, init, play, songs, start, speed = struct.unpack('>4sHHHHHHHI', d[:22])
data = d[off:]
if load == 0: load = data[0] | data[1] << 8; data = data[2:]
secs = float(sys.argv[3]) if len(sys.argv) > 3 else 30
seen = set(); dyn = set(); written = set()
for song in range(1, songs + 1):
    mem = ObservableMemory()
    for i, b in enumerate(data): mem._subject[load + i] = b
    mem.subscribe_to_write(range(0x0200, 0x10000), lambda a, v: written.add(a))
    cpu = MPU(memory=mem)
    def call(addr, a=0):
        cpu.pc = addr; cpu.a = a; mem._subject[0x1FF] = 0xFF; mem._subject[0x1FE] = 0xFE; cpu.sp = 0xFD
        n = 0
        while cpu.pc != 0xFFFF and n < 500000:
            seen.add(cpu.pc); op = mem._subject[cpu.pc]
            cpu.step(); n += 1
            if op in (0x60, 0x40, 0x4C, 0x6C, 0x00): dyn.add(cpu.pc)      # where RTS, RTI, JMP, BRK went: the map's addresses
    call(init, song - 1)
    for f in range(int(secs * 50)): call(play)
seen.discard(0xFFFF); dyn.discard(0xFFFF)
json.dump(sorted(seen), open(sys.argv[2], 'w'))
json.dump(sorted(dyn), open(sys.argv[2].replace('.json', '_dyn.json'), 'w'))
json.dump(sorted(a for a in written if load <= a < load + len(data)), open(sys.argv[2].replace('.json', '_wr.json'), 'w'))   # (the tune's own bytes it wrote)
print('%s: %d addresses executed, %d reached by RTS/JMP, %d songs' % (sys.argv[1], len(seen), len(dyn), songs))
