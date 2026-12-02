  device NOSLOT64K
x_sidw equ #f101
x_rts equ #f202
x_jmpde equ #f303
x_emul equ #f404
zero_page_msb equ #00
Q_OP1 equ #5a
Q_OP2 equ #3c
Q_OPA1 equ #1357
Q_ABS equ #2468
Q_TGT equ #4321
Q_RETH equ #77
Q_RETL equ #66
Q_CUR6 equ #7654
  org #100
t0:
        jp x_rts
t0_end:
  assert t0_end - t0 <= 128
  org #180
t1:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,b
        or (hl)
        ld b,a
        ld c,a

.end:
t1_end:
  assert t1_end - t1 <= 128
  org #200
t2:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,b
        or (hl)
        ld b,a
        ld c,a

.end:
t2_end:
  assert t2_end - t2 <= 128
  org #280
t3:
t3_end:
  assert t3_end - t3 <= 128
  org #300
t4:
t4_end:
  assert t4_end - t4 <= 128
  org #380
t5:
t5_end:
  assert t5_end - t5 <= 128
  org #400
t6:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld a,b
        or (hl)
        ld b,a
        ld c,a

.end:
t6_end:
  assert t6_end - t6 <= 128
  org #480
t7:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld a,b
        or (hl)
        ld b,a
        ld c,a

.end:
t7_end:
  assert t7_end - t7 <= 128
  org #500
t8:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t8_end:
  assert t8_end - t8 <= 128
  org #580
t9:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t9_end:
  assert t9_end - t9 <= 128
  org #600
t10:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
.end:
t10_end:
  assert t10_end - t10 <= 128
  org #680
t11:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
        call x_sidw
.end:
t11_end:
  assert t11_end - t11 <= 128
  org #700
t12:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
.end:
t12_end:
  assert t12_end - t12 <= 128
  org #780
t13:
t13_end:
  assert t13_end - t13 <= 128
  org #800
t14:
        ex af,af'
        inc c
        dec c
        push af
        ex af,af'
        exx
        pop bc
        ld a,c
        and %10000001
        bit 6,c
        jr z,.php_nonzero
        or %00000010
.php_nonzero:
        or e
        or d
        or %00010000
        ld (hl),a
        dec l
        exx

.end:
t14_end:
  assert t14_end - t14 <= 128
  org #880
t15:
        ex af,af'
        inc c
        dec c
        push af
        ex af,af'
        exx
        pop bc
        ld a,c
        and %10000001
        bit 6,c
        jr z,.php_nonzero
        or %00000010
.php_nonzero:
        or e
        or d
        or %00010000
        ld (hl),a
        dec l
        exx

.end:
t15_end:
  assert t15_end - t15 <= 128
  org #900
t16:
        ld hl,Q_OPA1
        ld a,b
        or (hl)
        ld b,a
        ld c,a

.end:
t16_end:
  assert t16_end - t16 <= 128
  org #980
t17:
        ld hl,Q_OPA1
        ld a,b
        or (hl)
        ld b,a
        ld c,a

.end:
t17_end:
  assert t17_end - t17 <= 128
  org #a00
t18:
        ex af,af'
        sla b
        ld c,b
        ex af,af'

.end:
t18_end:
  assert t18_end - t18 <= 128
  org #a80
t19:
        ex af,af'
        sla b
        ld c,b
        ex af,af'

.end:
t19_end:
  assert t19_end - t19 <= 128
  org #b00
t20:
t20_end:
  assert t20_end - t20 <= 128
  org #b80
t21:
t21_end:
  assert t21_end - t21 <= 128
  org #c00
t22:
        ld hl,Q_ABS
        ld a,b
        or (hl)
        ld b,a
        ld c,a

.end:
t22_end:
  assert t22_end - t22 <= 128
  org #c80
t23:
        ld hl,(Q_OPA1)
        ld a,b
        or (hl)
        ld b,a
        ld c,a

.end:
t23_end:
  assert t23_end - t23 <= 128
  org #d00
t24:
        ld hl,Q_ABS
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t24_end:
  assert t24_end - t24 <= 128
  org #d80
t25:
        ld hl,(Q_OPA1)
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t25_end:
  assert t25_end - t25 <= 128
  org #e00
t26:
        ld hl,Q_ABS
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
.end:
t26_end:
  assert t26_end - t26 <= 128
  org #e80
t27:
        ld hl,Q_ABS
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
        call x_sidw
.end:
t27_end:
  assert t27_end - t27 <= 128
  org #f00
t28:
        ld hl,(Q_OPA1)
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
.end:
t28_end:
  assert t28_end - t28 <= 128
  org #f80
t29:
t29_end:
  assert t29_end - t29 <= 128
  org #1000
t30:
        inc c
        dec c
        jp p,Q_TGT
t30_end:
  assert t30_end - t30 <= 128
  org #1080
t31:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,b
        or (hl)
        ld b,a
        ld c,a

.end:
t31_end:
  assert t31_end - t31 <= 128
  org #1100
t32:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,b
        or (hl)
        ld b,a
        ld c,a

.end:
t32_end:
  assert t32_end - t32 <= 128
  org #1180
t33:
t33_end:
  assert t33_end - t33 <= 128
  org #1200
t34:
t34_end:
  assert t34_end - t34 <= 128
  org #1280
t35:
t35_end:
  assert t35_end - t35 <= 128
  org #1300
t36:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,b
        or (hl)
        ld b,a
        ld c,a

.end:
t36_end:
  assert t36_end - t36 <= 128
  org #1380
t37:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,b
        or (hl)
        ld b,a
        ld c,a

.end:
t37_end:
  assert t37_end - t37 <= 128
  org #1400
t38:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t38_end:
  assert t38_end - t38 <= 128
  org #1480
t39:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t39_end:
  assert t39_end - t39 <= 128
  org #1500
t40:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
.end:
t40_end:
  assert t40_end - t40 <= 128
  org #1580
t41:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
        call x_sidw
.end:
t41_end:
  assert t41_end - t41 <= 128
  org #1600
t42:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
.end:
t42_end:
  assert t42_end - t42 <= 128
  org #1680
t43:
t43_end:
  assert t43_end - t43 <= 128
  org #1700
t44:
        and a
        ex af,af'

.end:
t44_end:
  assert t44_end - t44 <= 128
  org #1780
t45:
        and a
        ex af,af'

.end:
t45_end:
  assert t45_end - t45 <= 128
  org #1800
t46:
        ld a,Q_OP1
        add a,iyl
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld a,b
        or (hl)
        ld b,a
        ld c,a

.end:
t46_end:
  assert t46_end - t46 <= 128
  org #1880
t47:
        ld a,(Q_OPA1)
        add a,iyl
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld a,b
        or (hl)
        ld b,a
        ld c,a

.end:
t47_end:
  assert t47_end - t47 <= 128
  org #1900
t48:
t48_end:
  assert t48_end - t48 <= 128
  org #1980
t49:
t49_end:
  assert t49_end - t49 <= 128
  org #1a00
t50:
t50_end:
  assert t50_end - t50 <= 128
  org #1a80
t51:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld a,b
        or (hl)
        ld b,a
        ld c,a

.end:
t51_end:
  assert t51_end - t51 <= 128
  org #1b00
t52:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld a,b
        or (hl)
        ld b,a
        ld c,a

.end:
t52_end:
  assert t52_end - t52 <= 128
  org #1b80
t53:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t53_end:
  assert t53_end - t53 <= 128
  org #1c00
t54:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t54_end:
  assert t54_end - t54 <= 128
  org #1c80
t55:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
.end:
t55_end:
  assert t55_end - t55 <= 128
  org #1d00
t56:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
        call x_sidw
.end:
t56_end:
  assert t56_end - t56 <= 128
  org #1d80
t57:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ex af,af'
        sla (hl)
        ld c,(hl)
        ex af,af'
.end:
t57_end:
  assert t57_end - t57 <= 128
  org #1e00
t58:
t58_end:
  assert t58_end - t58 <= 128
  org #1e80
t59:
        exx
        ld (hl),Q_RETH
        dec l
        ld (hl),Q_RETL
        dec l
        exx
        jp Q_TGT
t59_end:
  assert t59_end - t59 <= 128
  org #1f00
t60:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,b
        and (hl)
        ld b,a
        ld c,a

.end:
t60_end:
  assert t60_end - t60 <= 128
  org #1f80
t61:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,b
        and (hl)
        ld b,a
        ld c,a

.end:
t61_end:
  assert t61_end - t61 <= 128
  org #2000
