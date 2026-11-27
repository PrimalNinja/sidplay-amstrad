# tools/sidsmc.py - a PSID tune's self-modifying code: every byte it executes noted (opcode or
# operand), every write that lands on such a byte counted (to an opcode or an operand), per frame
# (c) 2026 Cyborg Unicorn Pty Ltd
#   python3 tools/sidsmc.py tune.sid [song] [seconds]
import sys, struct
from py65.devices.mpu6502 import MPU
from py65.memory import ObservableMemory
from py65.disassembler import Disassembler
d = open(sys.argv[1], 'rb').read()
_, ver, off, load, init, play, songs, start, speed = struct.unpack('>4sHHHHHHHI', d[:22])
data = d[off:]
if load == 0: load = data[0] | data[1] << 8; data = data[2:]
song = int(sys.argv[2]) if len(sys.argv) > 2 else start
secs = float(sys.argv[3]) if len(sys.argv) > 3 else 30
mem = ObservableMemory()
for i, b in enumerate(data): mem._subject[load + i] = b
cpu = MPU(memory=mem)
LEN = [1] * 256
for op in range(256):
    try: LEN[op] = Disassembler(cpu).instruction_at(0)[0] if False else None
    except Exception: pass
# instruction lengths from py65's address modes
from py65.devices.mpu6502 import MPU as M
modes = {'acc': 1, 'imp': 1, 'imm': 2, 'zpg': 2, 'zpx': 2, 'zpy': 2, 'inx': 2, 'iny': 2, 'rel': 2, 'abs': 3, 'abx': 3, 'aby': 3, 'ind': 3}
LEN = [modes.get(M.disassemble[op][1], 1) for op in range(256)]
role = {}                       # address -> 'op' or 'arg'
smc = {'op': 0, 'arg': 0}; places = set(); framewrites = []
cur = [0]
def w(addr, value):
    r = role.get(addr)
    if r:
        smc[r] += 1; cur[0] += 1; places.add((addr, r))
mem.subscribe_to_write(range(0x0200, 0x10000), w)
def call(addr, a=0):
    cpu.pc = addr; cpu.a = a; mem._subject[0x1FF] = 0xFF; mem._subject[0x1FE] = 0xFE; cpu.sp = 0xFD
    n = 0
    while cpu.pc != 0xFFFF and n < 500000:
        pc = cpu.pc
        if pc >= 0x200:
            role[pc] = 'op'
            for k in range(1, LEN[mem._subject[pc]]): role.setdefault(pc + k, 'arg')
        cpu.step(); n += 1
    return n
call(init, song - 1)
frames = int(secs * 50)
for f in range(frames):
    cur[0] = 0; call(play); framewrites.append(cur[0])
code = sum(1 for a, r in role.items() if r == 'op')
print('%-14s song %d: %4d instructions of code; writes into code a frame mean %.1f, most %d; to operands %d, to opcodes %d (%d places: %d operand, %d opcode)'
      % (sys.argv[1].split('/')[-1][:-4], song, code, sum(framewrites) / frames, max(framewrites), smc['arg'], smc['op'],
         len(places), sum(1 for p in places if p[1] == 'arg'), sum(1 for p in places if p[1] == 'op')))
