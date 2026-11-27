; tools/xharness.asm - translated 6502 code run on the PC (tools/xtest.py): the run time
; (src/xrt.asm) and Simon Owen's 6510 emulation (src/m6510.asm, at &D000, the fallback)
; (c) 2026 Cyborg Unicorn Pty Ltd
            device  NOSLOT64K
            include "../build/xh_layout.inc"
            org     XRT_ORG
drv_init:   call    reorder_decode
drv_init_end:
            halt
drv_exec:   call    x_exec          ; HL = the 6502 address, A = A
            exx
drv_exec_end:
            halt
            include "../src/xrt.asm"
xrt_end:
            include "../src/m6510.asm"
            savebin "xh_lo.bin", XRT_ORG, xrt_end - XRT_ORG
            savebin "xh_hi.bin", #D000, #1000
