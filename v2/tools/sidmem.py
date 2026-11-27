# tools/sidmem.py - the memory a PSID tune really uses: every song run in py65 (init, then play
# 50 times a second for some seconds), every read and write outside the zero page, the stack and
# the I/O ($D000-$DFFF) noted by page, with the tune's own load range. For tools/mkplayer.js.
# (c) 2026 Cyborg Unicorn Pty Ltd
#   python3 tools/sidmem.py tune.sid out.json [seconds a song]
# out.json: {"load", "end", "init", "play", "songs", "start", "pages": [used pages], "steps": max
#            6502 instructions in a frame, "name", "author"}
import sys, json, struct
from py65.devices.mpu6502 import MPU
from py65.memory import ObservableMemory

d = open(sys.argv[1], 'rb').read()
secs = float(sys.argv[3]) if len(sys.argv) > 3 else 20
_, ver, off, load, init, play, songs, start, speed = struct.unpack('>4sHHHHHHHI', d[:22])
name = d[0x16:0x36].split(b'\0')[0].decode('latin1'); author = d[0x36:0x56].split(b'\0')[0].decode('latin1')
data = d[off:]
if load == 0:
    load = data[0] | data[1] << 8
    data = data[2:]
pages = set(range(load >> 8, (load + len(data) - 1 >> 8) + 1))
maxsteps = 0
for song in range(1, songs + 1):
    mem = ObservableMemory()
    used = set()
    def note(addr, value=None):
        if 0x200 <= addr < 0xD000 or 0xE000 <= addr < 0xFFFE: used.add(addr >> 8)
        return value
    mem.subscribe_to_read(range(0x200, 0x10000), lambda a: note(a))
    mem.subscribe_to_write(range(0x200, 0x10000), lambda a, v: note(a, v))
    for i, b in enumerate(data): mem._subject[load + i] = b
    cpu = MPU(memory=mem)
    def call(addr, a=0, limit=500000):
        cpu.pc = addr; cpu.a = a
        mem._subject[0x1FF] = 0xFF; mem._subject[0x1FE] = 0xFE; cpu.sp = 0xFD
        n = 0
        while cpu.pc != 0xFFFF and n < limit:
            cpu.step(); n += 1
        return n
    call(init, song - 1)
    for f in range(int(secs * 50)):
        maxsteps = max(maxsteps, call(play))
    pages |= used
    print('song %d: pages %s' % (song, ' '.join('%02X' % p for p in sorted(used - set(range(load >> 8, (load + len(data) - 1 >> 8) + 1))))) or '-')
json.dump({'name': name, 'author': author, 'load': load, 'end': load + len(data) - 1, 'init': init, 'play': play, 'songs': songs,
           'start': start, 'pages': sorted(pages), 'steps': maxsteps}, open(sys.argv[2], 'w'))
print('%s (%s): %04X-%04X, init %04X play %04X, %d songs; pages used %s; up to %d instructions a frame' %
      (name, author, load, load + len(data) - 1, init, play, songs, ' '.join('%02X' % p for p in sorted(pages)), maxsteps))
