# tools/sidwrites.py - what a tune writes to the SID inside each frame: the writes per register
# per frame (all of them, not just the last), test-bit use, the volume register's changes - to
# see digis ($D418 written many times a frame) or other tricks
# (c) 2026 Cyborg Unicorn Pty Ltd
#   python3 tools/sidwrites.py tune.sid [song] [seconds]
import sys, struct, collections
from py65.devices.mpu6502 import MPU
from py65.memory import ObservableMemory
d = open(sys.argv[1], 'rb').read()
_, ver, off, load, init, play, songs, start, speed = struct.unpack('>4sHHHHHHHI', d[:22])
data = d[off:]
if load == 0: load = data[0] | data[1] << 8; data = data[2:]
song = int(sys.argv[2]) if len(sys.argv) > 2 else start
secs = float(sys.argv[3]) if len(sys.argv) > 3 else 20
mem = ObservableMemory(); log = []
mem.subscribe_to_write(range(0xD400, 0xD420), lambda a, v: log.append((a - 0xD400, v)))
for i, b in enumerate(data): mem._subject[load + i] = b
cpu = MPU(memory=mem)
def call(addr, a=0):
    cpu.pc = addr; cpu.a = a; mem._subject[0x1FF] = 0xFF; mem._subject[0x1FE] = 0xFE; cpu.sp = 0xFD
    n = 0
    while cpu.pc != 0xFFFF and n < 500000: cpu.step(); n += 1
    return n
call(init, song - 1)
per = collections.Counter(); maxper = collections.Counter(); vols = collections.Counter(); testbit = 0; frames = int(secs * 50)
ctrlvals = collections.Counter(); vol_frames = 0
for f in range(frames):
    del log[:]
    call(play)
    c = collections.Counter(r for r, v in log)
    for r, n in c.items(): per[r] += n; maxper[r] = max(maxper[r], n)
    for r, v in log:
        if r in (4, 11, 18):
            ctrlvals['%02X' % v] += 1
            if v & 8: testbit += 1
        if r == 24: vols['%02X' % v] += 1
    if c[24] > 1: vol_frames += 1
print('%s song %d, %d frames' % (sys.argv[1], song, frames))
print('writes a frame by register (mean / most):', ' '.join('%d:%.1f/%d' % (r, per[r] / frames, maxper[r]) for r in sorted(per)))
print('frames with more than one $D418 write: %d; $D418 values: %s' % (vol_frames, dict(vols.most_common(12))))
print('control writes with the test bit: %d; control values: %s' % (testbit, dict(ctrlvals.most_common(16))))