t62:
t62_end:
  assert t62_end - t62 <= 128
  org #2080
t63:
t63_end:
  assert t63_end - t63 <= 128
  org #2100
t64:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
        ld a,b
        and c
        ld c,a
.end:
t64_end:
  assert t64_end - t64 <= 128
  org #2180
t65:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
        ld a,b
        and c
        ld c,a
.end:
t65_end:
  assert t65_end - t65 <= 128
  org #2200
t66:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
.end:
t66_end:
  assert t66_end - t66 <= 128
  org #2280
t67:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
.end:
t67_end:
  assert t67_end - t67 <= 128
  org #2300
t68:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld a,b
        and (hl)
        ld b,a
        ld c,a

.end:
t68_end:
  assert t68_end - t68 <= 128
  org #2380
t69:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld a,b
        and (hl)
        ld b,a
        ld c,a

.end:
t69_end:
  assert t69_end - t69 <= 128
  org #2400
t70:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t70_end:
  assert t70_end - t70 <= 128
  org #2480
t71:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t71_end:
  assert t71_end - t71 <= 128
  org #2500
t72:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
.end:
t72_end:
  assert t72_end - t72 <= 128
  org #2580
t73:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
        call x_sidw
.end:
t73_end:
  assert t73_end - t73 <= 128
  org #2600
t74:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
.end:
t74_end:
  assert t74_end - t74 <= 128
  org #2680
t75:
t75_end:
  assert t75_end - t75 <= 128
  org #2700
t76:
        exx
        inc l
        ld a,(hl)
        ld c,a
        and %00001100
        or %00110000
        ld d,a
        ld a,c
        and %01000000
        ld e,a
        ld a,c
        rra
        ex af,af'
        ld a,c
        and %10000010
        xor %00000010
        exx
        ld c,a

.end:
t76_end:
  assert t76_end - t76 <= 128
  org #2780
t77:
        exx
        inc l
        ld a,(hl)
        ld c,a
        and %00001100
        or %00110000
        ld d,a
        ld a,c
        and %01000000
        ld e,a
        ld a,c
        rra
        ex af,af'
        ld a,c
        and %10000010
        xor %00000010
        exx
        ld c,a

.end:
t77_end:
  assert t77_end - t77 <= 128
  org #2800
t78:
        ld hl,Q_OPA1
        ld a,b
        and (hl)
        ld b,a
        ld c,a

.end:
t78_end:
  assert t78_end - t78 <= 128
  org #2880
t79:
        ld hl,Q_OPA1
        ld a,b
        and (hl)
        ld b,a
        ld c,a

.end:
t79_end:
  assert t79_end - t79 <= 128
  org #2900
t80:
        ex af,af'
        rl b
        ld c,b
        ex af,af'

.end:
t80_end:
  assert t80_end - t80 <= 128
  org #2980
t81:
        ex af,af'
        rl b
        ld c,b
        ex af,af'

.end:
t81_end:
  assert t81_end - t81 <= 128
  org #2a00
t82:
t82_end:
  assert t82_end - t82 <= 128
  org #2a80
t83:
        ld hl,Q_ABS
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
        ld a,b
        and c
        ld c,a
.end:
t83_end:
  assert t83_end - t83 <= 128
  org #2b00
t84:
        ld hl,(Q_OPA1)
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
        ld a,b
        and c
        ld c,a
.end:
t84_end:
  assert t84_end - t84 <= 128
  org #2b80
t85:
        ld hl,Q_ABS
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
.end:
t85_end:
  assert t85_end - t85 <= 128
  org #2c00
t86:
        ld hl,(Q_OPA1)
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
.end:
t86_end:
  assert t86_end - t86 <= 128
  org #2c80
t87:
        ld hl,Q_ABS
        ld a,b
        and (hl)
        ld b,a
        ld c,a

.end:
t87_end:
  assert t87_end - t87 <= 128
  org #2d00
t88:
        ld hl,(Q_OPA1)
        ld a,b
        and (hl)
        ld b,a
        ld c,a

.end:
t88_end:
  assert t88_end - t88 <= 128
  org #2d80
t89:
        ld hl,Q_ABS
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t89_end:
  assert t89_end - t89 <= 128
  org #2e00
t90:
        ld hl,(Q_OPA1)
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t90_end:
  assert t90_end - t90 <= 128
  org #2e80
t91:
        ld hl,Q_ABS
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
.end:
t91_end:
  assert t91_end - t91 <= 128
  org #2f00
t92:
        ld hl,Q_ABS
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
        call x_sidw
.end:
t92_end:
  assert t92_end - t92 <= 128
  org #2f80
t93:
        ld hl,(Q_OPA1)
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
.end:
t93_end:
  assert t93_end - t93 <= 128
  org #3000
t94:
t94_end:
  assert t94_end - t94 <= 128
  org #3080
t95:
        inc c
        dec c
        jp m,Q_TGT
t95_end:
  assert t95_end - t95 <= 128
  org #3100
t96:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,b
        and (hl)
        ld b,a
        ld c,a

.end:
t96_end:
  assert t96_end - t96 <= 128
  org #3180
t97:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,b
        and (hl)
        ld b,a
        ld c,a

.end:
t97_end:
  assert t97_end - t97 <= 128
  org #3200
t98:
t98_end:
  assert t98_end - t98 <= 128
  org #3280
t99:
t99_end:
  assert t99_end - t99 <= 128
  org #3300
t100:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
        ld a,b
        and c
        ld c,a
.end:
t100_end:
  assert t100_end - t100 <= 128
  org #3380
t101:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
        ld a,b
        and c
        ld c,a
.end:
t101_end:
  assert t101_end - t101 <= 128
  org #3400
t102:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
.end:
t102_end:
  assert t102_end - t102 <= 128
  org #3480
t103:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
.end:
t103_end:
  assert t103_end - t103 <= 128
  org #3500
t104:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,b
        and (hl)
        ld b,a
        ld c,a

.end:
t104_end:
  assert t104_end - t104 <= 128
  org #3580
t105:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,b
        and (hl)
        ld b,a
        ld c,a

.end:
t105_end:
  assert t105_end - t105 <= 128
  org #3600
t106:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t106_end:
  assert t106_end - t106 <= 128
  org #3680
t107:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t107_end:
  assert t107_end - t107 <= 128
  org #3700
t108:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
.end:
t108_end:
  assert t108_end - t108 <= 128
  org #3780
t109:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
        call x_sidw
.end:
t109_end:
  assert t109_end - t109 <= 128
  org #3800
t110:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
.end:
t110_end:
  assert t110_end - t110 <= 128
  org #3880
t111:
t111_end:
  assert t111_end - t111 <= 128
  org #3900
t112:
        scf
        ex af,af'

.end:
t112_end:
  assert t112_end - t112 <= 128
  org #3980
t113:
        scf
        ex af,af'

.end:
t113_end:
  assert t113_end - t113 <= 128
  org #3a00
t114:
        ld a,Q_OP1
        add a,iyl
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld a,b
        and (hl)
        ld b,a
        ld c,a

.end:
t114_end:
  assert t114_end - t114 <= 128
  org #3a80
t115:
        ld a,(Q_OPA1)
        add a,iyl
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld a,b
        and (hl)
        ld b,a
        ld c,a

.end:
t115_end:
  assert t115_end - t115 <= 128
  org #3b00
t116:
t116_end:
  assert t116_end - t116 <= 128
  org #3b80
t117:
t117_end:
  assert t117_end - t117 <= 128
  org #3c00
t118:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
        ld a,b
        and c
        ld c,a
.end:
t118_end:
  assert t118_end - t118 <= 128
  org #3c80
t119:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
        ld a,b
        and c
        ld c,a
.end:
t119_end:
  assert t119_end - t119 <= 128
  org #3d00
t120:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
.end:
t120_end:
  assert t120_end - t120 <= 128
  org #3d80
t121:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
.end:
t121_end:
  assert t121_end - t121 <= 128
  org #3e00
t122:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld a,b
        and (hl)
        ld b,a
        ld c,a

.end:
t122_end:
  assert t122_end - t122 <= 128
  org #3e80
t123:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld a,b
        and (hl)
        ld b,a
        ld c,a

.end:
t123_end:
  assert t123_end - t123 <= 128
  org #3f00
t124:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t124_end:
  assert t124_end - t124 <= 128
  org #3f80
t125:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t125_end:
  assert t125_end - t125 <= 128
  org #4000
t126:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
.end:
t126_end:
  assert t126_end - t126 <= 128
  org #4080
t127:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
        call x_sidw
