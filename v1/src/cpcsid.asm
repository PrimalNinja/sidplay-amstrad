; CPC SID - C64 SID tunes on the 6128 Plus's AY, the DMA playing them. The tune's own 6502 player
; runs in Simon Owen's 6510 emulation (src/m6510.asm); each SID voice is played one of two ways:
;   lazy - the AY's own square or noise at the voice's pitch, its envelope on the volume
;   soft - synthesised as samples (saw, triangle, pulse with its width, noise, the combined
;          waves; the SID's ADSR),
;          each soft voice's samples the volume of its own AY channel (written by the DMA)
; chosen by the mask at &4003 (bit 0 voice 1, bit 1 voice 2, bit 2 voice 3: set = soft):
; 0 all lazy, 7 all soft, the rest hybrids. tools/sidmodel.js does exactly this on the PC.
; (c) 2026 Cyborg Unicorn Pty Ltd
;
;   MEMORY &1FFF:LOAD"TUNE.BIN",&2000:LOAD"CPCSID.BIN",&4000:POKE &4003,mask:CALL &4000
;   &4004 the song (0: the tune's own), &4005 0: no red border bars (the CPU time, on by default)
;   It doesn't return (the tune and the player sit on the firmware's RAM): reset to stop.
;   TUNE.BIN (tools/mksid.js): init, play, load address, length, song (words), then the tune
;
; The DMA: three rings (AY registers 8, 9, 10), each 192 x (LOAD R,volume then a slot): one
; sample every two scan lines (7812.5 Hz), three thirds of 64. Every channel's volume is written
;  each sample for soft voices' channels (the wave x level, to the AY's nearest step); a lazy
; channel's ring loads its envelope's volume at entries 0 and 32 of a third.
; Ring 0's slots carry the lazy voices' tone periods, the noise period and the mixer (LOAD R,v in
; place of a NOP) at the start of each third. Channel 0's interrupt at the end of each third:
; the third that just played is made again (each voice: its envelope ticked, then its 32 samples
; a half, unrolled), and the frames due counted (one each 156.25 samples). The main loop runs them
; (interrupts on): the tune's player, the voices set from the SID. Otherwise it waits (HALT).
; 3 or more frames behind, the soft voices' samples are left as they were for a third (the frames
; catch up). The REPEAT counts only 4095 loops (100 s): every 3840 the channels start again.
;
; Memory (the tune's must not meet it: tools/mksid.js checks the load range only):
;   &0000-&01FF the 6502 zero page and stack   &0F00 the stack   &2000 TUNE.BIN as loaded
;   &3000 dma_go, dma_rearm (copied: the ASIC's page over &4000-&7FFF)  &3E00 LVLNOW  &4000 this code
;   &6000 the 6510 emulation's image (run at &D000)  &7A00-&9FFF the tables (tools/sidmodel.js)
;   &A000-&A7FF the noise table (made at the start)
;   &D000-&DFFF the 6510 emulation  &E0FE-&EBFF the rings  &ECF0 the IM2 vectors

            device  NOSLOT64K

TUNEFILE    equ     #2000
            ifndef  REARM_H
REARM_H     equ     #0F             ; (3840 loops of the rings)
            endif
ASICCODE    equ     #3000
RING0       equ     #E0FE
RING1       equ     #E4FE
RING2       equ     #E8FE
THIRDS      equ     #E1             ; ring 0's first third's page (+4 ring 1, +8 ring 2)
IM2T        equ     #EC
TRIPAGE     equ     #7A
ENVVOL      equ     #7B             ; +1 the triangle's
EXPSH       equ     #7D
VSCALE      equ     #7E
VOLPAGE     equ     #80             ; + level (0-31)
LVLNOW      equ     #3E             ; a page: the level for each envelope top byte, at this master volume
NOISEPAGE   equ     #A0             ; 8 pages of the SID's noise bytes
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

            org     #4000
            jp      start
cfg_mask:   db      0               ; &4003
cfg_song:   db      0               ; &4004: 0 the tune's own
cfg_border: db      1               ; &4005: 1 the border red while the interrupt works

start:
            di
            ld      sp, #0F00
            ld      bc, #7F8D       ; both ROMs off: the 6502 sees RAM everywhere (mode 1)
            out     (c), c
            ld      bc, #7FC0       ; the main 64K
            out     (c), c
            ld      a, (cfg_border)
            ld      (border), a
            ld      bc, #7F00       ; pens 0-3 black: the screen's RAM is the 6510's and the rings'
pens:
            out     (c), c
            ld      a, #54
            out     (c), a
            inc     c
            ld      a, c
            cp      4
            jr      c, pens
            ; the tune into its place, the emulation to &D000
            ld      ix, TUNEFILE
            ld      e, (ix+4)
            ld      d, (ix+5)       ; its load address
            ld      c, (ix+6)
            ld      b, (ix+7)       ; its length
            ld      hl, TUNEFILE + 10
            ldir
            ld      hl, m6510_image
            ld      de, #D000
            ld      bc, m6510_end - #D000
            ldir
            ld      hl, 0           ; the 6502's zero page and stack cleared
            ld      de, 1
            ld      bc, #1FF
            ld      (hl), 0
            ldir
            ld      hl, asic_code
            ld      de, ASICCODE
            ld      bc, asic_end - asic_go
            ldir
            call    reorder_decode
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
            ld      a, (TUNEFILE + 8)
st_song:
            dec     a
            ld      hl, (TUNEFILE)
            call    execute
            ; the AY quiet, the rings made, all three thirds filled, the DMA on
            call    psg_quiet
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
            call    fill
            pop     iy
            pop     ix
            pop     hl
            pop     de
            pop     bc
            pop     af
            ei
            reti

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
            ld      a, (frames_due)
            inc     a
            ld      (frames_due), a
            jr      fi_fr
fi_nofr:
            add     hl, de
            ld      (frame_acc), hl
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
            ld      a, (frames_due) ; 3 or more frames behind: the soft voices' rings left as
            sub     3               ; they are this time (their last samples again), so the
            ccf                     ; frames catch up
            sbc     a, a
            ld      (skipping), a
            or      a
            jr      z, fv_all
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
            call    voice_half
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

; ---- frame: the tune's player once, then the voices from the SID's registers ----
frame:
            xor     a
            ld      hl, (TUNEFILE + 2)
            call    execute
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
            ld      hl, recip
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
            ; each voice's number (for the mixer)
            xor     a
            ld      (VX + V_NUM), a
            inc     a
            ld      (VX + 32 + V_NUM), a
            inc     a
            ld      (VX + 64 + V_NUM), a
            ret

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
mk_third:
            push    bc
            ld      b, 64
mk_t1:
            ld      (hl), 0
            inc     hl
            ld      (hl), d
            inc     hl
            ld      (hl), 0
            ld      c, a
            ld      a, b
            dec     a
            ld      a, c
            jr      nz, mk_t2
            ld      (hl), a
mk_t2:
            inc     hl
            ld      (hl), #40
            inc     hl
            djnz    mk_t1
            pop     bc
            ret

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

; ---- copied to &3000: the ASIC unlocked, its page in, IVR, the DMA on, its page out ----
asic_code:
            disp    ASICCODE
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
asic_end:
            ent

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
loops:      dw      0
rearms:     dw      0               ; (a count, for testing)
skips:      dw      0               ; (a count, for testing: halves the soft voices were left)
nopend:     db      2 + 4 * 10, 2 + 4 * 10, 2 + 4 * 10   ; each third: where its slots' loads ended last time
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
            assert  $ <= #6000
code_end:

; ---- the 6510 emulation: assembled for &D000, stored at &6000 ----
            org     #6000
m6510_image:
            disp    #D000
            include "m6510.asm"
            ent
            assert  $ <= #7A00

            org     #7A00
            incbin  "../build/TABLES.BIN"
            assert  $ <= #A000          ; (BASIC's top of memory is &A67F at most)
            savebin "CPCSID.BIN", #4000, #A000 - #4000
