; xrt.asm - the run time for translated 6502 code (tools/sid2z80.js): the code made from the tune
; keeps Simon Owen's 6510 emulation's registers (B = A, C = N/Z, AF' carry, IYH X, IYL Y, HL' the
; 6502 stack, D' P, E' V), so it can hand over to the emulation at any 6502 address.
;   x_exec   HL = a 6502 address, A = A: as the emulation's execute, into the translated code
;   x_jmpde  DE = a 6502 address: its translated code (the map), else the emulation from there
;   x_rts    the 6502's RTS (the outermost one returns to x_exec's caller, as the emulation's)
;   x_sidw   HL = a $D4xx address just written: the emulation's SID write (its changed bits)
;   x_emul   DE = a 6502 address: the emulation runs from there (to the end of this call)
; The map: a hash table of 256 slots in 4 pages from XMAP_H * 256: the 6502 addresses' low bytes,
; their high bytes, the Z80 addresses' low and high bytes; the slot is (high XOR low), then on to
; the next till the address or an empty slot (0) - the addresses RTS and JMP can reach.
; (c) 2026 Cyborg Unicorn Pty Ltd

x_exec:     ex      de, hl          ; PC in DE
            ld      iy, 0           ; X = 0, Y = 0
            ld      ix, main_loop
            ld      b, a            ; A
            xor     a
            ld      c, a            ; Z set, N clear
            ex      af, af'         ; carry clear
            exx
            ld      h, stack_msb
            ld      l, #FF
            ld      d, %00000100
            ld      e, 0
            exx
x_jmpde:    ld      a, d            ; the map: a hash of the address, then the slots on from it
            xor     e
            ld      l, a
xj_probe:   ld      h, XMAP_H       ; the keys' low bytes
            ld      a, (hl)
            cp      e
            jr      nz, xj_next
            inc     h               ; high bytes
            ld      a, (hl)
            cp      d
            jr      nz, xj_next2
            inc     h               ; the Z80 address
            ld      a, (hl)
            inc     h
            ld      h, (hl)
            ld      l, a
            jp      (hl)
xj_next2:   dec     h
xj_next:    ld      a, (hl)         ; an empty slot (key 0): not in the map
            inc     h
            or      (hl)
            jr      z, x_emul
            inc     l
            jr      xj_probe
x_emul:     ld      ix, main_loop
            jp      main_loop

x_rts:      exx
            inc     l               ; S++
            ld      a, ret_ok
            ret     z               ; the stack empty: back to x_exec's caller
            ld      a, (hl)
            exx
            ld      e, a
            exx
            inc     l
            ld      a, (hl)
            exx
            ld      d, a
            inc     de              ; (JSR pushed its address - 1)
            jr      x_jmpde

x_sidw:     ld      a, (hl)
            set     6, l
            xor     (hl)
            ret     z
            res     6, l
            set     5, l
            or      (hl)
            ld      (hl), a
            res     5, l
            ld      a, (hl)
            set     6, l
            ld      (hl), a
            ret