.end:
t127_end:
  assert t127_end - t127 <= 128
  org #4100
t128:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ex af,af'
        rl (hl)
        ld c,(hl)
        ex af,af'
.end:
t128_end:
  assert t128_end - t128 <= 128
  org #4180
t129:
t129_end:
  assert t129_end - t129 <= 128
  org #4200
t130:
        ld de,Q_CUR6
        jp x_emul
t130_end:
  assert t130_end - t130 <= 128
  org #4280
t131:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,b
        xor (hl)
        ld b,a
        ld c,a

.end:
t131_end:
  assert t131_end - t131 <= 128
  org #4300
t132:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,b
        xor (hl)
        ld b,a
        ld c,a

.end:
t132_end:
  assert t132_end - t132 <= 128
  org #4380
t133:
t133_end:
  assert t133_end - t133 <= 128
  org #4400
t134:
t134_end:
  assert t134_end - t134 <= 128
  org #4480
t135:
t135_end:
  assert t135_end - t135 <= 128
  org #4500
t136:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld a,b
        xor (hl)
        ld b,a
        ld c,a

.end:
t136_end:
  assert t136_end - t136 <= 128
  org #4580
t137:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld a,b
        xor (hl)
        ld b,a
        ld c,a

.end:
t137_end:
  assert t137_end - t137 <= 128
  org #4600
t138:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t138_end:
  assert t138_end - t138 <= 128
  org #4680
t139:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t139_end:
  assert t139_end - t139 <= 128
  org #4700
t140:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
.end:
t140_end:
  assert t140_end - t140 <= 128
  org #4780
t141:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
        call x_sidw
.end:
t141_end:
  assert t141_end - t141 <= 128
  org #4800
t142:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
.end:
t142_end:
  assert t142_end - t142 <= 128
  org #4880
t143:
t143_end:
  assert t143_end - t143 <= 128
  org #4900
t144:
        ld a,b
        exx
        ld (hl),a
        dec l
        exx

.end:
t144_end:
  assert t144_end - t144 <= 128
  org #4980
t145:
        ld a,b
        exx
        ld (hl),a
        dec l
        exx

.end:
t145_end:
  assert t145_end - t145 <= 128
  org #4a00
t146:
        ld hl,Q_OPA1
        ld a,b
        xor (hl)
        ld b,a
        ld c,a

.end:
t146_end:
  assert t146_end - t146 <= 128
  org #4a80
t147:
        ld hl,Q_OPA1
        ld a,b
        xor (hl)
        ld b,a
        ld c,a

.end:
t147_end:
  assert t147_end - t147 <= 128
  org #4b00
t148:
        ex af,af'
        srl b
        ld c,b
        ex af,af'

.end:
t148_end:
  assert t148_end - t148 <= 128
  org #4b80
t149:
        ex af,af'
        srl b
        ld c,b
        ex af,af'

.end:
t149_end:
  assert t149_end - t149 <= 128
  org #4c00
t150:
t150_end:
  assert t150_end - t150 <= 128
  org #4c80
t151:
        jp Q_TGT
t151_end:
  assert t151_end - t151 <= 128
  org #4d00
t152:
        ld hl,Q_ABS
        ld a,b
        xor (hl)
        ld b,a
        ld c,a

.end:
t152_end:
  assert t152_end - t152 <= 128
  org #4d80
t153:
        ld hl,(Q_OPA1)
        ld a,b
        xor (hl)
        ld b,a
        ld c,a

.end:
t153_end:
  assert t153_end - t153 <= 128
  org #4e00
t154:
        ld hl,Q_ABS
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t154_end:
  assert t154_end - t154 <= 128
  org #4e80
t155:
        ld hl,(Q_OPA1)
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t155_end:
  assert t155_end - t155 <= 128
  org #4f00
t156:
        ld hl,Q_ABS
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
.end:
t156_end:
  assert t156_end - t156 <= 128
  org #4f80
t157:
        ld hl,Q_ABS
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
        call x_sidw
.end:
t157_end:
  assert t157_end - t157 <= 128
  org #5000
t158:
        ld hl,(Q_OPA1)
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
.end:
t158_end:
  assert t158_end - t158 <= 128
  org #5080
t159:
t159_end:
  assert t159_end - t159 <= 128
  org #5100
t160:
        exx
        bit 6,e
        exx
        jp z,Q_TGT
t160_end:
  assert t160_end - t160 <= 128
  org #5180
t161:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,b
        xor (hl)
        ld b,a
        ld c,a

.end:
t161_end:
  assert t161_end - t161 <= 128
  org #5200
t162:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,b
        xor (hl)
        ld b,a
        ld c,a

.end:
t162_end:
  assert t162_end - t162 <= 128
  org #5280
t163:
t163_end:
  assert t163_end - t163 <= 128
  org #5300
t164:
t164_end:
  assert t164_end - t164 <= 128
  org #5380
t165:
t165_end:
  assert t165_end - t165 <= 128
  org #5400
t166:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,b
        xor (hl)
        ld b,a
        ld c,a

.end:
t166_end:
  assert t166_end - t166 <= 128
  org #5480
t167:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,b
        xor (hl)
        ld b,a
        ld c,a

.end:
t167_end:
  assert t167_end - t167 <= 128
  org #5500
t168:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t168_end:
  assert t168_end - t168 <= 128
  org #5580
t169:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t169_end:
  assert t169_end - t169 <= 128
  org #5600
t170:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
.end:
t170_end:
  assert t170_end - t170 <= 128
  org #5680
t171:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
        call x_sidw
.end:
t171_end:
  assert t171_end - t171 <= 128
  org #5700
t172:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
.end:
t172_end:
  assert t172_end - t172 <= 128
  org #5780
t173:
t173_end:
  assert t173_end - t173 <= 128
  org #5800
t174:
        exx
        res 2,d
        exx

.end:
t174_end:
  assert t174_end - t174 <= 128
  org #5880
t175:
        exx
        res 2,d
        exx

.end:
t175_end:
  assert t175_end - t175 <= 128
  org #5900
t176:
        ld a,Q_OP1
        add a,iyl
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld a,b
        xor (hl)
        ld b,a
        ld c,a

.end:
t176_end:
  assert t176_end - t176 <= 128
  org #5980
t177:
        ld a,(Q_OPA1)
        add a,iyl
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld a,b
        xor (hl)
        ld b,a
        ld c,a

.end:
t177_end:
  assert t177_end - t177 <= 128
  org #5a00
t178:
t178_end:
  assert t178_end - t178 <= 128
  org #5a80
t179:
t179_end:
  assert t179_end - t179 <= 128
  org #5b00
t180:
t180_end:
  assert t180_end - t180 <= 128
  org #5b80
t181:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld a,b
        xor (hl)
        ld b,a
        ld c,a

.end:
t181_end:
  assert t181_end - t181 <= 128
  org #5c00
t182:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld a,b
        xor (hl)
        ld b,a
        ld c,a

.end:
t182_end:
  assert t182_end - t182 <= 128
  org #5c80
t183:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t183_end:
  assert t183_end - t183 <= 128
  org #5d00
t184:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t184_end:
  assert t184_end - t184 <= 128
  org #5d80
t185:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
.end:
t185_end:
  assert t185_end - t185 <= 128
  org #5e00
t186:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
        call x_sidw
.end:
t186_end:
  assert t186_end - t186 <= 128
  org #5e80
t187:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ex af,af'
        srl (hl)
        ld c,(hl)
        ex af,af'
.end:
t187_end:
  assert t187_end - t187 <= 128
  org #5f00
t188:
t188_end:
  assert t188_end - t188 <= 128
  org #5f80
t189:
        jp x_rts
t189_end:
  assert t189_end - t189 <= 128
  org #6000
t190:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
.i_adc:
        ex af,af'
        ld a,b
        adc a,(hl)
.adc_daa:
        nop
        ld b,a
        ld c,a
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t190_end:
  assert t190_end - t190 <= 128
  org #6080
t191:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
.i_adc:
        ex af,af'
        ld a,b
        adc a,(hl)
.adc_daa:
        nop
        ld b,a
        ld c,a
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t191_end:
  assert t191_end - t191 <= 128
  org #6100
t192:
t192_end:
  assert t192_end - t192 <= 128
  org #6180
t193:
t193_end:
  assert t193_end - t193 <= 128
  org #6200
t194:
t194_end:
  assert t194_end - t194 <= 128
  org #6280
t195:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
.i_adc:
        ex af,af'
        ld a,b
        adc a,(hl)
