; CPC SID v2 - C64 SID tunes on the 6128 Plus's AY, the DMA playing them. The tune's own 6502
; player runs translated to Z80 (tools/sid2z80.js, the run time src/xrt.asm), with Simon Owen's
; 6510 emulation (src/m6510.asm) taking over for anything the translation didn't cover. Each SID
; voice is played one of two ways:
;   lazy - the AY's own square or noise at the voice's pitch, its envelope on the volume
;   soft - synthesised as samples (saw, triangle, pulse with its width, noise, the combined
;          waves; the SID's ADSR), each soft voice's samples the volume of its own AY channel
;          (written by the DMA)
; chosen by the mask at &4003 (bit 0 voice 1, bit 1 voice 2, bit 2 voice 3: set = soft):
; 0 all lazy, 7 all soft, the rest hybrids. tools/sidmodel.js does exactly this on the PC.
; (c) 2026 Cyborg Unicorn Pty Ltd
;
;   MEMORY &3FFF:LOAD"CPCSID.BIN",&4000:POKE &4003,mask:POKE &4004,song:CALL &4000
;   &4004 the song (0: the tune's own), &4005 0: no red border bars (the CPU time, on by default)
;   The stub loads TUNE.BIN itself (the firmware's cassette calls) to &0200. It doesn't return
;   (the tune and the player sit on the firmware's RAM): reset to stop.
;   CPCSID.BIN is the same for every tune: TUNE.BIN's header says where things run (made by
;   tools/mkplayer.js, or SIDXLAT on the CPC) and the stub moves the player's references there
;   (the relocation table: tools/mkrel.js), then moves each part to its place.
;
; The DMA: three rings (AY registers 8, 9, 10), each 192 x (LOAD R,volume then a slot): one
; sample every two scan lines (7812.5 Hz), three thirds of 64 (&4006 = 1 with one soft voice:
; 15625 Hz, a LOAD every line, 127 a third and its flags - see vhalf). Every channel's volume is written
;  each sample for soft voices' channels (the wave x level, to the AY's nearest step); a lazy
; channel's ring loads its envelope's volume at entries 0 and 32 of a third.
; Ring 0's slots carry the lazy voices' tone periods, the noise period and the mixer (LOAD R,v in
; place of a NOP) at the start of each third. Channel 0's interrupt at the end of each third:
; the third that just played is made again (each voice: its envelope ticked, then its 32 samples
; a half, unrolled), and the frames due counted (one each 156.25 samples). The main loop runs them
; (interrupts on): the tune's player, the voices set from the SID. Otherwise it waits (HALT).
; 3 frames behind, the soft voices' samples are left as they were for a half (at most one in 8),
; and no more than 4 frames wait (a tune too heavy for 50 a second plays slower).
; The REPEAT counts only 4095 loops (100 s): every 3840 the channels start again.
;
; Memory, as loaded: &0200 TUNE.BIN (header, tune, translation)  &4000 the stub  &4100 the code
;   &5B96 the ASIC code  RELOC the relocation table  &6000 the 6510 emulation's image  &7000 the
;   firmware's buffer while TUNE.BIN loads  &7A00-&9FFF the tables (tools/sidmodel.js).
; Running: &0000-&01FF the 6502 zero page and stack, &0F00 the stack, &D000-&DFFF the 6510
;   emulation; the rest where the header says (round the tune's own memory): the code, the
;   tables, the noise table (made at the start), the rings and IM2 vectors, the level page, the
;   ASIC code, the translated tune and its map.

            device  NOSLOT64K

TUNEFILE    equ     #0200           ; TUNE.BIN as the stub loads it (its header, the tune, its translation)
            ifndef  REARM_H
REARM_H     equ     #0F             ; (3840 loops of the rings)
            endif
; Where things run: chosen for each tune (tools/mkplayer.js, or SIDXLAT on the CPC) and put in
; TUNE.BIN's header; the stub moves the player's references to them (the relocation table, made by
; tools/mkrel.js by assembling with each one changed). These are the values it is assembled with.
            include "../build/layout.inc"
            ifndef  LAYOUT
CODE_RUN    equ     #4100           ; the code (as loaded: no copy)
TAB_PG      equ     #7A             ; the tables' first page (as loaded)
NOISEPAGE   equ     #A0             ; 8 pages of the SID's noise bytes (8-page aligned)
RING_PG     equ     #E0             ; the rings: from &xxFE of this page, 13 pages; IM2 at +12
LVLNOW      equ     #3E             ; a page: the level for each envelope top byte, at this master volume
ASICCODE    equ     #3000
XMAP_H      equ     #0A             ; the map of the translated tune: 4 pages
XCODE       equ     #1000           ; the translated tune: its map's pairs, then its code
NPAIRS      equ     1
            endif
XPAIRS      equ     XCODE
; TUNE.BIN's header: init, play, load address, length, song (words), the places above (a byte
; each: CODE_RUN / 256, TAB_PG, NOISEPAGE, RING_PG, LVLNOW, ASICCODE / 256, XMAP_H, XCODE / 256,
; NPAIRS), at +19 a mask (#FF: &4003's) and +20 a song (0: &4004's), then from +24 the moves (source, destination, length: words, a 0 length ends them);
; the tune from +HDRSIZE, then the translated tune (pairs, code)
HDR_PLACES  equ     10
HDR_MASK    equ     19              ; (#FF: the mask POKEd at &4003)
HDR_SONG    equ     20              ; (0: the song POKEd at &4004)
HDR_RATE    equ     21              ; (0: the rate POKEd at &4006; 1 7812.5 Hz, 2 15625 Hz)
HDR_MOVES   equ     24
HDRSIZE     equ     #50
RELOC       equ     #5DA0           ; the relocation table (tools/mkrel.js), to &5FFF
            ifdef   NEXT
; the Next: RING_PG's 7 pages - the DAC's ring (1024 samples, the zxnDMA streams it to the DAC at
; 15625 Hz), the voices' half planes (64 samples' AY-volume steps at every other byte: the CPC's
; loops write them), the DAC's level for each step, the IM2 vector
DACRING     equ     RING_PG * 256
PLANES      equ     (RING_PG + 4) * 256 ; voice 0 at +0, 1 at +#80, 2 at +#100
DACLV       equ     (RING_PG + 5) * 256 + #80
IM2T        equ     RING_PG + 5     ; (the vector's low byte at +#FF, its high byte at the next page's 0)
LEADN       equ     768             ; samples made ahead of the DMA
            else
RING0       equ     RING_PG * 256 + #FE
RING1       equ     RING0 + #400
RING2       equ     RING0 + #800
THIRDS      equ     RING_PG + 1     ; ring 0's first third's page (+4 ring 1, +8 ring 2)
IM2T        equ     RING_PG + 12
vq_scr      equ     (RING_PG + 4) * 256     ; 15625 Hz: the second half's odd samples made here first
                                            ; (128 bytes of the gap below ring 1: it starts at &xxFE)
            endif
TRIPAGE     equ     TAB_PG
ENVVOL      equ     TAB_PG + 1      ; +1 the triangle's
EXPSH       equ     TAB_PG + 3
VSCALE      equ     TAB_PG + 4
VOLPAGE     equ     TAB_PG + 6      ; + level (0-31)
SIDREGS     equ     #D400
SIDCHG      equ     #D420           ; the control registers' changed bits this frame (+4, +11, +18)

; a voice's variables (VX + 32 x voice)
V_PH        equ     0               ; (2) phase
V_STEP      equ     2               ; (2) its step a sample
V_ENV       equ     4               ; (2) envelope, 8.8
V_ST        equ     6               ; 0 attack, 1 decay/sustain, 2 release
V_GATE      equ     7
V_AD        equ     8
V_SR        equ     9
V_WAVE      equ     10              ; the control register's top 4 bits
V_PW        equ     11              ; the pulse width's top 8 bits
V_ON        equ     12              ; 0: silent (test bit, no wave, no frequency)
V_TRI       equ     13              ; 1: a triangle alone (a lazy voice softer)
V_LVL       equ     14              ; the level 0-31 (envelope x master volume)
V_OFFN      equ     15              ; a silent soft voice: how many of its halves are zeros
V_NPOS      equ     16              ; (2) the noise position
V_NPG       equ     18              ; its page of the noise table (&A0-&A7)
V_LAZYV     equ     19              ; a lazy voice's AY volume
V_STILL     equ     25              ; 1: its envelope at its floor, nothing to tick till the next frame

; ---- the stub, at &4000 as loaded: the settings, then everything moved to where it runs ----
            org     #4000
            jp      stub
            db      0               ; &4003 the mask
            db      0               ; &4004 the song (0: the tune's own)
            db      1               ; &4005 1: the border red while the interrupt works
            db      0               ; &4006 the soft voices' rate: 0 7812.5 Hz, 1 15625 Hz
            ifdef   NEXT
            db      0               ; &4007
st_pages:   db      0, 0, 0, 0, 0, 0, 0, 0  ; &4008 the Next: each MMU slot's 8K page (SIDXLAT puts them)
stub:
            ; the Next: TUNE.BIN and this image already in the pages SIDXLAT filled (TUNE.BIN at
            ; &0200, this at &4000 - its slot 2, already in): the eight slots mapped to them
            di
            ld      sp, #4100
            ld      hl, st_pages
            ld      e, #50
st_mmu:
            ld      bc, #243B
            out     (c), e
            ld      b, #25
            ld      a, (hl)
            out     (c), a
            inc     hl
            inc     e
            ld      a, e
            cp      #58
            jr      c, st_mmu
            else
stub:
            ; TUNE.BIN loaded by the firmware (still there: CALLed from BASIC), its 2K buffer at
            ; &7000 (free in CPCSID.BIN as loaded: after the 6510 emulation's image)
            ld      b, 8
            ld      hl, st_name
            ld      de, #7000
            call    #BC77           ; CAS IN OPEN
            ret     nc              ; (not on the disc: back to BASIC)
            ld      hl, TUNEFILE
            call    #BC83           ; CAS IN DIRECT
            push    af
            call    #BC7A           ; CAS IN CLOSE
            pop     af
            ret     nc
            di
            ld      sp, #4100       ; (its own page: &0F00 is in TUNE.BIN as loaded, not moved yet)
            endif
            ; the player's references moved to where things run: each group of the table is a place
            ; (0-8), how many times its change to add, then its count and the bytes' offsets from &4000
            ld      hl, RELOC
rl_grp:
            ld      a, (hl)
            cp      #FF
            jr      z, rl_done
            inc     hl
            ld      e, a
            ld      d, 0
            push    hl
            ld      hl, TUNEFILE + HDR_PLACES
            add     hl, de
            ld      a, (hl)         ; where it runs
            ld      hl, rl_base
            add     hl, de
            sub     (hl)            ; less where it was assembled for
            pop     hl
            ld      c, a
            ld      b, (hl)         ; times
            inc     hl
            xor     a
rl_mul:
            add     a, c
            djnz    rl_mul
            ld      c, a            ; the change
            ld      e, (hl)
            inc     hl
            ld      d, (hl)         ; the count
            inc     hl
rl_ent:
            ld      a, d
            or      e
            jr      z, rl_grp
            push    de
            ld      e, (hl)
            inc     hl
            ld      d, (hl)
            inc     hl
            push    hl
            ld      hl, #4000
            add     hl, de
            ld      a, (hl)
            add     a, c
            ld      (hl), a
            pop     hl
            pop     de
            dec     de
            jr      rl_ent
rl_done:
            ld      hl, (TUNEFILE)  ; the tune's init, play and own song, before anything moves
            ld      (st_init), hl
            ld      hl, (TUNEFILE + 2)
            ld      (st_play), hl
            ld      a, (TUNEFILE + 8)
            ld      (st_def), a
            ld      ix, TUNEFILE + HDR_MOVES ; (in the order found safe: nothing moved over what is still to move)
st_c:
            ld      l, (ix+0)
            ld      h, (ix+1)
            ld      e, (ix+2)
            ld      d, (ix+3)
            ld      c, (ix+4)
            ld      b, (ix+5)
            ld      a, b
            or      c
            jr      z, st_go
            push    hl
            or      a
            sbc     hl, de
            pop     hl
            jr      nc, st_fwd      ; to below its source: forwards
            add     hl, bc          ; above: backwards
            dec     hl
            ex      de, hl
            add     hl, bc
            dec     hl
            ex      de, hl
            lddr
            jr      st_n
st_fwd:
            ldir
st_n:
            ld      bc, 6
            add     ix, bc
            jr      st_c
st_go:
            ld      a, (TUNEFILE + HDR_MASK)    ; the header's mask and song (SIDXLAT asked them), else &4003, &4004
            cp      #FF
            jr      nz, st_m
            ld      a, (#4003)
st_m:
            ld      (cfg_mask), a
            ld      a, (TUNEFILE + HDR_SONG)
            or      a
            jr      nz, st_s
            ld      a, (#4004)
st_s:
            ld      (cfg_song), a
            ld      a, (#4005)
            ld      (cfg_border), a
            ld      a, (TUNEFILE + HDR_RATE)    ; the header's rate (1 7812.5, 2 15625), else &4006
            or      a
            jr      nz, st_r
            ld      a, (#4006)
            inc     a
st_r:
            dec     a
            ld      (cfg_rate), a
            ld      hl, (st_init)
            ld      (tune_init), hl
            ld      hl, (st_play)
            ld      (tune_play), hl
            ld      a, (st_def)
            ld      (tune_def), a
            jp      start
            ifndef  NEXT
st_name:    db      "TUNE.BIN"
            endif
st_init:    dw      0
st_play:    dw      0
st_def:     db      0
rl_base:    db      #41, #7A, #A0, #E0, #3E, #30, #0A, #10, 1   ; (the places as assembled: plain numbers, so nothing moves them)
            assert  $ <= #40FC              ; (&40FC-&40FF: the stub's stack - two pushes deep, in rl_ent)

; ---- the player (as loaded at &4100, run at CODE_RUN) ----
            org     #4100
code_stage:
            disp    CODE_RUN
code_run:
cfg_mask:   db      0
cfg_song:   db      0               ; 0 the tune's own
cfg_border: db      1               ; 1 the border red while the interrupt works
cfg_rate:   db      0               ; 1: 15625 Hz (the soft voices' samples every line)
tune_init:  dw      0
tune_play:  dw      0
tune_def:   db      0

start:
            di
            ld      sp, #0F00
            ld      a, (cfg_border)
            ld      (border), a
            ifdef   NEXT
            ; the Next: 28MHz, the DACs and TurboSound on, the border black, the first AY chosen
            ld      a, 7
            ld      e, 3
            call    nreg
            ld      a, 8
            call    nreg_rd
            or      %00001010
            ld      e, a
            ld      a, 8
            call    nreg
            xor     a
            out     (#FE), a
            ld      bc, #FFFD
            ld      a, #FF
            out     (c), a
            else
            ld      bc, #7F8D       ; both ROMs off: the 6502 sees RAM everywhere (mode 1)
            out     (c), c
            ld      bc, #7FC0       ; the main 64K
            out     (c), c
            ld      bc, #7F00       ; pens 0-3 black: the screen's RAM is the 6510's and the rings'
pens:
            out     (c), c
            ld      a, #54
            out     (c), a
            inc     c
            ld      a, c
            cp      4
            jr      c, pens
            endif
            ld      hl, 0           ; the 6502's zero page and stack cleared
            ld      de, 1
            ld      bc, #1FF
            ld      (hl), 0
            ldir
            call    reorder_decode
            ; the map of the translated tune (src/xrt.asm): cleared, then its pairs (6502 address,
            ; Z80 address) put in their slots
            ld      hl, XMAP_H * 256
            ld      de, XMAP_H * 256 + 1
            ld      bc, 4 * 256 - 1
            ld      (hl), 0
            ldir
            ld      ix, XPAIRS
            ld      a, NPAIRS
            or      a
            jr      z, st_nopair
            ld      b, a
st_pair:
            ld      a, (ix+0)
            xor     (ix+1)
            ld      l, a
st_slot:
            ld      h, XMAP_H
            ld      a, (hl)
            inc     h
            or      (hl)
            jr      z, st_put
            inc     l
            jr      st_slot
st_put:
            ld      a, (ix+1)
            ld      (hl), a
            dec     h
            ld      a, (ix+0)
            ld      (hl), a
            inc     h
            inc     h
            ld      a, (ix+2)
            ld      (hl), a
            inc     h
            ld      a, (ix+3)
            ld      (hl), a
            ld      de, 4
            add     ix, de
            djnz    st_pair
st_nopair:
            ; the voices
            ld      hl, VX
            ld      de, VX + 1
            ld      bc, 32 * 3 - 1
            ld      (hl), 0
            ldir
            ld      a, 2
            ld      (VX + V_ST), a
            ld      (VX + 32 + V_ST), a
            ld      (VX + 64 + V_ST), a
            ld      a, NOISEPAGE
            ld      (VX + V_NPG), a
            ld      (VX + 32 + V_NPG), a
            ld      (VX + 64 + V_NPG), a
            call    mk_noise
            ; the soft voices: how many
            call    set_mask
            call    mk_lvl
            ; the tune's init (A = song - 1)
            ld      a, (cfg_song)
            or      a
            jr      nz, st_song
            ld      a, (tune_def)
st_song:
            dec     a
            ld      hl, (tune_init)
            call    x_exec          ; (the translated tune)
            ; the AY quiet, the rings made, all three thirds filled, the DMA on
            call    psg_quiet
            ifdef   NEXT
            call    mk_next         ; the planes and the DAC's ring silent, the DAC's levels
            ld      hl, isr
            ld      a, l
            ld      (IM2T * 256 + #FF), a
            ld      a, h
            ld      ((IM2T + 1) * 256), a
            ld      a, IM2T
            ld      i, a
            im      2
            call    ASICCODE        ; the zxnDMA streaming the ring to the DAC
            call    nfill
            ei
            jr      main
            else
            call    mk_rings
            xor     a
            ld      (third), a
            call    fill
            call    fill
            call    fill
            ld      hl, isr_none
            ld      (IM2T * 256 + #F0), hl
            ld      (IM2T * 256 + #F2), hl
            ld      (IM2T * 256 + #F6), hl
            ld      hl, isr
            ld      (IM2T * 256 + #F4), hl
            ld      a, IM2T
            ld      i, a
            im      2
            call    ASICCODE
            ei
            endif
; the main loop: the frames the interrupt says are due (the tune's player and the voices set),
; with the interrupts on - a fill can come in at any time
main:
            ld      a, (frames_due)
            or      a
            jr      nz, mn_frame
            ld      hl, (idles)     ; (a count, for testing: how often there was nothing to do)
            inc     hl
            ld      (idles), hl
            halt
            jr      main
mn_frame:
            di
            ld      hl, frames_due
            dec     (hl)
            ei
            ld      hl, (frames_run)
            inc     hl
            ld      (frames_run), hl
            call    frame
            jr      main

isr_none:
            ei
            reti
; channel 0 at the end of a third: the third that has just played made again
isr:
            push    af
            push    bc
            push    de
            push    hl
            push    ix
            push    iy
            ifdef   NEXT
            call    nfill
            else
            call    fill
            endif
            pop     iy
            pop     ix
            pop     hl
            pop     de
            pop     bc
            pop     af
            ei
            reti

            ifdef   NEXT
; ---- nfill (the Next): from the ULA's interrupt (50 a second) - halves of 64 samples made
; until LEADN samples are ahead of the zxnDMA's place in the DAC's ring ----
nfill:
            ld      hl, (fills)
            inc     hl
            ld      (fills), hl
            ld      a, (border)
            or      a
            jr      z, nf_lp
            ld      a, 2
            out     (#FE), a        ; (the border red while it works)
nf_lp:
            call    dma_pos
            ex      de, hl
            ld      hl, (wpos)
            or      a
            sbc     hl, de
            ld      a, h
            and     3
            ld      h, a            ; ahead: what is made and not yet played (0-1023)
            push    hl
            ld      bc, 960
            or      a
            sbc     hl, bc
            pop     hl
            jr      c, nf_ok
            ; (more than is ever made ahead: the DMA got past what was made - start again from it)
            ld      hl, 63
            add     hl, de
            ld      a, l
            and     #C0
            ld      l, a
            ld      a, h
            and     3
            ld      h, a
            ld      (wpos), hl
            jr      nf_lp
nf_ok:
            ld      de, LEADN
            or      a
            sbc     hl, de
            jr      nc, nf_done
            call    nhalf
            jr      nf_lp
nf_done:
            ld      a, (border)
            or      a
            ret     z
            xor     a
            out     (#FE), a
            ret
; dma_pos: HL = the zxnDMA's place in the DAC's ring (0-1023): its port A address, read back
dma_pos:
            ld      a, #A7          ; the read sequence (the mask: port A's address, low and high)
            out     (#6B), a
            in      a, (#6B)
            ld      l, a
            in      a, (#6B)
            sub     high DACRING
            and     3
            ld      h, a
            ret

; nhalf: a half (64 samples, 4.1 ms): the frames due counted, each voice's envelope ticked and
; its half made (a soft voice: its plane, both passes; a lazy voice: its AY volume), the planes
; mixed into the DAC's ring at wpos
nhalf:
            ld      hl, (frame_acc) ; 128 a half; a frame each 625 (312.5 samples x 2)
            ld      de, 128
            add     hl, de
nh_fr:
            ld      de, 625
            or      a
            sbc     hl, de
            jr      c, nh_nofr
            ld      a, (frames_due) ; (at most 4 due: a tune too heavy plays slower)
            cp      4
            jr      nc, nh_fr
            inc     a
            ld      (frames_due), a
            jr      nh_fr
nh_nofr:
            add     hl, de
            ld      (frame_acc), hl
            ld      ix, VX
            ld      iy, PLANES
            ld      a, (cfg_mask)
            ld      (mbits), a
            ld      b, 3
nh_v:
            push    bc
            call    tick_v
            ld      a, (mbits)
            rrca
            ld      (mbits), a
            jr      nc, nh_lazy
            call    vhalf
            jr      nh_next
nh_lazy:
            ld      a, (ix+V_NUM)
            add     a, 8
            ld      c, (ix+V_LAZYV)
            call    psg
nh_next:
            pop     bc
            ld      de, 32
            add     ix, de
            ld      de, #80
            add     iy, de
            djnz    nh_v
            ; the mix: each sample, the three planes' steps (0-15) through the DAC's levels, added
            ; (a lazy voice's plane is all 0: level 0)
            ld      hl, (wpos)
            ld      de, DACRING
            add     hl, de
            ex      de, hl
            ld      hl, PLANES
            ld      b, high DACLV
            ld      a, 64
            ld      ixl, a
nh_mx:
            ld      a, (hl)
            or      #80
            ld      c, a
            ld      a, (bc)
            ld      (de), a
            set     7, l
            ld      a, (hl)
            or      #80
            ld      c, a
            ld      a, (bc)
            ex      de, hl
            add     a, (hl)
            ld      (hl), a
            ex      de, hl
            res     7, l
            inc     h
            ld      a, (hl)
            or      #80
            ld      c, a
            ld      a, (bc)
            ex      de, hl
            add     a, (hl)
            ld      (hl), a
            ex      de, hl
            dec     h
            inc     l
            inc     l
            inc     de
            dec     ixl
            jr      nz, nh_mx
            ld      hl, (wpos)
            ld      de, 64
            add     hl, de
            ld      a, h
            and     3
            ld      h, a
            ld      (wpos), hl
            ret

; mk_next: the DAC's ring and the planes silent, the DAC's level for each AY step
mk_next:
            ld      hl, DACRING
            ld      de, DACRING + 1
            ld      bc, 6 * 256 - 1
            ld      (hl), 0
            ldir
            ld      hl, daclv_t
            ld      de, DACLV
            ld      bc, 16
            ldir
            ld      hl, 0
            ld      (wpos), hl
            ret
; each AY volume step as a DAC level: the AY's own curve (its measured volumes), 0-85, so three
; voices together reach 255
daclv_t:    db      0, 1, 2, 2, 3, 5, 7, 11, 13, 22, 30, 38, 48, 60, 72, 85
wpos:       dw      0               ; where the next half goes in the DAC's ring (0-1023, x 64)

; nreg: NextReg A = E;  nreg_rd: A = NextReg A
nreg:
            ld      bc, #243B
            out     (c), a
            inc     b
            out     (c), e
            ret
nreg_rd:
            ld      bc, #243B
            out     (c), a
            inc     b
            in      a, (c)
            ret

            else
; ---- fill: the frames due, then the third (third) made again ----
fill:
            ld      a, (third)      ; the rings just ended (their LOOP): every 3840 times (94 s,
            cp      2               ; inside the REPEAT's 4095) the DMA started from the top again
            jr      nz, fi_go
            ld      hl, (loops)
            inc     hl
            ld      a, h
            cp      REARM_H
            jr      c, fi_lp
            call    dma_rearm
            ld      hl, (rearms)
            inc     hl
            ld      (rearms), hl
            ld      hl, 0
fi_lp:
            ld      (loops), hl
fi_go:
            ld      hl, (fills)     ; (a count, for testing)
            inc     hl
            ld      (fills), hl
            ld      a, (border)
            or      a
            jr      z, fi_nb
            ld      bc, #7F10       ; the border red while working (CPU time, to see)
            out     (c), c
            ld      c, #4C
            out     (c), c
fi_nb:
            ld      hl, (frame_acc) ; 256 a third; a frame each 625 (156.25 samples x 4)
            inc     h
fi_fr:
            ld      de, 625
            or      a
            sbc     hl, de
            jr      c, fi_nofr
            ld      a, (frames_due) ; (at most 4 due: a tune too heavy for 50 a second plays
            cp      4               ; slower, not ever further behind)
            jr      nc, fi_fr
            inc     a
            ld      (frames_due), a
            jr      fi_fr
fi_nofr:
            add     hl, de
            ld      (frame_acc), hl
            ld      a, (cfg_rate)
            or      a
            jp      nz, fi_l15
            ; ring 0's slots: the lazy registers (LOAD R,v), the rest NOP (&4000), the end kept
            ld      a, (third)
            add     a, THIRDS
            ld      h, a
            ld      l, 2
            ld      a, (nlazyr)
            ld      b, a
            ld      de, lazyr
            or      a
            jr      z, fi_nop
fi_lr:
            ld      a, (de)         ; value
            inc     de
            ld      (hl), a
            inc     l
            ld      a, (de)         ; register
            inc     de
            ld      (hl), a
            inc     l
            inc     l
            inc     l
            djnz    fi_lr
fi_nop:
            ; NOPs from here up to where last time's loads ended (slots after are always NOPs)
            ld      a, (third)
            ld      de, nopend
            add     a, e
            ld      e, a
            adc     a, d
            sub     e
            ld      d, a
            ld      a, (de)
            ld      c, a
            ld      a, l
            ld      (de), a
fi_n1:
            ld      a, l
            cp      c
            jr      nc, fi_half
            ld      (hl), 0
            inc     l
            ld      (hl), #40
            inc     l
            inc     l
            inc     l
            jr      fi_n1
            jr      fi_half
fi_l15:
            ; 15625 Hz (no slots): the lazy registers' loads in a lazy voice's ring, entries 1 on
            ; (its in-between entries are NOPs); with no lazy voice, none needed
            ld      a, (host)
            cp      #FF
            jr      z, fi_half
            ld      b, a
            ld      a, (third)
            add     a, THIRDS
            add     a, b
            ld      h, a
            ld      l, 2
            ld      a, (nlazyr)
            ld      b, a
            ld      de, lazyr
            or      a
            jr      z, fi_q0
fi_q1:
            ld      a, (de)
            inc     de
            ld      (hl), a
            inc     l
            ld      a, (de)
            inc     de
            ld      (hl), a
            inc     l
            djnz    fi_q1
fi_q0:
            ld      a, (third)
            ld      de, nopend15
            add     a, e
            ld      e, a
            adc     a, d
            sub     e
            ld      d, a
            ld      a, (de)
            ld      c, a
            ld      a, l
            ld      (de), a
fi_q2:
            ld      a, l
            cp      c
            jr      nc, fi_half
            ld      (hl), 0
            inc     l
            ld      (hl), #40
            inc     l
            jr      fi_q2
fi_half:
            xor     a
            ld      (half), a
fi_h1:
            ; each voice in turn: its envelope's tick, then its ring's 32 entries for this half
            ld      ix, VX
            ld      a, (third)
            add     a, THIRDS
            ld      iyh, a
            ld      a, (half)
            rrca
            ld      iyl, a          ; IY: ring 0's first entry for this half (+4 pages a ring)
            ld      a, (cfg_mask)
            ld      (mbits), a
            ; 3 or more frames behind: the soft voices' rings left as they are this half (their
            ; last samples again) so the frames catch up - at most one half in 8 (always behind,
            ; a tune just plays slower)
            xor     a
            ld      (skipping), a
            ld      hl, skipgap
            or      (hl)
            jr      z, fv_may
            dec     (hl)
            jr      fv_all
fv_may:
            ld      a, (frames_due) ; (exactly 3: a lag it can make up; at the cap of 4 the
            cp      3               ; tune can't keep up at all, and repeats would only chop it)
            jr      nz, fv_all
            ld      (hl), 7
            ld      a, #FF
            ld      (skipping), a
            ld      hl, (skips)
            inc     hl
            ld      (skips), hl
fv_all:
            ld      b, 3
fv_loop:
            push    bc
            call    tick_v
            ld      a, (mbits)
            rrca
            ld      (mbits), a
            jr      nc, fv_lazy
            ld      a, (skipping)
            or      a
            jr      nz, fv_next
            call    vhalf
            jr      fv_next
fv_lazy:
            ld      a, (ix+V_LAZYV) ; lazy: its ring loads its volume once a half (entry 0 or 32)
            ld      (iy+0), a
fv_next:
            pop     bc
            ld      de, 32
            add     ix, de
            ld      a, iyh
            add     a, 4
            ld      iyh, a
            djnz    fv_loop
            ld      a, (half)
            xor     1
            ld      (half), a
            jr      nz, fi_h1
            ld      a, (third)      ; the next third
            inc     a
            cp      3
            jr      c, fi_t
            xor     a
fi_t:
            ld      (third), a
            ld      a, (border)
            or      a
            ret     z
            ld      bc, #7F10
            out     (c), c
            ld      c, #54
            out     (c), c
            ret

            endif
; ---- tick_v: a voice's envelope stepped, its level and lazy volume set (IX the voice) ----
tick_v:
            ld      a, (ix+V_STILL) ; at its floor (sustain, or 0 in release) since the last frame
            or      a
            ret     nz
            ld      l, (ix+V_ENV)
            ld      h, (ix+V_ENV+1)
            ld      a, (ix+V_ST)
            or      a
            jr      nz, tv_dr
            ld      a, (ix+V_AD)    ; attack: up by the attack's step
            rrca
            rrca
            rrca
            and     #1E
            add     a, #40          ; (&7B40: the steps unshifted)
            ld      c, a
            ld      b, ENVVOL
            ld      a, (bc)
            ld      e, a
            inc     c
            ld      a, (bc)
            ld      d, a
            add     hl, de
            jr      c, tv_top
            ld      a, h
            cp      #FF
            jr      c, tv_set
tv_top:
            ld      hl, #FF00
            ld      (ix+V_ST), 1
            jr      tv_set
tv_dr:
            ; decay (to the sustain) or release (to 0): down by the step >> the level's shift
            ld      b, 0            ; the floor (high byte)
            dec     a
            jr      nz, tv_rel
            ld      a, (ix+V_SR)    ; sustain x 17
            and     #F0
            ld      b, a
            rrca
            rrca
            rrca
            rrca
            add     a, b
            ld      b, a
            ld      a, (ix+V_AD)
            jr      tv_r1
tv_rel:
            ld      a, (ix+V_SR)
tv_r1:
            and     15
            add     a, a
            ld      c, a
            ld      e, h
            ld      d, EXPSH
            ld      a, (de)         ; &40 + the shift x 32
            add     a, c
            ld      e, a
            ld      d, ENVVOL
            ld      a, (de)
            ld      c, a
            inc     e
            ld      a, (de)
            ld      d, a
            ld      e, c            ; DE = the step, shifted
            or      a
            sbc     hl, de
            jr      c, tv_floor
            ld      a, h
            cp      b
            jr      nc, tv_set
tv_floor:
            ld      h, b
            ld      l, 0
            ld      (ix+V_STILL), 1
tv_set:
            ld      (ix+V_ENV), l
            ld      (ix+V_ENV+1), h
            ld      l, h            ; the level: LVLNOW[env's top byte] (the master volume's)
            ld      h, LVLNOW
            ld      a, (hl)
            ld      (ix+V_LVL), a
            ; a lazy voice's volume
            ld      l, a
            ld      a, (ix+V_TRI)
            add     a, ENVVOL
            ld      h, a
            ld      a, (ix+V_ON)
            or      a
            ld      a, (hl)
            jr      nz, tv_on
            xor     a
tv_on:
            ld      (ix+V_LAZYV), a
            ret

; mk_noise: NOISE (&A000-&A7FF), the SID's noise: its 23-bit shift register (C:H:L) clocked
; 2048 times from &7FFFF8, each time the output byte from bits 22, 20, 16, 13, 11, 7, 4, 2
mk_noise:
            ld      c, #7F
            ld      hl, #FFF8
            ld      de, NOISEPAGE * 256
mn_l:
            ld      a, c
            rlca
            rlca                    ; bit 22 -> bit 0
            ld      b, a
            ld      a, c
            rrca                    ; bit 17 -> bit 0
            xor     b
            rrca                    ; the new bit -> carry
            rl      l
            rl      h
            rl      c
            res     7, c
            ld      b, 0
            bit     6, c            ; 22
            jr      z, $ + 4
            set     7, b
            bit     4, c            ; 20
            jr      z, $ + 4
            set     6, b
            bit     0, c            ; 16
            jr      z, $ + 4
            set     5, b
            bit     5, h            ; 13
            jr      z, $ + 4
            set     4, b
            bit     3, h            ; 11
            jr      z, $ + 4
            set     3, b
            bit     7, l            ; 7
            jr      z, $ + 4
            set     2, b
            bit     4, l            ; 4
            jr      z, $ + 4
            set     1, b
            bit     2, l            ; 2
            jr      z, $ + 4
            set     0, b
            ld      a, b
            ld      (de), a
            inc     de
            ld      a, d
            cp      NOISEPAGE + 8
            jr      c, mn_l
            ret

; mk_lvl: LVLNOW for the master volume (mvol): VSCALE[mvol x 32 + top byte >> 3]
mk_lvl:
            ld      a, (mvol)
            ld      c, a
            rrca
            rrca
            rrca
            and     #E0
            ld      e, a            ; (master & 7) x 32
            ld      a, c
            srl     a
            srl     a
            srl     a
            add     a, VSCALE
            ld      d, a
            ld      hl, LVLNOW * 256
            ld      c, 32
ml_g:
            ld      a, (de)
            inc     e
            ld      b, 8
ml_b:
            ld      (hl), a
            inc     l
            djnz    ml_b
            dec     c
            jr      nz, ml_g
            ret

inc_of:                             ; A = rate x 2 -> DE = env_inc[rate]
            push    hl
            ld      l, a
            ld      h, 0
            ld      de, env_inc
            add     hl, de
            ld      e, (hl)
            inc     hl
            ld      d, (hl)
            pop     hl
            ret

; vhalf: a soft voice's half. At 15625 Hz the entries are a line apart: the loops' 32 samples
; (every other entry) twice - the even entries from half a step back (phase and noise position:
; the state then put back), then the odd ones from where it is (the state kept)
vhalf:
            ifndef  NEXT            ; (the Next: always 15625 Hz)
            ld      a, (cfg_rate)
            or      a
            jp      z, voice_half
            endif
            ld      l, (ix+V_PH)
            ld      h, (ix+V_PH+1)
            push    hl
            ld      e, (ix+V_STEP)
            ld      d, (ix+V_STEP+1)
            srl     d
            rr      e               ; step / 2
            or      a
            sbc     hl, de
            ld      (ix+V_PH), l
            ld      (ix+V_PH+1), h
            ld      l, (ix+V_NPOS)
            ld      h, (ix+V_NPOS+1)
            push    hl
            ld      a, (ix+V_NPG)
            push    af
            srl     d
            rr      e
            srl     d
            rr      e
            srl     d
            rr      e
            srl     d
            rr      e               ; step / 32: half the noise's step
            or      a
            sbc     hl, de
            jr      nc, vq_1
            ld      a, (ix+V_NPG)
            dec     a
            and     7
            or      NOISEPAGE
            ld      (ix+V_NPG), a
vq_1:
            ld      (ix+V_NPOS), l
            ld      (ix+V_NPOS+1), h
            ld      a, (ix+V_OFFN)
            push    af
            call    voice_half
            pop     af
            ld      (ix+V_OFFN), a
            pop     af
            ld      (ix+V_NPG), a
            pop     hl
            ld      (ix+V_NPOS), l
            ld      (ix+V_NPOS+1), h
            pop     hl
            ld      (ix+V_PH), l
            ld      (ix+V_PH+1), h
            ifndef  NEXT
            ld      a, iyl
            or      a
            jr      nz, vq_h1
            endif
            inc     iyl
            inc     iyl
            call    voice_half
            dec     iyl
            dec     iyl
            ret
            ifndef  NEXT
vq_h1:
            ; (the second half: its last odd entry is the third's flags - the odd samples made in
            ; vq_scr, the first 31 copied to the ring, so the flags are never written over)
            push    iy
            ld      iy, vq_scr
            call    voice_half
            pop     iy
            push    iy
            pop     de
            ld      e, #82
            ld      hl, vq_scr
            ld      b, 31
vq_cp:
            ld      a, (hl)
            ld      (de), a
            inc     l
            inc     l
            inc     l
            inc     l
            inc     e
            inc     e
            inc     e
            inc     e
            djnz    vq_cp
            ret
            endif

; voice_half: IX the voice, IY its ring: 32 samples' volumes
voice_half:
            ld      l, (ix+V_PH)
            ld      h, (ix+V_PH+1)
            ld      e, (ix+V_STEP)
            ld      d, (ix+V_STEP+1)
            ld      a, (ix+V_LVL)
            add     a, VOLPAGE
            ld      b, a            ; the level's table page
            ld      a, (ix+V_ON)
            or      a
            jr      z, vh_off
            ld      (ix+V_OFFN), 0
            ld      a, (ix+V_WAVE)
            bit     3, a
            jp      nz, vh_noise
            add     a, a            ; waves 0-7: vh_tab's routine (HL kept)
            push    hl
            add     a, low vh_tab
            ld      l, a
            adc     a, high vh_tab
            sub     l
            ld      h, a
            ld      a, (hl)
            inc     hl
            ld      h, (hl)
            ld      l, a
            ex      (sp), hl
            ret
vh_tab:     dw      vh_const, vh_tri, vh_saw, vh_sawtri, vh_pulse, vh_ptri, vh_psaw, vh_psawtri
vh_const:                           ; no wave: the full level throughout
            ld      c, 255
            ld      a, (bc)
            call    vz_zero
            jr      vh_ph32
vh_sawtri:
            call    vs_sawtri
            jr      vh_x
vh_ptri:
            ld      a, (ix+V_PW)
            push    ix
            ld      ixl, a
            call    vs_ptri
            pop     ix
            jr      vh_x
vh_psaw:
            ld      a, (ix+V_PW)
            push    ix
            ld      ixl, a
            call    vs_psaw
            pop     ix
            jr      vh_x
vh_psawtri:
            ld      a, (ix+V_PW)
            push    ix
            ld      ixl, a
            call    vs_psawtri
            pop     ix
            jr      vh_x
vh_saw:
            call    vs_saw
            jr      vh_x
vh_tri:
            call    vs_tri
            jr      vh_x
vh_off:
            ; silent: zeros until all six of its ring's halves have them, then only the phase
            ld      a, (ix+V_OFFN)
            cp      6
            jr      nc, vh_ph32
            inc     a
            ld      (ix+V_OFFN), a
            xor     a
            call    vz_zero
vh_ph32:
            ex      de, hl          ; the phase on 32 steps
            add     hl, hl
            add     hl, hl
            add     hl, hl
            add     hl, hl
            add     hl, hl
            add     hl, de
            jr      vh_x
vh_pulse:
            ld      c, 255          ; the high volume: VOL[level][255]
            ld      a, (bc)
            ld      b, a
            ld      c, (ix+V_PW)
            call    vs_pulse
vh_x:
            ld      (ix+V_PH), l
            ld      (ix+V_PH+1), h
            ret

; vh_noise: the phase moved on 32 steps; the noise position by step/16 a sample (vs_noise)
vh_noise:
            push    de
            ex      de, hl
            add     hl, hl
            add     hl, hl
            add     hl, hl
            add     hl, hl
            add     hl, hl          ; 32 x step
            add     hl, de
            ld      (ix+V_PH), l
            ld      (ix+V_PH+1), h
            pop     de
            srl     d
            rr      e
            srl     d
            rr      e
            srl     d
            rr      e
            srl     d
            rr      e               ; step / 16
            ld      l, (ix+V_NPOS)
            ld      h, (ix+V_NPOS+1)
            ld      a, (ix+V_NPG)
            ld      c, b            ; the level's page
            push    ix
            ld      ixl, a
            ld      ixh, c
            ld      b, a
            call    vs_noise
            ld      a, ixl
            pop     ix
            ld      (ix+V_NPG), a
            ld      (ix+V_NPOS), l
            ld      (ix+V_NPOS+1), h
            ret

            include "../build/synth.inc"
            include "xrt.asm"

; ---- frame: the tune's player once, then the voices from the SID's registers ----
frame:
            xor     a
            ld      hl, (tune_play)
            call    x_exec
            exx                     ; (the emulation returns in the other bank)
            ld      a, (SIDREGS + 24)
            and     15
            ld      (mvol), a
            ld      hl, lastmvol
            cp      (hl)
            ld      (hl), a
            call    nz, mk_lvl      ; (the levels again when the master volume changes)
            ld      a, #3F
            ld      (mixer), a
            xor     a
            ld      (nlazyn), a
            ld      hl, lazyn
            ld      (lazyp), hl
            ld      ix, VX
            ld      iy, SIDREGS
            ld      b, 0
fr_v:
            push    bc
            call    voice_set
            pop     bc
            ld      de, 32
            add     ix, de
            ld      de, 7
            add     iy, de
            inc     b
            ld      a, b
            cp      3
            jr      c, fr_v
            ld      a, (mixer)      ; the mixer and the noise period last
            ld      c, 7
            call    lazy_reg
            ld      a, (np)
            ld      c, 6
            call    lazy_reg
            ifdef   NEXT
            ld      hl, lazyn       ; the Next: the lazy registers straight to the AY (interrupts
            ld      a, (nlazyn)     ; off for each: the interrupt writes the AY too)
            or      a
            ret     z
            ld      b, a
fr_ay:
            ld      c, (hl)
            inc     hl
            ld      a, (hl)
            inc     hl
            di
            call    psg
            ei
            djnz    fr_ay
            ret
            endif
            di                      ; the new list in place for the next fill
            ld      hl, lazyn
            ld      de, lazyr
            ld      bc, 16
            ldir
            ld      a, (nlazyn)
            ld      (nlazyr), a
            ei
            ret

; IX the voice, IY its SID registers, B its number
voice_set:
            ld      (ix+V_STILL), 0 ; (its envelope ticks again: this frame may change it)
            ld      a, (iy+4)       ; control
            ld      c, a
            ; its changes this frame (gate retriggered: changed bit 0, gate on and on before)
            push    bc
            ld      a, b
            add     a, a
            add     a, a
            add     a, a
            sub     b               ; 7 x voice
            add     a, #24          ; its control register's changes (&D424 + 7 x voice)
            ld      l, a
            ld      h, SIDCHG / 256
            ld      a, (hl)
            ld      (hl), 0
            pop     bc
            ld      d, a            ; the changed bits
            ld      a, c
            and     1
            cp      (ix+V_GATE)
            jr      nz, vs_gate
            bit     0, d
            jr      z, vs_g2
            or      a
            jr      z, vs_g2
vs_gate:
            ld      (ix+V_GATE), a
            or      a
            ld      a, 2
            jr      z, vs_st
            xor     a
vs_st:
            ld      (ix+V_ST), a
vs_g2:
            ld      a, (iy+5)
            ld      (ix+V_AD), a
            ld      a, (iy+6)
            ld      (ix+V_SR), a
            ld      a, c
            rrca
            rrca
            rrca
            rrca
            and     15
            ld      (ix+V_WAVE), a
            cp      1
            ld      a, 0
            jr      nz, vs_t
            inc     a
vs_t:
            ld      (ix+V_TRI), a
            ld      a, (iy+3)       ; pulse width: its top 8 bits
            and     15
            ld      e, a
            ld      a, (iy+2)
            and     #F0
            or      e
            rrca
            rrca
            rrca
            rrca
            ld      (ix+V_PW), a
            ld      l, (iy+0)
            ld      h, (iy+1)       ; F
            ; on: not the test bit, a wave, a frequency
            ld      a, h
            or      l
            jr      z, vs_off
            bit     3, c
            jr      nz, vs_off
            ld      a, c
            and     #F0
            jr      z, vs_off
            ld      a, 1
            jr      vs_on
vs_off:
            xor     a
vs_on:
            ld      (ix+V_ON), a
            ; the phase step: F x KSTEP >> 16 (worked out again only when F changes)
            ld      a, l
            cp      (ix+V_LASTF)
            jr      nz, vs_newf
            ld      a, h
            cp      (ix+V_LASTF+1)
            jr      z, vs_samef
vs_newf:
            ld      (ix+V_LASTF), l
            ld      (ix+V_LASTF+1), h
            ld      (ix+V_PERV), 0  ; (the period too: 0 = to be worked out)
            ld      (ix+V_PERV+1), 0
            push    hl              ; the step: (F >> 1) - (F >> 7)
            ld      d, h
            ld      e, l
            srl     d
            rr      e               ; F >> 1
            ld      a, l
            rla
            ld      a, h
            rla
            ld      l, a
            ld      a, 0
            rla
            ld      h, a            ; F >> 7
            ex      de, hl
            or      a
            sbc     hl, de
            ld      (ix+V_STEP), l
            ld      (ix+V_STEP+1), h
            pop     hl
vs_samef:
            ; lazy voices: the AY's tone or noise
            ld      a, (cfg_mask)
            inc     b
vs_bit:
            rrca
            djnz    vs_bit
            ret     c               ; soft
            ld      a, h
            or      l
            jr      z, vs_zero
            bit     7, c
            jr      nz, vs_lnoise
            ; tone: the period 1064283 / F (rounded), 1 - 4095; the mixer's tone bit on
            ld      e, (ix+V_PERV)  ; worked out before for this F?
            ld      d, (ix+V_PERV+1)
            ld      a, d
            or      e
            jr      z, vs_div
            ex      de, hl
            jr      vs_per
vs_div:
            call    period          ; HL = the period
            ld      (ix+V_PERV), l
            ld      (ix+V_PERV+1), h
            jr      vs_per
vs_lnoise:
            ; noise: its period the tone's / 8 (rounded), 1 - 31, the mixer's noise bit on, no tone
            push    hl
            call    period
            ld      de, 4
            add     hl, de
            srl     h
            rr      l
            srl     h
            rr      l
            srl     h
            rr      l
            ld      a, h
            or      a
            jr      nz, vn_max
            ld      a, l
            cp      32
            jr      c, vn_ok
vn_max:
            ld      a, 31
vn_ok:
            or      a
            jr      nz, vn_ok2
            inc     a
vn_ok2:
            ld      (np), a
            pop     hl
            ld      a, (ix+V_NUM)
            ld      b, a
            ld      a, #F7          ; noise bit (3 + voice) clear
vn_b:
            dec     b
            jp      m, vn_c
            rlca
            jr      vn_b
vn_c:
            ld      b, a
            ld      a, (mixer)
            and     b
            ld      (mixer), a
            ld      hl, 0           ; no tone
            jr      vs_regs
vs_zero:
            ld      hl, 0
            jr      vs_regs
vs_per:
            ; HL the period: 1 - 4095
            ld      a, h
            cp      16
            jr      c, vs_p1
            ld      hl, 4095
vs_p1:
            ld      a, h
            or      l
            jr      nz, vs_p2
            inc     l
vs_p2:
            ld      a, (ix+V_NUM)
            ld      b, a
            ld      a, #FE          ; tone bit (voice) clear
vt_b:
            dec     b
            jp      m, vt_c
            rlca
            jr      vt_b
vt_c:
            ld      b, a
            ld      a, (mixer)
            and     b
            ld      (mixer), a
vs_regs:
            ; the tone period's two registers (2 x voice, 2 x voice + 1)
            ld      a, (ix+V_NUM)
            add     a, a
            ld      c, a
            ld      a, l
            push    hl
            call    lazy_reg
            pop     hl
            inc     c
            ld      a, h
            jp      lazy_reg

; lazy_reg: register C = A, added to the list for ring 0's slots
lazy_reg:
            ld      hl, (lazyp)
            ld      (hl), a
            inc     hl
            ld      (hl), c
            inc     hl
            ld      (lazyp), hl
            ld      hl, nlazyn
            inc     (hl)
            ret

; period: HL = F (not 0) -> HL = the AY period, 1 - 4095: F normalised (n shifts left till
; bit 15), the reciprocal of its next 9 bits from the table (1064283 x 64 / Fn), shifted by n - 6
period:
            ld      b, 0            ; n
pd_n:
            bit     7, h
            jr      nz, pd_1
            add     hl, hl
            inc     b
            jr      pd_n
pd_1:
            ld      d, h            ; the index: (Fn >> 6) & 511 = bit 14, then bits 13-6
            ld      e, l
            sla     e
            rl      d
            sla     e
            rl      d               ; D = bits 13-6
            ld      e, d
            ld      a, h
            and     #40
            rlca
            rlca                    ; bit 14 -> bit 0
            ld      d, a
            ifdef   NEXT
            ld      hl, recip_next  ; (the Next's AY: 1.75MHz)
            else
            ld      hl, recip
            endif
            add     hl, de
            add     hl, de
            ld      e, (hl)
            inc     hl
            ld      d, (hl)
            ex      de, hl          ; HL = the reciprocal
            ld      a, b
            sub     6
            jr      c, pd_right
            jr      z, pd_clamp
pd_left:
            add     hl, hl
            jr      c, pd_max
            dec     a
            jr      nz, pd_left
            jr      pd_clamp
pd_right:
            neg
pd_r1:
            srl     h
            rr      l
            dec     a
            jr      nz, pd_r1
pd_clamp:
            ld      a, h
            cp      16
            jr      c, pd_x
pd_max:
            ld      hl, 4095
pd_x:
            ld      a, h
            or      l
            ret     nz
            inc     l
            ret

; mul16: HL x DE -> DE = the top 16 bits of the 32-bit product
mul16:
            ld      b, h
            ld      c, l            ; BC = a
            ld      hl, 0           ; the high word
            ld      a, 16
            push    ix
            ld      ix, 0           ; the low word
m16_l:
            add     ix, ix
            adc     hl, hl
            rl      e
            rl      d
            jr      nc, m16_n
            add     ix, bc
            jr      nc, m16_n
            inc     hl
m16_n:
            dec     a
            jr      nz, m16_l
            ex      de, hl
            pop     ix
            ret

; div24_r: (A:HL + DE/2) / DE -> HL (rounded, &FFFF if larger); DE the divisor (not 0)
div24_r:
            push    bc
            ld      c, a            ; C:HL the dividend
            ld      a, d            ; + DE / 2
            srl     a
            ld      b, a
            ld      a, e
            rra
            add     a, l
            ld      l, a
            ld      a, h
            adc     a, b
            ld      h, a
            jr      nc, d24_1
            inc     c
d24_1:
            push    ix
            ld      ix, 0           ; the remainder
            ld      b, 24
d24_l:
            add     hl, hl          ; the dividend's top bit out ...
            rl      c
            push    hl
            push    ix
            pop     hl
            adc     hl, hl          ; ... into the remainder
            jr      c, d24_big      ; (17 bits: larger than any divisor)
            or      a
            sbc     hl, de
            jr      nc, d24_take
            add     hl, de
            push    hl
            pop     ix
            pop     hl
            jr      d24_n
d24_big:
            or      a
            sbc     hl, de
d24_take:
            push    hl
            pop     ix
            pop     hl
            inc     l               ; this quotient bit 1
d24_n:
            djnz    d24_l
            ld      a, c            ; the quotient's top byte: too big for 16 bits
            or      a
            jr      z, d24_x
            ld      hl, #FFFF
d24_x:
            pop     ix
            pop     bc
            ret

; set_mask: how many soft voices
set_mask:
            ld      a, (cfg_mask)
            and     7
            ld      (cfg_mask), a
            ld      c, a
            ld      b, 0            ; count
            ld      a, c
sm_c:
            or      a
            jr      z, sm_n
            srl     a
            jr      nc, sm_c
            inc     b
            jr      sm_c
sm_n:
            ld      a, b
            ld      (nsoft), a
            ; (15625 Hz as asked, any voices soft: two or three soft take most of a stock Plus's
            ; CPU, so the tune plays slower there; a faster Z80 keeps up)
            ; 15625 Hz: the first lazy voice's ring takes the lazy registers' loads (#FF: none)
            ld      a, (cfg_mask)
            ld      b, 0
sm_h:
            rrca
            jr      nc, sm_hf
            ld      c, a
            inc     b
            ld      a, b
            cp      3
            ld      a, c
            jr      c, sm_h
            ld      a, #FF
            jr      sm_hs
sm_hf:
            ld      a, b
            add     a, a
            add     a, a
sm_hs:
            ld      (host), a
            ; each voice's number (for the mixer)
            xor     a
            ld      (VX + V_NUM), a
            inc     a
            ld      (VX + 32 + V_NUM), a
            inc     a
            ld      (VX + 64 + V_NUM), a
            ret

            ifndef  NEXT
; ---- the rings: REPEAT 4095, 192 x (LOAD R,0 then NOP), the thirds' ends marked; a lazy
; channel's ring loads its volume only at entries 0 and 32 of a third (NOPs between) ----
mk_rings:
            ld      a, (cfg_mask)
            ld      (mr_mask), a
            ld      hl, RING0
            ld      d, 8
            ld      bc, #1010       ; channel 0: INT, INT, LOOP + INT
            ld      e, #11
            call    mk_ring
            ld      hl, RING1
            ld      d, 9
            ld      bc, #0000
            ld      e, #01
            call    mk_ring
            ld      hl, RING2
            ld      d, 10
            ld      bc, #0000
            ld      e, #01
            call    mk_ring
            ret
mk_ring:
            push    hl
            call    mk_ring1
            pop     hl
            ld      a, (mr_mask)    ; this channel lazy: its in-between entries' loads to NOP
            rrca
            ld      (mr_mask), a
            ret     c
            inc     hl
            inc     hl
            ld      a, (cfg_rate)
            or      a
            jr      nz, mr_15
            ld      b, 6            ; 6 halves of 32
mr_h:
            push    bc
            inc     hl              ; entry 0 keeps its load
            inc     hl
            inc     hl
            inc     hl
            ld      b, 31
mr_e:
            ld      (hl), 0         ; NOP (&4000) for the load
            inc     hl
            ld      (hl), #40
            inc     hl
            inc     hl
            inc     hl
            djnz    mr_e
            pop     bc
            djnz    mr_h
            ret
mr_15:                              ; 15625 Hz: entries 0 and 64 of each third keep their loads,
            ld      b, 3            ; the third's last its flags; the rest NOPs
mr_t:
            push    bc
            inc     hl
            inc     hl
            ld      b, 63
            call    mr_nops
            inc     hl
            inc     hl
            ld      b, 62
            call    mr_nops
            inc     hl
            inc     hl
            pop     bc
            djnz    mr_t
            ret
mr_nops:
            ld      (hl), 0
            inc     hl
            ld      (hl), #40
            inc     hl
            djnz    mr_nops
            ret
mk_ring1:
            ld      (hl), #FF
            inc     hl
            ld      (hl), #2F
            inc     hl
            ld      a, b
            call    mk_third
            ld      a, c
            call    mk_third
            ld      a, e
mk_third:                           ; A = the third's end flags (its last entry's)
            push    bc
            ld      c, a
            ld      a, (cfg_rate)
            or      a
            jr      nz, mk_t15
            ld      b, 64
mk_t1:
            ld      (hl), 0
            inc     hl
            ld      (hl), d         ; LOAD R,0
            inc     hl
            ld      a, b
            dec     a
            ld      a, 0
            jr      nz, mk_t2
            ld      a, c            ; the last slot: the flags
mk_t2:
            ld      (hl), a
            inc     hl
            ld      (hl), #40
            inc     hl
            djnz    mk_t1
            pop     bc
            ret
mk_t15:                             ; 15625 Hz: 127 LOADs (one a line), then the flags
            ld      b, 127
mk_t3:
            ld      (hl), 0
            inc     hl
            ld      (hl), d
            inc     hl
            djnz    mk_t3
            ld      (hl), c
            inc     hl
            ld      (hl), #40
            inc     hl
            pop     bc
            ret

            endif
psg_quiet:
            ld      d, 0
pq_l:
            ld      a, d
            ld      c, 0
            cp      7
            jr      nz, pq_1
            ld      c, #3F
pq_1:
            call    psg
            inc     d
            ld      a, d
            cp      14
            jr      c, pq_l
            ret
; psg: AY register A = C
psg:
            ifdef   NEXT
            push    bc
            push    de
            ld      e, c
            ld      bc, #FFFD
            out     (c), a
            ld      b, #BF
            out     (c), e
            pop     de
            pop     bc
            ret
            else
            push    bc
            push    de
            ld      b, #F7
            ld      e, c
            ld      c, #82
            out     (c), c
            ld      b, #F4
            out     (c), a
            ld      bc, #F6C0
            out     (c), c
            ld      bc, #F600
            out     (c), c
            ld      b, #F4
            out     (c), e
            ld      bc, #F680
            out     (c), c
            ld      bc, #F600
            out     (c), c
            pop     de
            pop     bc
            ret
            endif


            include "../build/tables.inc"

; ---- the variables ----
V_NUM       equ     20              ; (a voice's number, in its variables)
V_LASTF     equ     21              ; (2) the SID frequency the step and period are for
V_PERV      equ     23              ; (2) its AY period (0: not worked out)
VX:         ds      32 * 3
third:      db      0
half:       db      0
scount:     db      0
gcount:     db      0
gtmp:       db      0
frame_acc:  dw      0
nsoft:      db      0
mvol:       db      0
lastmvol:   db      #FF
mbits:      db      0
skipping:   db      0
skipgap:    db      0
loops:      dw      0
rearms:     dw      0               ; (a count, for testing)
skips:      dw      0               ; (a count, for testing: halves the soft voices were left)
nopend:     db      2 + 4 * 10, 2 + 4 * 10, 2 + 4 * 10   ; each third: where its slots' loads ended last time
nopend15:   db      2 + 2 * 10, 2 + 2 * 10, 2 + 2 * 10   ; (15625 Hz: in the host ring)
host:       db      #FF             ; 15625 Hz: the ring (page offset 0, 4, 8) of the first lazy voice
mixer:      db      #3F
np:         db      1
nlazyr:     db      0
lazyp:      dw      lazyr
lazyr:      ds      20
nlazyn:     db      0
lazyn:      ds      20
frames_due: db      0
border:     db      1               ; 1: the border red while the interrupt works
fills:      dw      0
idles:      dw      0
frames_run: dw      0

mr_mask:    db      0
code_end:
            ent
code_len    equ     code_end - code_run

; ---- copied to ASICCODE (&3000 usually): the ASIC unlocked, its page in, IVR, the DMA on, its page out ----
asic_stage:
            disp    ASICCODE
            ifdef   NEXT
; the Next: the zxnDMA streams the DAC's ring (1024) to the DAC (port #DF: DACs A and C), a byte
; each 875 kHz / 56 = 15625 Hz (burst: the CPU runs between), round and round (auto restart);
; its read mask left at port A's address (dma_pos)
asic_go:
            ld      hl, dmaprog
            ld      b, dmaprog_end - dmaprog
            ld      c, #6B
            otir
            ret
dmaprog:    db      #83             ; WR6: off
            db      #7D             ; WR0: A to B, port A's start and the length follow
            dw      DACRING, 1024
            db      #54, #02        ; WR1: port A memory, incrementing, 2-cycle timing
            db      #68, #22, 56    ; WR2: port B IO, fixed, 2-cycle timing, the prescaler 56
            db      #CD             ; WR4: burst, port B's address follows
            dw      #00DF
            db      #A2             ; WR5: auto restart at the end
            db      #CF             ; WR6: load
            db      #BB, #18        ; WR6: the read mask - port A's address
            db      #87             ; WR6: on
dmaprog_end:
            else
asic_go:
            ld      bc, #BC00
            ld      hl, unlock
            ld      e, 17
ag_ul:
            ld      a, (hl)
            out     (c), a
            inc     hl
            dec     e
            jr      nz, ag_ul
            ld      bc, #7FB8
            out     (c), c
            ld      a, #F0
            ld      (#6805), a      ; IVR: vectors from &F0
            ld      hl, RING0
            ld      (#6C00), hl
            ld      hl, RING1
            ld      (#6C04), hl
            ld      hl, RING2
            ld      (#6C08), hl
            xor     a
            ld      (#6C02), a
            ld      (#6C06), a
            ld      (#6C0A), a
            ld      a, 7
            ld      (#6C0F), a
            ld      bc, #7FA0
            out     (c), c
            ret
; dma_rearm: the three channels stopped and started again at their REPEAT (its count of 4095
; loops, 100 seconds, begun again), called just after the rings' end (their LOOP)
dma_rearm:
            ld      bc, #7FB8
            out     (c), c
            xor     a
            ld      (#6C0F), a
            ld      hl, RING0
            ld      (#6C00), hl
            ld      hl, RING1
            ld      (#6C04), hl
            ld      hl, RING2
            ld      (#6C08), hl
            ld      a, 7
            ld      (#6C0F), a
            ld      bc, #7FA0
            out     (c), c
            ret
unlock:     db      #FF, #00, #FF, #77, #B3, #51, #A8, #D4, #62, #39, #9C, #46, #2B, #15, #8A, #CD, #EE
            endif
asic_end:
            ent
asic_len    equ     asic_end - asic_go
            assert  $ <= RELOC
            org     RELOC
            ifdef   NEXT
            incbin  "../build/reloc_next.bin"
            else
            incbin  "../build/reloc.bin"
            endif
            assert  $ <= #6000

; ---- the 6510 emulation: assembled for &D000, stored at &6000 ----
            org     #6000
m6510_stage:
            disp    #D000
            include "m6510.asm"
            ent
m6510_len   equ     m6510_end - #D000
            assert  $ <= #7000          ; (&7000-&77FF: the firmware's buffer while TUNE.BIN loads)

            org     #7A00
tables_stage:
            incbin  "../build/TABLES.BIN"
tables_len  equ     $ - tables_stage
            assert  $ <= #A000          ; (BASIC's top of memory is &A67F at most)
            ifdef   NEXT
            savebin "NEXTSID.BIN", #4000, #A000 - #4000
            else
            savebin "CPCSID.BIN", #4000, #A000 - #4000
            endif
