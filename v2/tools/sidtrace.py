# tools/sidtrace.py - every write a tune makes to the SID, with the cycle it happens on: the tune
# run by py65 (init, then play once a PAL frame of 19656 cycles), each write stamped with the
# frame's start plus the cycles the play routine had taken by then. For tools/sidrender.js.
# (c) 2026 Cyborg Unicorn Pty Ltd
#   python3 tools/sidtrace.py tune.sid out.bin [song] [seconds]
#   out.bin: 4 bytes a write - the cycle within the frame (word), the register, the value; a frame
#   ends with FF FF FF FF
import sys, struct
from py65.devices.mpu6502 import MPU
from py65.memory import ObservableMemory
d = open(sys.argv[1], 'rb').read()
_, ver, off, load, init, play, songs, start, speed = struct.unpack('>4sHHHHHHHI', d[:22])
data = d[off:]
if load == 0: load = data[0] | data[1] << 8; data = data[2:]
song = int(sys.argv[3]) if len(sys.argv) > 3 else start
secs = float(sys.argv[4]) if len(sys.argv) > 4 else 60
mem = ObservableMemory(); log = []
cpu = MPU(memory=mem)
t0 = [0]
mem.subscribe_to_write(range(0xD400, 0xD419), lambda a, v: log.append((cpu.processorCycles - t0[0], a - 0xD400, v)))
for i, b in enumerate(data): mem._subject[load + i] = b
def call(addr, a=0):
    cpu.pc = addr; cpu.a = a; mem._subject[0x1FF] = 0xFF; mem._subject[0x1FE] = 0xFE; cpu.sp = 0xFD
    t0[0] = cpu.processorCycles; n = 0
    while cpu.pc != 0xFFFF and n < 500000: cpu.step(); n += 1
call(init, song - 1)
out = bytearray()
for (c, r, v) in log: out += struct.pack('<HBB', 0, r, v)          # init's writes: at the start
out += b'\xff\xff\xff\xff'
for f in range(int(secs * 50)):
    del log[:]
    call(play)
    for (c, r, v) in log: out += struct.pack('<HBB', min(c, 19655), r, v)
    out += b'\xff\xff\xff\xff'
open(sys.argv[2], 'wb').write(out)
print('sidtrace: %s song %d, %d frames, %d bytes' % (sys.argv[1], song, int(secs * 50), len(out)))