.adc_daa:
        nop
        ld b,a
        ld c,a
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t195_end:
  assert t195_end - t195 <= 128
  org #6300
t196:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
.i_adc:
        ex af,af'
        ld a,b
        adc a,(hl)
.adc_daa:
        nop
        ld b,a
        ld c,a
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t196_end:
  assert t196_end - t196 <= 128
  org #6380
t197:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t197_end:
  assert t197_end - t197 <= 128
  org #6400
t198:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t198_end:
  assert t198_end - t198 <= 128
  org #6480
t199:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
.end:
t199_end:
  assert t199_end - t199 <= 128
  org #6500
t200:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
        call x_sidw
.end:
t200_end:
  assert t200_end - t200 <= 128
  org #6580
t201:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
.end:
t201_end:
  assert t201_end - t201 <= 128
  org #6600
t202:
t202_end:
  assert t202_end - t202 <= 128
  org #6680
t203:
        exx
        inc l
        ld a,(hl)
        exx
        ld b,a
        ld c,a

.end:
t203_end:
  assert t203_end - t203 <= 128
  org #6700
t204:
        exx
        inc l
        ld a,(hl)
        exx
        ld b,a
        ld c,a

.end:
t204_end:
  assert t204_end - t204 <= 128
  org #6780
t205:
        ld hl,Q_OPA1
.i_adc:
        ex af,af'
        ld a,b
        adc a,(hl)
.adc_daa:
        nop
        ld b,a
        ld c,a
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t205_end:
  assert t205_end - t205 <= 128
  org #6800
t206:
        ld hl,Q_OPA1
.i_adc:
        ex af,af'
        ld a,b
        adc a,(hl)
.adc_daa:
        nop
        ld b,a
        ld c,a
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t206_end:
  assert t206_end - t206 <= 128
  org #6880
t207:
        ex af,af'
        rr b
        ld c,b
        ex af,af'

.end:
t207_end:
  assert t207_end - t207 <= 128
  org #6900
t208:
        ex af,af'
        rr b
        ld c,b
        ex af,af'

.end:
t208_end:
  assert t208_end - t208 <= 128
  org #6980
t209:
t209_end:
  assert t209_end - t209 <= 128
  org #6a00
t210:
        ld hl,Q_ABS
        ld e,(hl)
        inc l
        ld d,(hl)
        jp x_jmpde
t210_end:
  assert t210_end - t210 <= 128
  org #6a80
t211:
        ld hl,(Q_OPA1)
        ld e,(hl)
        inc l
        ld d,(hl)
        jp x_jmpde
t211_end:
  assert t211_end - t211 <= 128
  org #6b00
t212:
        ld hl,Q_ABS
.i_adc:
        ex af,af'
        ld a,b
        adc a,(hl)
.adc_daa:
        nop
        ld b,a
        ld c,a
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t212_end:
  assert t212_end - t212 <= 128
  org #6b80
t213:
        ld hl,(Q_OPA1)
.i_adc:
        ex af,af'
        ld a,b
        adc a,(hl)
.adc_daa:
        nop
        ld b,a
        ld c,a
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t213_end:
  assert t213_end - t213 <= 128
  org #6c00
t214:
        ld hl,Q_ABS
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t214_end:
  assert t214_end - t214 <= 128
  org #6c80
t215:
        ld hl,(Q_OPA1)
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t215_end:
  assert t215_end - t215 <= 128
  org #6d00
t216:
        ld hl,Q_ABS
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
.end:
t216_end:
  assert t216_end - t216 <= 128
  org #6d80
t217:
        ld hl,Q_ABS
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
        call x_sidw
.end:
t217_end:
  assert t217_end - t217 <= 128
  org #6e00
t218:
        ld hl,(Q_OPA1)
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
.end:
t218_end:
  assert t218_end - t218 <= 128
  org #6e80
t219:
t219_end:
  assert t219_end - t219 <= 128
  org #6f00
t220:
        exx
        bit 6,e
        exx
        jp nz,Q_TGT
t220_end:
  assert t220_end - t220 <= 128
  org #6f80
t221:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
.i_adc:
        ex af,af'
        ld a,b
        adc a,(hl)
.adc_daa:
        nop
        ld b,a
        ld c,a
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t221_end:
  assert t221_end - t221 <= 128
  org #7000
t222:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
.i_adc:
        ex af,af'
        ld a,b
        adc a,(hl)
.adc_daa:
        nop
        ld b,a
        ld c,a
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t222_end:
  assert t222_end - t222 <= 128
  org #7080
t223:
t223_end:
  assert t223_end - t223 <= 128
  org #7100
t224:
t224_end:
  assert t224_end - t224 <= 128
  org #7180
t225:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld (hl),h

.end:
t225_end:
  assert t225_end - t225 <= 128
  org #7200
t226:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld (hl),h

.end:
t226_end:
  assert t226_end - t226 <= 128
  org #7280
t227:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
.i_adc:
        ex af,af'
        ld a,b
        adc a,(hl)
.adc_daa:
        nop
        ld b,a
        ld c,a
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t227_end:
  assert t227_end - t227 <= 128
  org #7300
t228:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
.i_adc:
        ex af,af'
        ld a,b
        adc a,(hl)
.adc_daa:
        nop
        ld b,a
        ld c,a
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t228_end:
  assert t228_end - t228 <= 128
  org #7380
t229:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t229_end:
  assert t229_end - t229 <= 128
  org #7400
t230:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t230_end:
  assert t230_end - t230 <= 128
  org #7480
t231:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
.end:
t231_end:
  assert t231_end - t231 <= 128
  org #7500
t232:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
        call x_sidw
.end:
t232_end:
  assert t232_end - t232 <= 128
  org #7580
t233:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
.end:
t233_end:
  assert t233_end - t233 <= 128
  org #7600
t234:
t234_end:
  assert t234_end - t234 <= 128
  org #7680
t235:
        exx
        set 2,d
        exx

.end:
t235_end:
  assert t235_end - t235 <= 128
  org #7700
t236:
        exx
        set 2,d
        exx

.end:
t236_end:
  assert t236_end - t236 <= 128
  org #7780
t237:
        ld a,Q_OP1
        add a,iyl
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
.i_adc:
        ex af,af'
        ld a,b
        adc a,(hl)
.adc_daa:
        nop
        ld b,a
        ld c,a
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t237_end:
  assert t237_end - t237 <= 128
  org #7800
t238:
        ld a,(Q_OPA1)
        add a,iyl
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
.i_adc:
        ex af,af'
        ld a,b
        adc a,(hl)
.adc_daa:
        nop
        ld b,a
        ld c,a
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t238_end:
  assert t238_end - t238 <= 128
  org #7880
t239:
t239_end:
  assert t239_end - t239 <= 128
  org #7900
t240:
t240_end:
  assert t240_end - t240 <= 128
  org #7980
t241:
t241_end:
  assert t241_end - t241 <= 128
  org #7a00
t242:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
.i_adc:
        ex af,af'
        ld a,b
        adc a,(hl)
.adc_daa:
        nop
        ld b,a
        ld c,a
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t242_end:
  assert t242_end - t242 <= 128
  org #7a80
t243:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
.i_adc:
        ex af,af'
        ld a,b
        adc a,(hl)
.adc_daa:
        nop
        ld b,a
        ld c,a
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t243_end:
  assert t243_end - t243 <= 128
  org #7b00
t244:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t244_end:
  assert t244_end - t244 <= 128
  org #7b80
t245:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t245_end:
  assert t245_end - t245 <= 128
  org #7c00
t246:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
.end:
t246_end:
  assert t246_end - t246 <= 128
  org #7c80
t247:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
        call x_sidw
.end:
t247_end:
  assert t247_end - t247 <= 128
  org #7d00
t248:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ex af,af'
        rr (hl)
        ld c,(hl)
        ex af,af'
.end:
t248_end:
  assert t248_end - t248 <= 128
  org #7d80
t249:
t249_end:
  assert t249_end - t249 <= 128
  org #7e00
t250:
t250_end:
  assert t250_end - t250 <= 128
  org #7e80
t251:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (hl),b

.end:
t251_end:
  assert t251_end - t251 <= 128
  org #7f00
t252:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (hl),b

.end:
t252_end:
  assert t252_end - t252 <= 128
  org #7f80
t253:
t253_end:
  assert t253_end - t253 <= 128
  org #8000
t254:
t254_end:
  assert t254_end - t254 <= 128
  org #8080
t255:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        ld (hl),a

.end:
t255_end:
  assert t255_end - t255 <= 128
  org #8100
t256:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        ld (hl),a

