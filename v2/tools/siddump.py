# tools/siddump.py - a PSID tune's SID registers, frame by frame: the tune's own 6502 player run
# in py65 (init once, then play once a frame), every write to the SID ($D400-$D418) caught.
# (c) 2026 Cyborg Unicorn Pty Ltd
#   pip install py65
#   python3 tools/siddump.py tune.sid out.json [seconds] [song]
# out.json: {"rate": calls a second, "frames": [[25 register values], ...],
#            "ctrl": [[[voice, value], ...] the control writes in each frame, in order]}
import sys, json, struct
from py65.devices.mpu6502 import MPU
from py65.memory import ObservableMemory

d = open(sys.argv[1], 'rb').read()
secs = float(sys.argv[3]) if len(sys.argv) > 3 else 60
_, ver, off, load, init, play, songs, start, speed = struct.unpack('>4sHHHHHHHI', d[:22])
data = d[off:]
if load == 0:
    load = data[0] | data[1] << 8
    data = data[2:]
song = int(sys.argv[4]) if len(sys.argv) > 4 else start
rate = 60 if (speed >> (min(song, 32) - 1)) & 1 else 50

mem = ObservableMemory()
regs = [0] * 25
ctrl = []
def sid_write(addr, value):
    r = addr - 0xD400
    if r < 25:
        regs[r] = value
        if r in (4, 11, 18): ctrl.append([r // 7, value])
mem.subscribe_to_write(range(0xD400, 0xD419), sid_write)
for i, b in enumerate(data): mem[load + i] = b
cpu = MPU(memory=mem)

def call(addr, a=0, limit=200000):
    # JSR addr with a return to $FFFF's sentinel: push $FFFE (RTS adds 1), run until PC = $FFFF
    cpu.pc = addr; cpu.a = a; cpu.sp = 0xFF
    mem[0x1FF] = 0xFF; mem[0x1FE] = 0xFE; cpu.sp = 0xFD
    n = 0
    while cpu.pc != 0xFFFF and n < limit:
        cpu.step(); n += 1
    return n

call(init, song - 1)
frames, ctrls, steps = [], [], []
for f in range(int(secs * rate)):
    del ctrl[:]
    steps.append(call(play))
    frames.append(list(regs))
    ctrls.append(list(ctrl))
json.dump({'rate': rate, 'load': load, 'frames': frames, 'ctrl': ctrls}, open(sys.argv[2], 'w'))
print('%s: %d frames at %d Hz, %d-%d 6502 instructions a frame (mean %d)' %
      (sys.argv[1], len(frames), rate, min(steps), max(steps), sum(steps) // len(steps)))
