; build/synth.inc - made by tools/mksynth.js: 32 samples each, unrolled

; pulse: the phase's top byte against the width (C): the high volume (B) or 0 (12 us a sample)
vs_pulse:
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+0), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+4), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+8), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+12), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+16), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+20), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+24), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+28), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+32), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+36), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+40), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+44), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+48), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+52), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+56), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+60), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+64), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+68), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+72), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+76), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+80), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+84), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+88), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+92), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+96), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+100), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+104), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+108), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+112), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+116), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+120), a
            add     hl, de
            ld      a, h
            cp      c
            sbc     a, a
            and     b
            ld      (iy+124), a
            ret

; saw: the top byte through the level's table (11 us)
vs_saw:
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+0), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+4), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+8), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+12), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+16), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+20), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+24), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+28), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+32), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+36), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+40), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+44), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+48), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+52), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+56), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+60), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+64), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+68), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+72), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+76), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+80), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+84), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+88), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+92), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+96), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+100), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+104), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+108), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+112), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+116), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+120), a
            add     hl, de
            ld      c, h
            ld      a, (bc)
            ld      (iy+124), a
            ret

; triangle: the top byte doubled and folded on the way down, through the table (about 15 us)
vs_tri:
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+0), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+4), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+8), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+12), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+16), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+20), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+24), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+28), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+32), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+36), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+40), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+44), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+48), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+52), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+56), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+60), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+64), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+68), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+72), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+76), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+80), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+84), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+88), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+92), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+96), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+100), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+104), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+108), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+112), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+116), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+120), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            ld      c, a
            ld      a, (bc)
            ld      (iy+124), a
            ret

; noise: HL the noise position, DE its step; B the noise page, IXL it kept, IXH the level's page (about 20 us)
vs_noise:
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+0), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+4), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+8), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+12), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+16), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+20), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+24), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+28), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+32), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+36), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+40), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+44), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+48), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+52), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+56), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+60), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+64), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+68), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+72), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+76), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+80), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+84), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+88), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+92), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+96), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+100), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+104), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+108), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+112), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+116), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+120), a
            ld      b, ixl
            add     hl, de
            jr      nc, $ + 12
            ld      a, ixl
            inc     a
            and     7
            or      NOISEPAGE
            ld      ixl, a
            ld      b, a
            ld      c, h
            ld      a, (bc)
            ld      c, a
            ld      b, ixh
            ld      a, (bc)
            ld      (iy+124), a
            ld      b, ixl
            ret

; saw AND triangle (about 18 us)
vs_sawtri:
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+0), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+4), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+8), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+12), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+16), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+20), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+24), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+28), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+32), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+36), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+40), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+44), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+48), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+52), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+56), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+60), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+64), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+68), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+72), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+76), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+80), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+84), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+88), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+92), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+96), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+100), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+104), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+108), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+112), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+116), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+120), a
            add     hl, de
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+124), a
            ret

; pulse AND triangle (about 23 us)
vs_ptri:
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+0), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+4), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+8), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+12), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+16), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+20), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+24), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+28), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+32), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+36), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+40), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+44), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+48), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+52), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+56), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+60), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+64), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+68), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+72), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+76), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+80), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+84), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+88), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+92), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+96), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+100), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+104), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+108), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+112), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+116), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+120), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+124), a
            ret

; pulse AND saw (about 16 us)
vs_psaw:
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+0), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+4), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+8), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+12), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+16), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+20), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+24), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+28), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+32), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+36), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+40), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+44), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+48), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+52), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+56), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+60), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+64), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+68), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+72), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+76), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+80), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+84), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+88), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+92), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+96), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+100), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+104), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+108), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+112), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+116), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+120), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, (bc)
            ld      (iy+124), a
            ret

; pulse AND saw AND triangle (about 24 us)
vs_psawtri:
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+0), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+4), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+8), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+12), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+16), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+20), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+24), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+28), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+32), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+36), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+40), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+44), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+48), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+52), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+56), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+60), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+64), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+68), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+72), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+76), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+80), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+84), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+88), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+92), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+96), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+100), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+104), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+108), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+112), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+116), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+120), a
            add     hl, de
            ld      a, h
            cp      ixl
            sbc     a, a
            and     h
            ld      c, a
            ld      a, h
            add     a, a
            jr      nc, $ + 3
            cpl
            and     c
            ld      c, a
            ld      a, (bc)
            ld      (iy+124), a
            ret

; silence: A (0) into each entry
vz_zero:
            ld      (iy+0), a
            ld      (iy+4), a
            ld      (iy+8), a
            ld      (iy+12), a
            ld      (iy+16), a
            ld      (iy+20), a
            ld      (iy+24), a
            ld      (iy+28), a
            ld      (iy+32), a
            ld      (iy+36), a
            ld      (iy+40), a
            ld      (iy+44), a
            ld      (iy+48), a
            ld      (iy+52), a
            ld      (iy+56), a
            ld      (iy+60), a
            ld      (iy+64), a
            ld      (iy+68), a
            ld      (iy+72), a
            ld      (iy+76), a
            ld      (iy+80), a
            ld      (iy+84), a
            ld      (iy+88), a
            ld      (iy+92), a
            ld      (iy+96), a
            ld      (iy+100), a
            ld      (iy+104), a
            ld      (iy+108), a
            ld      (iy+112), a
            ld      (iy+116), a
            ld      (iy+120), a
            ld      (iy+124), a
            ret