.end:
t256_end:
  assert t256_end - t256 <= 128
  org #8180
t257:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld (hl),b

.end:
t257_end:
  assert t257_end - t257 <= 128
  org #8200
t258:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld (hl),b

.end:
t258_end:
  assert t258_end - t258 <= 128
  org #8280
t259:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld a,iyh
        ld (hl),a

.end:
t259_end:
  assert t259_end - t259 <= 128
  org #8300
t260:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld a,iyh
        ld (hl),a

.end:
t260_end:
  assert t260_end - t260 <= 128
  org #8380
t261:
t261_end:
  assert t261_end - t261 <= 128
  org #8400
t262:
        dec iyl
        ld c,iyl

.end:
t262_end:
  assert t262_end - t262 <= 128
  org #8480
t263:
        dec iyl
        ld c,iyl

.end:
t263_end:
  assert t263_end - t263 <= 128
  org #8500
t264:
        ld hl,Q_OPA1
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
        ld a,b
        and c
        ld c,a
.end:
t264_end:
  assert t264_end - t264 <= 128
  org #8580
t265:
        ld hl,Q_OPA1
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
        ld a,b
        and c
        ld c,a
.end:
t265_end:
  assert t265_end - t265 <= 128
  org #8600
t266:
        ld hl,Q_OPA1
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
.end:
t266_end:
  assert t266_end - t266 <= 128
  org #8680
t267:
        ld hl,Q_OPA1
        ld c,(hl)
        ld a,c
        and %01000000
        exx
        ld e,a
        exx
.end:
t267_end:
  assert t267_end - t267 <= 128
  org #8700
t268:
        ld b,iyh
        ld c,b

.end:
t268_end:
  assert t268_end - t268 <= 128
  org #8780
t269:
        ld b,iyh
        ld c,b

.end:
t269_end:
  assert t269_end - t269 <= 128
  org #8800
t270:
t270_end:
  assert t270_end - t270 <= 128
  org #8880
t271:
        ld hl,Q_ABS
        ld a,iyl
        ld (hl),a
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t271_end:
  assert t271_end - t271 <= 128
  org #8900
t272:
        ld hl,(Q_OPA1)
        ld a,iyl
        ld (hl),a
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t272_end:
  assert t272_end - t272 <= 128
  org #8980
t273:
        ld hl,Q_ABS
        ld a,iyl
        ld (hl),a
.end:
t273_end:
  assert t273_end - t273 <= 128
  org #8a00
t274:
        ld hl,Q_ABS
        ld a,iyl
        ld (hl),a
        call x_sidw
.end:
t274_end:
  assert t274_end - t274 <= 128
  org #8a80
t275:
        ld hl,(Q_OPA1)
        ld a,iyl
        ld (hl),a
.end:
t275_end:
  assert t275_end - t275 <= 128
  org #8b00
t276:
        ld hl,Q_ABS
        ld (hl),b
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t276_end:
  assert t276_end - t276 <= 128
  org #8b80
t277:
        ld hl,(Q_OPA1)
        ld (hl),b
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t277_end:
  assert t277_end - t277 <= 128
  org #8c00
t278:
        ld hl,Q_ABS
        ld (hl),b
.end:
t278_end:
  assert t278_end - t278 <= 128
  org #8c80
t279:
        ld hl,Q_ABS
        ld (hl),b
        call x_sidw
.end:
t279_end:
  assert t279_end - t279 <= 128
  org #8d00
t280:
        ld hl,(Q_OPA1)
        ld (hl),b
.end:
t280_end:
  assert t280_end - t280 <= 128
  org #8d80
t281:
        ld hl,Q_ABS
        ld a,iyh
        ld (hl),a
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t281_end:
  assert t281_end - t281 <= 128
  org #8e00
t282:
        ld hl,(Q_OPA1)
        ld a,iyh
        ld (hl),a
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t282_end:
  assert t282_end - t282 <= 128
  org #8e80
t283:
        ld hl,Q_ABS
        ld a,iyh
        ld (hl),a
.end:
t283_end:
  assert t283_end - t283 <= 128
  org #8f00
t284:
        ld hl,Q_ABS
        ld a,iyh
        ld (hl),a
        call x_sidw
.end:
t284_end:
  assert t284_end - t284 <= 128
  org #8f80
t285:
        ld hl,(Q_OPA1)
        ld a,iyh
        ld (hl),a
.end:
t285_end:
  assert t285_end - t285 <= 128
  org #9000
t286:
t286_end:
  assert t286_end - t286 <= 128
  org #9080
t287:
        ex af,af'
        jr c,.n
        ex af,af'
        jp Q_TGT
.n:
        ex af,af'
t287_end:
  assert t287_end - t287 <= 128
  org #9100
t288:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld (hl),b
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t288_end:
  assert t288_end - t288 <= 128
  org #9180
t289:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld (hl),b
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t289_end:
  assert t289_end - t289 <= 128
  org #9200
t290:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld (hl),b
.end:
t290_end:
  assert t290_end - t290 <= 128
  org #9280
t291:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld (hl),b
        call x_sidw
.end:
t291_end:
  assert t291_end - t291 <= 128
  org #9300
t292:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld (hl),b
.end:
t292_end:
  assert t292_end - t292 <= 128
  org #9380
t293:
t293_end:
  assert t293_end - t293 <= 128
  org #9400
t294:
t294_end:
  assert t294_end - t294 <= 128
  org #9480
t295:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        ld (hl),a

.end:
t295_end:
  assert t295_end - t295 <= 128
  org #9500
t296:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        ld (hl),a

.end:
t296_end:
  assert t296_end - t296 <= 128
  org #9580
t297:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld (hl),b

.end:
t297_end:
  assert t297_end - t297 <= 128
  org #9600
t298:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld (hl),b

.end:
t298_end:
  assert t298_end - t298 <= 128
  org #9680
t299:
        ld a,Q_OP1
        add a,iyl
        ld l,a
        ld h,zero_page_msb
        ld a,iyh
        ld (hl),a

.end:
t299_end:
  assert t299_end - t299 <= 128
  org #9700
t300:
        ld a,(Q_OPA1)
        add a,iyl
        ld l,a
        ld h,zero_page_msb
        ld a,iyh
        ld (hl),a

.end:
t300_end:
  assert t300_end - t300 <= 128
  org #9780
t301:
t301_end:
  assert t301_end - t301 <= 128
  org #9800
t302:
        ld b,iyl
        ld c,b

.end:
t302_end:
  assert t302_end - t302 <= 128
  org #9880
t303:
        ld b,iyl
        ld c,b

.end:
t303_end:
  assert t303_end - t303 <= 128
  org #9900
t304:
        ld a,Q_OP1
        add a,iyl
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld (hl),b
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t304_end:
  assert t304_end - t304 <= 128
  org #9980
t305:
        ld a,(Q_OPA1)
        add a,iyl
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld (hl),b
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t305_end:
  assert t305_end - t305 <= 128
  org #9a00
t306:
        ld a,Q_OP1
        add a,iyl
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld (hl),b
.end:
t306_end:
  assert t306_end - t306 <= 128
  org #9a80
t307:
        ld a,Q_OP1
        add a,iyl
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld (hl),b
        call x_sidw
.end:
t307_end:
  assert t307_end - t307 <= 128
  org #9b00
t308:
        ld a,(Q_OPA1)
        add a,iyl
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld (hl),b
.end:
t308_end:
  assert t308_end - t308 <= 128
  org #9b80
t309:
        ld a,iyh
        exx
        ld l,a
        exx

.end:
t309_end:
  assert t309_end - t309 <= 128
  org #9c00
t310:
        ld a,iyh
        exx
        ld l,a
        exx

.end:
t310_end:
  assert t310_end - t310 <= 128
  org #9c80
t311:
t311_end:
  assert t311_end - t311 <= 128
  org #9d00
t312:
        ld hl,Q_ABS
        ld (hl),0
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t312_end:
  assert t312_end - t312 <= 128
  org #9d80
t313:
        ld hl,(Q_OPA1)
        ld (hl),0
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t313_end:
  assert t313_end - t313 <= 128
  org #9e00
t314:
        ld hl,Q_ABS
        ld (hl),0
.end:
t314_end:
  assert t314_end - t314 <= 128
  org #9e80
t315:
        ld hl,Q_ABS
        ld (hl),0
        call x_sidw
.end:
t315_end:
  assert t315_end - t315 <= 128
  org #9f00
t316:
        ld hl,(Q_OPA1)
        ld (hl),0
