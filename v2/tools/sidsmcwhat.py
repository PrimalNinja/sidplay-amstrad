# tools/sidsmcwhat.py - what a tune's self-modifying writes change: for each code byte written,
# the instruction it is part of (disassembled), whether the opcode or an operand, the values
# written, and the instruction that wrote it
# (c) 2026 Cyborg Unicorn Pty Ltd
#   python3 tools/sidsmcwhat.py tune.sid [song] [seconds]
import sys, struct, collections
from py65.devices.mpu6502 import MPU
from py65.memory import ObservableMemory
from py65.disassembler import Disassembler
d = open(sys.argv[1], 'rb').read()
_, ver, off, load, init, play, songs, start, speed = struct.unpack('>4sHHHHHHHI', d[:22])
data = d[off:]
if load == 0: load = data[0] | data[1] << 8; data = data[2:]
song = int(sys.argv[2]) if len(sys.argv) > 2 else start
secs = float(sys.argv[3]) if len(sys.argv) > 3 else 20
mem = ObservableMemory()
for i, b in enumerate(data): mem._subject[load + i] = b
cpu = MPU(memory=mem); dis = Disassembler(cpu)
modes = {'acc': 1, 'imp': 1, 'imm': 2, 'zpg': 2, 'zpx': 2, 'zpy': 2, 'inx': 2, 'iny': 2, 'rel': 2, 'abs': 3, 'abx': 3, 'aby': 3, 'ind': 3}
LEN = [modes.get(MPU.disassemble[op][1], 1) for op in range(256)]
start_of = {}; vals = collections.defaultdict(set); writer = collections.defaultdict(set); cur = [0]
def w(addr, value):
    if addr in start_of: vals[addr].add(value); writer[addr].add(cur[0])
mem.subscribe_to_write(range(0x0200, 0x10000), w)
def call(addr, a=0):
    cpu.pc = addr; cpu.a = a; mem._subject[0x1FF] = 0xFF; mem._subject[0x1FE] = 0xFE; cpu.sp = 0xFD
    n = 0
    while cpu.pc != 0xFFFF and n < 500000:
        pc = cpu.pc; cur[0] = pc
        if pc >= 0x200:
            for k in range(LEN[mem._subject[pc]]): start_of.setdefault(pc + k, pc)
        cpu.step(); n += 1
call(init, song - 1)
for f in range(int(secs * 50)): call(play)
print(sys.argv[1].split('/')[-1][:-4])
for a in sorted(vals):
    s = start_of[a]
    print('  $%04X %-8s of  $%04X %-16s values %-28s written by %s' % (a, 'opcode' if a == s else 'operand', s, dis.instruction_at(s)[1],
          ' '.join('%02X' % v for v in sorted(vals[a])[:8]) + (' ...(%d)' % len(vals[a]) if len(vals[a]) > 8 else ''),
          ' '.join('$%04X %s' % (p, dis.instruction_at(p)[1]) for p in sorted(writer[a])[:2])))