.end:
t316_end:
  assert t316_end - t316 <= 128
  org #9f80
t317:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld (hl),b
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t317_end:
  assert t317_end - t317 <= 128
  org #a000
t318:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld (hl),b
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t318_end:
  assert t318_end - t318 <= 128
  org #a080
t319:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld (hl),b
.end:
t319_end:
  assert t319_end - t319 <= 128
  org #a100
t320:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld (hl),b
        call x_sidw
.end:
t320_end:
  assert t320_end - t320 <= 128
  org #a180
t321:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld (hl),b
.end:
t321_end:
  assert t321_end - t321 <= 128
  org #a200
t322:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld (hl),0
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t322_end:
  assert t322_end - t322 <= 128
  org #a280
t323:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld (hl),0
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t323_end:
  assert t323_end - t323 <= 128
  org #a300
t324:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld (hl),0
.end:
t324_end:
  assert t324_end - t324 <= 128
  org #a380
t325:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld (hl),0
        call x_sidw
.end:
t325_end:
  assert t325_end - t325 <= 128
  org #a400
t326:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld (hl),0
.end:
t326_end:
  assert t326_end - t326 <= 128
  org #a480
t327:
t327_end:
  assert t327_end - t327 <= 128
  org #a500
t328:
        ld a,Q_OP1
        ld c,a
        ld iyl,c

.end:
t328_end:
  assert t328_end - t328 <= 128
  org #a580
t329:
        ld a,(Q_OPA1)
        ld c,a
        ld iyl,c

.end:
t329_end:
  assert t329_end - t329 <= 128
  org #a600
t330:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld b,(hl)
        ld c,b

.end:
t330_end:
  assert t330_end - t330 <= 128
  org #a680
t331:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld b,(hl)
        ld c,b

.end:
t331_end:
  assert t331_end - t331 <= 128
  org #a700
t332:
        ld a,Q_OP1
        ld iyh,a
        ld c,a

.end:
t332_end:
  assert t332_end - t332 <= 128
  org #a780
t333:
        ld a,(Q_OPA1)
        ld iyh,a
        ld c,a

.end:
t333_end:
  assert t333_end - t333 <= 128
  org #a800
t334:
t334_end:
  assert t334_end - t334 <= 128
  org #a880
t335:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld c,(hl)
        ld iyl,c

.end:
t335_end:
  assert t335_end - t335 <= 128
  org #a900
t336:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld c,(hl)
        ld iyl,c

.end:
t336_end:
  assert t336_end - t336 <= 128
  org #a980
t337:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld b,(hl)
        ld c,b

.end:
t337_end:
  assert t337_end - t337 <= 128
  org #aa00
t338:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld b,(hl)
        ld c,b

.end:
t338_end:
  assert t338_end - t338 <= 128
  org #aa80
t339:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld c,(hl)
        ld iyh,c

.end:
t339_end:
  assert t339_end - t339 <= 128
  org #ab00
t340:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld c,(hl)
        ld iyh,c

.end:
t340_end:
  assert t340_end - t340 <= 128
  org #ab80
t341:
t341_end:
  assert t341_end - t341 <= 128
  org #ac00
t342:
        ld iyl,b
        ld c,b

.end:
t342_end:
  assert t342_end - t342 <= 128
  org #ac80
t343:
        ld iyl,b
        ld c,b

.end:
t343_end:
  assert t343_end - t343 <= 128
  org #ad00
t344:
        ld a,Q_OP1
        ld b,a
        ld c,b

.end:
t344_end:
  assert t344_end - t344 <= 128
  org #ad80
t345:
        ld a,(Q_OPA1)
        ld b,a
        ld c,b

.end:
t345_end:
  assert t345_end - t345 <= 128
  org #ae00
t346:
        ld iyh,b
        ld c,b

.end:
t346_end:
  assert t346_end - t346 <= 128
  org #ae80
t347:
        ld iyh,b
        ld c,b

.end:
t347_end:
  assert t347_end - t347 <= 128
  org #af00
t348:
t348_end:
  assert t348_end - t348 <= 128
  org #af80
t349:
        ld hl,Q_ABS
        ld c,(hl)
        ld iyl,c

.end:
t349_end:
  assert t349_end - t349 <= 128
  org #b000
t350:
        ld hl,(Q_OPA1)
        ld c,(hl)
        ld iyl,c

.end:
t350_end:
  assert t350_end - t350 <= 128
  org #b080
t351:
        ld hl,Q_ABS
        ld b,(hl)
        ld c,b

.end:
t351_end:
  assert t351_end - t351 <= 128
  org #b100
t352:
        ld hl,(Q_OPA1)
        ld b,(hl)
        ld c,b

.end:
t352_end:
  assert t352_end - t352 <= 128
  org #b180
t353:
        ld hl,Q_ABS
        ld c,(hl)
        ld iyh,c

.end:
t353_end:
  assert t353_end - t353 <= 128
  org #b200
t354:
        ld hl,(Q_OPA1)
        ld c,(hl)
        ld iyh,c

.end:
t354_end:
  assert t354_end - t354 <= 128
  org #b280
t355:
t355_end:
  assert t355_end - t355 <= 128
  org #b300
t356:
        ex af,af'
        jr nc,.n
        ex af,af'
        jp Q_TGT
.n:
        ex af,af'
t356_end:
  assert t356_end - t356 <= 128
  org #b380
t357:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld b,(hl)
        ld c,b

.end:
t357_end:
  assert t357_end - t357 <= 128
  org #b400
t358:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld b,(hl)
        ld c,b

.end:
t358_end:
  assert t358_end - t358 <= 128
  org #b480
t359:
t359_end:
  assert t359_end - t359 <= 128
  org #b500
t360:
t360_end:
  assert t360_end - t360 <= 128
  org #b580
t361:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld c,(hl)
        ld iyl,c

.end:
t361_end:
  assert t361_end - t361 <= 128
  org #b600
t362:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld c,(hl)
        ld iyl,c

.end:
t362_end:
  assert t362_end - t362 <= 128
  org #b680
t363:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld b,(hl)
        ld c,b

.end:
t363_end:
  assert t363_end - t363 <= 128
  org #b700
t364:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld b,(hl)
        ld c,b

.end:
t364_end:
  assert t364_end - t364 <= 128
  org #b780
t365:
        ld a,Q_OP1
        add a,iyl
        ld l,a
        ld h,zero_page_msb
        ld c,(hl)
        ld iyh,c

.end:
t365_end:
  assert t365_end - t365 <= 128
  org #b800
t366:
        ld a,(Q_OPA1)
        add a,iyl
        ld l,a
        ld h,zero_page_msb
        ld c,(hl)
        ld iyh,c

.end:
t366_end:
  assert t366_end - t366 <= 128
  org #b880
t367:
t367_end:
  assert t367_end - t367 <= 128
  org #b900
t368:
        exx
        ld e,0
        exx

.end:
t368_end:
  assert t368_end - t368 <= 128
  org #b980
t369:
        exx
        ld e,0
        exx

.end:
t369_end:
  assert t369_end - t369 <= 128
  org #ba00
t370:
        ld a,Q_OP1
        add a,iyl
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld b,(hl)
        ld c,b

.end:
t370_end:
  assert t370_end - t370 <= 128
  org #ba80
t371:
        ld a,(Q_OPA1)
        add a,iyl
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld b,(hl)
        ld c,b

.end:
t371_end:
  assert t371_end - t371 <= 128
  org #bb00
t372:
        exx
        ld a,l
        exx
        ld iyh,a
        ld c,a

.end:
t372_end:
  assert t372_end - t372 <= 128
  org #bb80
t373:
        exx
        ld a,l
        exx
        ld iyh,a
        ld c,a

.end:
t373_end:
  assert t373_end - t373 <= 128
  org #bc00
t374:
t374_end:
  assert t374_end - t374 <= 128
  org #bc80
t375:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld c,(hl)
        ld iyl,c

.end:
t375_end:
  assert t375_end - t375 <= 128
  org #bd00
t376:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld c,(hl)
        ld iyl,c

.end:
t376_end:
  assert t376_end - t376 <= 128
  org #bd80
t377:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld b,(hl)
        ld c,b

.end:
t377_end:
  assert t377_end - t377 <= 128
  org #be00
t378:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld b,(hl)
        ld c,b

.end:
t378_end:
  assert t378_end - t378 <= 128
  org #be80
t379:
        ld a,Q_OP1
        add a,iyl
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ld c,(hl)
        ld iyh,c

.end:
t379_end:
  assert t379_end - t379 <= 128
  org #bf00
t380:
        ld a,(Q_OPA1)
        add a,iyl
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ld c,(hl)
        ld iyh,c

.end:
t380_end:
  assert t380_end - t380 <= 128
  org #bf80
t381:
t381_end:
  assert t381_end - t381 <= 128
  org #c000
t382:
        ld hl,Q_OPA1
        ex af,af'
        ld a,iyl
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t382_end:
  assert t382_end - t382 <= 128
  org #c080
t383:
        ld hl,Q_OPA1
        ex af,af'
        ld a,iyl
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t383_end:
  assert t383_end - t383 <= 128
  org #c100
t384:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ex af,af'
        ld a,b
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t384_end:
  assert t384_end - t384 <= 128
  org #c180
t385:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ex af,af'
        ld a,b
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t385_end:
  assert t385_end - t385 <= 128
  org #c200
t386:
t386_end:
  assert t386_end - t386 <= 128
  org #c280
t387:
t387_end:
  assert t387_end - t387 <= 128
  org #c300
t388:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        ld a,iyl
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t388_end:
  assert t388_end - t388 <= 128
  org #c380
t389:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        ld a,iyl
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t389_end:
  assert t389_end - t389 <= 128
  org #c400
t390:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        ld a,b
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t390_end:
  assert t390_end - t390 <= 128
  org #c480
t391:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        ld a,b
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t391_end:
  assert t391_end - t391 <= 128
  org #c500
t392:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        dec (hl)
        ld c,(hl)

.end:
t392_end:
  assert t392_end - t392 <= 128
  org #c580
t393:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        dec (hl)
        ld c,(hl)

.end:
t393_end:
  assert t393_end - t393 <= 128
  org #c600
t394:
t394_end:
  assert t394_end - t394 <= 128
  org #c680
t395:
        inc iyl
        ld c,iyl

.end:
t395_end:
  assert t395_end - t395 <= 128
  org #c700
t396:
        inc iyl
        ld c,iyl

.end:
t396_end:
  assert t396_end - t396 <= 128
  org #c780
t397:
        ld hl,Q_OPA1
        ex af,af'
        ld a,b
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t397_end:
  assert t397_end - t397 <= 128
  org #c800
t398:
        ld hl,Q_OPA1
        ex af,af'
        ld a,b
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t398_end:
  assert t398_end - t398 <= 128
  org #c880
t399:
        dec iyh
        ld c,iyh

.end:
t399_end:
  assert t399_end - t399 <= 128
  org #c900
t400:
        dec iyh
        ld c,iyh

.end:
t400_end:
  assert t400_end - t400 <= 128
  org #c980
t401:
t401_end:
  assert t401_end - t401 <= 128
  org #ca00
t402:
        ld hl,Q_ABS
        ex af,af'
        ld a,iyl
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t402_end:
  assert t402_end - t402 <= 128
  org #ca80
t403:
        ld hl,(Q_OPA1)
        ex af,af'
        ld a,iyl
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t403_end:
  assert t403_end - t403 <= 128
  org #cb00
t404:
        ld hl,Q_ABS
        ex af,af'
        ld a,b
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t404_end:
  assert t404_end - t404 <= 128
  org #cb80
t405:
        ld hl,(Q_OPA1)
        ex af,af'
        ld a,b
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t405_end:
  assert t405_end - t405 <= 128
  org #cc00
t406:
        ld hl,Q_ABS
        dec (hl)
        ld c,(hl)
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t406_end:
  assert t406_end - t406 <= 128
  org #cc80
t407:
        ld hl,(Q_OPA1)
        dec (hl)
        ld c,(hl)
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t407_end:
  assert t407_end - t407 <= 128
  org #cd00
t408:
        ld hl,Q_ABS
        dec (hl)
        ld c,(hl)
.end:
t408_end:
  assert t408_end - t408 <= 128
  org #cd80
t409:
        ld hl,Q_ABS
        dec (hl)
        ld c,(hl)
        call x_sidw
.end:
t409_end:
  assert t409_end - t409 <= 128
  org #ce00
t410:
        ld hl,(Q_OPA1)
        dec (hl)
        ld c,(hl)
.end:
t410_end:
  assert t410_end - t410 <= 128
  org #ce80
t411:
t411_end:
  assert t411_end - t411 <= 128
  org #cf00
t412:
        inc c
        dec c
        jp nz,Q_TGT
t412_end:
  assert t412_end - t412 <= 128
  org #cf80
t413:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
        ex af,af'
        ld a,b
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t413_end:
  assert t413_end - t413 <= 128
  org #d000
t414:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
        ex af,af'
        ld a,b
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t414_end:
  assert t414_end - t414 <= 128
  org #d080
t415:
t415_end:
  assert t415_end - t415 <= 128
  org #d100
t416:
t416_end:
  assert t416_end - t416 <= 128
  org #d180
t417:
t417_end:
  assert t417_end - t417 <= 128
  org #d200
t418:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        ld a,b
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t418_end:
  assert t418_end - t418 <= 128
  org #d280
t419:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        ld a,b
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t419_end:
  assert t419_end - t419 <= 128
  org #d300
t420:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        dec (hl)
        ld c,(hl)

.end:
t420_end:
  assert t420_end - t420 <= 128
  org #d380
t421:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        dec (hl)
        ld c,(hl)

.end:
t421_end:
  assert t421_end - t421 <= 128
  org #d400
t422:
t422_end:
  assert t422_end - t422 <= 128
  org #d480
t423:
        ld de,Q_CUR6
        jp x_emul
t423_end:
  assert t423_end - t423 <= 128
  org #d500
t424:
        ld a,Q_OP1
        add a,iyl
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ex af,af'
        ld a,b
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t424_end:
  assert t424_end - t424 <= 128
  org #d580
t425:
        ld a,(Q_OPA1)
        add a,iyl
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ex af,af'
        ld a,b
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t425_end:
  assert t425_end - t425 <= 128
  org #d600
t426:
t426_end:
  assert t426_end - t426 <= 128
  org #d680
t427:
t427_end:
  assert t427_end - t427 <= 128
  org #d700
t428:
t428_end:
  assert t428_end - t428 <= 128
  org #d780
t429:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        ex af,af'
        ld a,b
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t429_end:
  assert t429_end - t429 <= 128
  org #d800
t430:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        ex af,af'
        ld a,b
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t430_end:
  assert t430_end - t430 <= 128
  org #d880
t431:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        dec (hl)
        ld c,(hl)
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t431_end:
  assert t431_end - t431 <= 128
  org #d900
t432:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        dec (hl)
        ld c,(hl)
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t432_end:
  assert t432_end - t432 <= 128
  org #d980
t433:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        dec (hl)
        ld c,(hl)
.end:
t433_end:
  assert t433_end - t433 <= 128
  org #da00
t434:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        dec (hl)
        ld c,(hl)
        call x_sidw
.end:
t434_end:
  assert t434_end - t434 <= 128
  org #da80
t435:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        dec (hl)
        ld c,(hl)
.end:
t435_end:
  assert t435_end - t435 <= 128
  org #db00
t436:
t436_end:
  assert t436_end - t436 <= 128
  org #db80
t437:
        ld hl,Q_OPA1
        ex af,af'
        ld a,iyh
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t437_end:
  assert t437_end - t437 <= 128
  org #dc00
t438:
        ld hl,Q_OPA1
        ex af,af'
        ld a,iyh
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t438_end:
  assert t438_end - t438 <= 128
  org #dc80
t439:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
.i_sbc:
        ex af,af'
        ccf
        ld a,b
        sbc a,(hl)
.sbc_daa:
        nop
        ld b,a
        ld c,a
        ccf
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t439_end:
  assert t439_end - t439 <= 128
  org #dd00
t440:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
.i_sbc:
        ex af,af'
        ccf
        ld a,b
        sbc a,(hl)
.sbc_daa:
        nop
        ld b,a
        ld c,a
        ccf
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t440_end:
  assert t440_end - t440 <= 128
  org #dd80
t441:
t441_end:
  assert t441_end - t441 <= 128
  org #de00
t442:
t442_end:
  assert t442_end - t442 <= 128
  org #de80
t443:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        ld a,iyh
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t443_end:
  assert t443_end - t443 <= 128
  org #df00
t444:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ex af,af'
        ld a,iyh
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t444_end:
  assert t444_end - t444 <= 128
  org #df80
t445:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
.i_sbc:
        ex af,af'
        ccf
        ld a,b
        sbc a,(hl)
.sbc_daa:
        nop
        ld b,a
        ld c,a
        ccf
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t445_end:
  assert t445_end - t445 <= 128
  org #e000
t446:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
.i_sbc:
        ex af,af'
        ccf
        ld a,b
        sbc a,(hl)
.sbc_daa:
        nop
        ld b,a
        ld c,a
        ccf
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t446_end:
  assert t446_end - t446 <= 128
  org #e080
t447:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        inc (hl)
        ld c,(hl)

.end:
t447_end:
  assert t447_end - t447 <= 128
  org #e100
t448:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        inc (hl)
        ld c,(hl)

.end:
t448_end:
  assert t448_end - t448 <= 128
  org #e180
t449:
t449_end:
  assert t449_end - t449 <= 128
  org #e200
t450:
        inc iyh
        ld c,iyh

.end:
t450_end:
  assert t450_end - t450 <= 128
  org #e280
t451:
        inc iyh
        ld c,iyh

.end:
t451_end:
  assert t451_end - t451 <= 128
  org #e300
t452:
        ld hl,Q_OPA1
.i_sbc:
        ex af,af'
        ccf
        ld a,b
        sbc a,(hl)
.sbc_daa:
        nop
        ld b,a
        ld c,a
        ccf
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t452_end:
  assert t452_end - t452 <= 128
  org #e380
t453:
        ld hl,Q_OPA1
.i_sbc:
        ex af,af'
        ccf
        ld a,b
        sbc a,(hl)
.sbc_daa:
        nop
        ld b,a
        ld c,a
        ccf
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t453_end:
  assert t453_end - t453 <= 128
  org #e400
t454:
t454_end:
  assert t454_end - t454 <= 128
  org #e480
t455:
t455_end:
  assert t455_end - t455 <= 128
  org #e500
t456:
        ld hl,Q_ABS
        ex af,af'
        ld a,iyh
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t456_end:
  assert t456_end - t456 <= 128
  org #e580
t457:
        ld hl,(Q_OPA1)
        ex af,af'
        ld a,iyh
        sub (hl)
        ld c,a
        ccf
        ex af,af'

.end:
t457_end:
  assert t457_end - t457 <= 128
  org #e600
t458:
        ld hl,Q_ABS
.i_sbc:
        ex af,af'
        ccf
        ld a,b
        sbc a,(hl)
.sbc_daa:
        nop
        ld b,a
        ld c,a
        ccf
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t458_end:
  assert t458_end - t458 <= 128
  org #e680
t459:
        ld hl,(Q_OPA1)
.i_sbc:
        ex af,af'
        ccf
        ld a,b
        sbc a,(hl)
.sbc_daa:
        nop
        ld b,a
        ld c,a
        ccf
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t459_end:
  assert t459_end - t459 <= 128
  org #e700
t460:
        ld hl,Q_ABS
        inc (hl)
        ld c,(hl)
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t460_end:
  assert t460_end - t460 <= 128
  org #e780
t461:
        ld hl,(Q_OPA1)
        inc (hl)
        ld c,(hl)
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t461_end:
  assert t461_end - t461 <= 128
  org #e800
t462:
        ld hl,Q_ABS
        inc (hl)
        ld c,(hl)
.end:
t462_end:
  assert t462_end - t462 <= 128
  org #e880
t463:
        ld hl,Q_ABS
        inc (hl)
        ld c,(hl)
        call x_sidw
.end:
t463_end:
  assert t463_end - t463 <= 128
  org #e900
t464:
        ld hl,(Q_OPA1)
        inc (hl)
        ld c,(hl)
.end:
t464_end:
  assert t464_end - t464 <= 128
  org #e980
t465:
t465_end:
  assert t465_end - t465 <= 128
  org #ea00
t466:
        inc c
        dec c
        jp z,Q_TGT
t466_end:
  assert t466_end - t466 <= 128
  org #ea80
t467:
        ld a,Q_OP1
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
.i_sbc:
        ex af,af'
        ccf
        ld a,b
        sbc a,(hl)
.sbc_daa:
        nop
        ld b,a
        ld c,a
        ccf
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t467_end:
  assert t467_end - t467 <= 128
  org #eb00
t468:
        ld a,(Q_OPA1)
        ld l,a
        ld h,zero_page_msb
        ld a,iyl
        add a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        adc a,h
        sub l
        ld h,a
.i_sbc:
        ex af,af'
        ccf
        ld a,b
        sbc a,(hl)
.sbc_daa:
        nop
        ld b,a
        ld c,a
        ccf
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t468_end:
  assert t468_end - t468 <= 128
  org #eb80
t469:
t469_end:
  assert t469_end - t469 <= 128
  org #ec00
t470:
t470_end:
  assert t470_end - t470 <= 128
  org #ec80
t471:
t471_end:
  assert t471_end - t471 <= 128
  org #ed00
t472:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
.i_sbc:
        ex af,af'
        ccf
        ld a,b
        sbc a,(hl)
.sbc_daa:
        nop
        ld b,a
        ld c,a
        ccf
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t472_end:
  assert t472_end - t472 <= 128
  org #ed80
t473:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
.i_sbc:
        ex af,af'
        ccf
        ld a,b
        sbc a,(hl)
.sbc_daa:
        nop
        ld b,a
        ld c,a
        ccf
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t473_end:
  assert t473_end - t473 <= 128
  org #ee00
t474:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        inc (hl)
        ld c,(hl)

.end:
t474_end:
  assert t474_end - t474 <= 128
  org #ee80
t475:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld h,zero_page_msb
        inc (hl)
        ld c,(hl)

.end:
t475_end:
  assert t475_end - t475 <= 128
  org #ef00
t476:
t476_end:
  assert t476_end - t476 <= 128
  org #ef80
t477:
        ld de,Q_CUR6
        jp x_emul
t477_end:
  assert t477_end - t477 <= 128
  org #f000
t478:
        ld a,Q_OP1
        add a,iyl
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
.i_sbc:
        ex af,af'
        ccf
        ld a,b
        sbc a,(hl)
.sbc_daa:
        nop
        ld b,a
        ld c,a
        ccf
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t478_end:
  assert t478_end - t478 <= 128
  org #f080
t479:
        ld a,(Q_OPA1)
        add a,iyl
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
.i_sbc:
        ex af,af'
        ccf
        ld a,b
        sbc a,(hl)
.sbc_daa:
        nop
        ld b,a
        ld c,a
        ccf
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t479_end:
  assert t479_end - t479 <= 128
  org #f100
t480:
t480_end:
  assert t480_end - t480 <= 128
  org #f180
t481:
t481_end:
  assert t481_end - t481 <= 128
  org #f200
t482:
t482_end:
  assert t482_end - t482 <= 128
  org #f280
t483:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
.i_sbc:
        ex af,af'
        ccf
        ld a,b
        sbc a,(hl)
.sbc_daa:
        nop
        ld b,a
        ld c,a
        ccf
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t483_end:
  assert t483_end - t483 <= 128
  org #f300
t484:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
.i_sbc:
        ex af,af'
        ccf
        ld a,b
        sbc a,(hl)
.sbc_daa:
        nop
        ld b,a
        ld c,a
        ccf
        exx
        jp pe,.adcsbc_v
        ld e,%00000000
        exx
        ex af,af'
        jp .end
.adcsbc_v:
        ld e,%01000000
        exx
        ex af,af'

.end:
t484_end:
  assert t484_end - t484 <= 128
  org #f380
t485:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        inc (hl)
        ld c,(hl)
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t485_end:
  assert t485_end - t485 <= 128
  org #f400
t486:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        inc (hl)
        ld c,(hl)
        ld a,h
        cp #d4
        call z,x_sidw
.end:
t486_end:
  assert t486_end - t486 <= 128
  org #f480
t487:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        inc (hl)
        ld c,(hl)
.end:
t487_end:
  assert t487_end - t487 <= 128
  org #f500
t488:
        ld a,Q_OP1
        add a,iyh
        ld l,a
        ld a,Q_OP2
        adc a,0
        ld h,a
        inc (hl)
        ld c,(hl)
        call x_sidw
.end:
t488_end:
  assert t488_end - t488 <= 128
  org #f580
t489:
        ld a,(Q_OPA1)
        add a,iyh
        ld l,a
        ld a,(Q_OPA1+1)
        adc a,0
        ld h,a
        inc (hl)
        ld c,(hl)
.end:
t489_end:
  assert t489_end - t489 <= 128
  org #f600
t490:
t490_end:
  assert t490_end - t490 <= 128
  savebin "xt.bin", #100, 62848
