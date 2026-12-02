' SIDXLAT - a C64 .SID tune's 6502 code translated to Z80 on the CPC itself, for CPC SID (the
' Amstrad 6128 Plus SID player): the tune's code found from its init and play, each instruction
' made into Z80 from XTEMPL.BIN's templates (two passes, like an assembler: where everything goes,
' then the bytes), the player's parts placed round the memory the tune uses, TUNE.BIN written,
' then CPCSID.BIN loaded and started. The full tune stays in TUNE.BIN as its data.
' The same steps as tools/tunebuild.js (static), so TUNE.BIN can be checked byte for byte
' against tools/sidxlat_ref.js.
' (c) 2026 Cyborg Unicorn Pty Ltd
'
' Memory: this program and its arrays round the window (#4000-#7FFF), where the Memory class's
' pages come in: TUNE.BIN being made, XTEMPL.BIN, the flags (a byte for each byte of the tune:
' 1 an instruction starts here, 2 its opcode written by an absolute store, 4 a map target, 8 an
' operand written, 16 a stub, 32 x its length, 128 written by an absolute store; then the walk's
' stack, then the list of instructions), the Z80 address of each byte
' (two pages: 8K of tune each). The work on each byte is done with its page in the window
' (Peek, Poke); what a step needs from another page comes with Memory.ReadByte and the rest.

Option Explicit
Option Turbo
Option ROM Enable All
Option Memory Reserved &H4000, &H4000

Const TB = &H4000                       ' TUNE.BIN, in its page in the window
Const MAXT = 16000                      ' the longest tune (TUNE.BIN must load below #4000 anyway)

' the player (XTEMPL.BIN's header)
Dim codeLen As Integer, asicLen As Integer, asicStage As Integer, m65Len As Integer, tabLen As Integer, m65End As Integer
Dim tuneFile As Integer, hs As Integer, hdrPlaces As Integer, hdrMoves As Integer, hdrMask As Integer, hdrSong As Integer
Dim oSidw As Integer, oRts As Integer, oJmpde As Integer, oEmul As Integer
' each opcode: kind, length, mode + 4 x writes + 8 x how many templates, its entry (offset in XTEMPL.BIN)
Dim KD(255) As Byte, LN(255) As Byte, OI(255) As Byte, EN(255) As Integer
Dim TBUF(7) As Byte                     ' the template in use: its fields
Dim CBF(79) As Byte, cpos As Integer    ' an instruction's Z80 (from CBF(2)), on its way to TUNE.BIN's page

' the tune
Dim HD(127) As Byte
Dim doff As Integer, load As Integer, init As Integer, play As Integer, songs As Integer, start As Integer, tlen As Integer
Dim tname As String, tauth As String

Dim nsp As Integer, nI As Integer, FIA As Integer, FSTK As Integer, FTC As Integer
Const FUS = &H7F00                      ' (in the flags' page) the pages taken
Const FSA = &H7D00                      ' (in the flags' page) the stubs' 6502 addresses
Const FTOP = &H7D00                     ' the walk's stack and the list end below them
Dim PA(1) As Integer, pT As Integer, pX As Integer, pF As Integer   ' the pages: Z80 addresses, TUNE.BIN, XTEMPL.BIN, the flags
Dim FB As Long, XB As Long, TFB As Long ' far pointers: the flags, XTEMPL.BIN, the tune in TUNE.BIN
Dim PAB(1) As Long, PTB As Long         ' the pages' far pointers: the Z80 addresses, TUNE.BIN
Dim gO1 As Integer, gO2 As Integer, gW As Integer   ' the instruction's operand bytes

' the code
Dim pc As Integer, wr As Boolean, cb As Integer, sb As Integer, ob As Integer
Dim ns As Integer
Dim nPairs As Integer, xcLen As Integer, xlen As Integer, codeRun As Integer

' the moves
Dim MS(5) As Integer, MDS(5) As Integer, ML(5) As Integer, MK(5) As Byte, nops As Integer

Dim mask As Integer, song As Integer, rate As Integer
Dim pTab As Integer, pRing As Integer, pNoise As Integer, pCode As Integer, pXc As Integer, pMap As Integer, pLvl As Integer, pAsic As Integer
Dim i As Integer, j As Integer, o As Integer, a As Integer, r As Integer, k As Integer, f As String, s As String

' ---------------------------------------------------------------- small helpers
Function HiB(ByVal v As Integer) As Integer
	HiB = Peek(VarPtr(v) + 1)
End Function

Function U(ByVal v As Integer) As Long
	U = CLng(v) And 65535&
End Function

Function MF(ByVal ad As Integer) As Integer
	' a byte of the tune, its page not in the window: the copy beside the flags when there is
	' room for one, else from TUNE.BIN's page
	Dim q As Integer
	q = ad - load
	If q >= 0 And q < tlen Then
		If FTC <> 0 Then MF = Peek(FTC + q) Else MF = Memory.ReadByte(TFB + q)
	End If
End Function

Function ScanI(ByVal a As Integer, ByVal e As Integer) As Integer
	' the first byte from a (to e) with bit 0 set: the next instruction's flags (optimisation)
#asm
	pop hl
	ld e, (hl)
	inc hl
	ld d, (hl)
	pop hl
	ld c, (hl)
	inc hl
	ld b, (hl)
	pop hl
	ex de, hl
si_lp:
	or a
	sbc hl, bc
	add hl, bc
	jr z, si_done
	bit 0, (hl)
	jr nz, si_done
	inc hl
	jr si_lp
si_done:
	ex de, hl
	ld (hl), e
	inc hl
	ld (hl), d
#endasm
End Function

Sub OrRange(ByVal a As Integer, ByVal n As Integer, ByVal b As Integer)
	' bits b set in the n bytes from a (optimisation)
#asm
	pop hl
	ld e, (hl)
	inc hl
	ld d, (hl)
	pop hl
	ld c, (hl)
	inc hl
	ld b, (hl)
	pop hl
	ld a, (hl)
	ex de, hl
	ld e, a
or_lp:
	ld a, b
	or c
	jr z, or_done
	ld a, (hl)
	or e
	ld (hl), a
	inc hl
	dec bc
	jr or_lp
or_done:
#endasm
End Sub

Function FindW(ByVal a As Integer, ByVal n As Integer, ByVal v As Integer) As Integer
	' where word v is among the n words from a, -1 = not there (optimisation)
#asm
	pop hl
	ld e, (hl)
	inc hl
	ld d, (hl)
	pop hl
	ld c, (hl)
	inc hl
	ld b, (hl)
	pop hl
	ld a, (hl)
	ld ixl, a
	inc hl
	ld a, (hl)
	ld ixh, a
	ex de, hl
	ld de, 0
fw_lp:
	ld a, b
	or c
	jr z, fw_no
	ld a, (hl)
	inc hl
	cp ixl
	jr nz, fw_nx
	ld a, (hl)
	cp ixh
	jr z, fw_yes
fw_nx:
	inc hl
	inc de
	dec bc
	jr fw_lp
fw_no:
	ld de, -1
fw_yes:
	pop hl
	ld (hl), e
	inc hl
	ld (hl), d
#endasm
End Function

Function MFW(ByVal ad As Integer) As Integer
	Dim q As Integer
	q = ad - load
	If q >= 0 And q + 1 < tlen Then
		If FTC <> 0 Then MFW = Deek(FTC + q) Else MFW = Memory.ReadWord(TFB + q)
	Else
		MFW = MF(ad) Or (MF(ad + 1) * 256)
	End If
End Function

Function InT(ByVal ad As Integer) As Boolean
	Dim q As Integer
	q = ad - load
	InT = q >= 0 And q < tlen
End Function

Function FL(ByVal q As Integer) As Integer
	' (the flags' page in the window)
	FL = Peek(TB + q)
End Function
Function IsI(ByVal q As Integer) As Boolean
	IsI = (FL(q) And 1) <> 0
End Function
Sub SetF(ByVal ad As Integer, ByVal b As Integer)
	' (the flags' page in the window)
	Dim q As Integer
	q = ad - load
	If q >= 0 And q < tlen Then Poke TB + q, Peek(TB + q) Or b
End Sub

Function Br(ByVal ad As Integer) As Integer
	' a branch's target
	Dim d As Integer
	d = MF(ad + 1)
	If d > 127 Then d = d - 256
	Br = ad + 2 + d
End Function

Function TV(ByVal op As Integer, ByVal n As Integer) As Integer
	' the opcode's template n (its offset in XTEMPL.BIN), 0 = none
	If n * 8 < (OI(op) And 56) Then
		TV = Memory.ReadWord(XB + EN(op) + 5 + n * 2)
	End If
End Function

Sub Fail(ByVal t As String)
	Print
	Print "SIDXLAT: "; t
	End
End Sub

' ---------------------------------------------------------------- the walk
' (the flags' page in the window: the flags, the stack and the list there; the tune's bytes far)
Sub Push(ByVal ad As Integer)
	Dim q As Integer
	q = ad - load
	If q >= 0 And q < tlen Then
		If (Peek(TB + q) And 1) = 0 Then
			If FSTK + nsp * 2 >= FTOP Then Fail "the tune's code has too many paths"
			Doke FSTK + nsp * 2, ad
			nsp = nsp + 1
		End If
	End If
End Sub

Sub Walk()
	Dim ad As Integer, q As Integer, op As Integer, n As Integer, kk As Integer
	nsp = 0
	Push init
	Push play
	While nsp > 0
		nsp = nsp - 1
		ad = Deek(FSTK + nsp * 2)
		q = ad - load
		If (Peek(TB + q) And 1) = 0 Then
			op = MF(ad)
			kk = KD(op)
			n = LN(op)
			If q + n - 1 < tlen Then
				Poke TB + q, Peek(TB + q) Or 1 Or (n * 32)
				Select Case kk
					Case 1
						Push ad + 2
						Push Br(ad)
					Case 2
						Push MFW(ad + 1)
					Case 3
						Push MFW(ad + 1)
						Push ad + 3
					Case 4, 5, 6
					Case Else
						Push ad + n
				End Select
			End If
		End If
	Wend
	' the instructions, in order (over the tune's copy if the list needs the room)
	nI = 0
	q = ScanI(TB, TB + tlen)
	While q < TB + tlen
		nI = nI + 1
		q = ScanI(q + 1, TB + tlen)
	Wend
	If FTC <> 0 And CLng(FIA) + nI * 2 + 2 > FTOP Then
		FIA = FTC
		FTC = 0
	End If
	nI = 0
	q = ScanI(TB, TB + tlen)
	While q < TB + tlen
		If FIA + nI * 2 + 2 > FTOP Then Fail "the tune has too many instructions"
		Doke FIA + nI * 2, q - TB
		nI = nI + 1
		q = ScanI(q + 1, TB + tlen)
	Wend
	Doke FIA + nI * 2, tlen
End Sub

Sub Marks()
	' the stores into the tune's own bytes, the map's targets, the pages used, the operands written
	Dim i As Integer, q As Integer, ad As Integer, op As Integer, w As Integer, kk As Integer, md As Integer, c As Integer, p1 As Integer, p2 As Integer
	Dim c0 As Integer, c1 As Integer
	For i = 0 To nI - 1
		q = Deek(FIA + i * 2)
		ad = load + q
		op = MF(ad)
		w = MFW(ad + 1)
		kk = KD(op)
		md = OI(op) And 3
		If (OI(op) And 4) <> 0 And (md = 1 Or md = 2) Then
			' the bytes it can write that are the tune's (abs,X / abs,Y: the 256 from w)
			c0 = w - load
			c1 = c0
			If md = 2 Then c1 = c0 + 255
			If c0 < 0 And c1 >= 0 Then c0 = 0
			If c1 >= tlen And c0 < tlen Then c1 = tlen - 1
			If c0 >= 0 And c0 <= c1 And c1 < tlen Then OrRange TB + c0, c1 - c0 + 1, 128
		End If
		If kk = 1 Then SetF Br(ad), 4
		If kk = 2 Or kk = 3 Then SetF w, 4
		If kk = 3 Then SetF ad + 3, 4
		' the pages its absolute operands reach
		If kk <> 2 And kk <> 3 And md <> 0 And md <> 3 Then
			p1 = HiB(w)
			p2 = p1
			If md = 2 Then p2 = HiB(w + 255)
			If kk = 5 Then p2 = HiB(w + 1)
			If p1 >= 2 And (p1 < &HD0 Or p1 >= &HE0) Then Poke FUS + p1, 1
			If p2 >= 2 And (p2 < &HD0 Or p2 >= &HE0) Then Poke FUS + p2, 1
		End If
	Next
	SetF init, 4
	SetF play, 4
	' the ways in; an instruction whose opcode the tune writes gets a guard (2), one with an
	' operand it writes reads it when it runs (8)
	nPairs = 0
	ad = FIA
	For i = 0 To nI - 1
		q = TB + Deek(ad)
		ad = ad + 2
		c = Peek(q)
		If (c And 5) = 5 Then nPairs = nPairs + 1
		If c And 128 Then c = c Or 2
		If c And 64 Then
			If Peek(q + 1) And 128 Then c = c Or 8
			If c And 32 Then
				If Peek(q + 2) And 128 Then c = c Or 8
			End If
		End If
		Poke q, c
	Next
End Sub

' ---------------------------------------------------------------- the code
Function FarAT(ByVal q As Integer) As Long
	If q < 8192 Then FarAT = PAB(0) + q * 2 Else FarAT = PAB(1) + (q - 8192) * 2
End Function

Sub B1(ByVal v As Integer)
	If wr Then
		CBF(cpos + 2) = v
		cpos = cpos + 1
	End If
	pc = pc + 1
End Sub

Sub Flush()
	' the instruction's Z80 into TUNE.BIN's page
	Dim c As Integer
	If cpos > 0 Then c = Memory.Copy(U(VarPtr(CBF(2))), PTB + U(ob + pc - cpos), cpos)
	cpos = 0
End Sub
Sub B2(ByVal v As Integer)
	B1 v And 255
	B1 HiB(v)
End Sub

Function Stub(ByVal ad As Integer) As Integer
	' where the code hands a 6502 address to the emulation
	' (one in the tune: its flag 16, its number where an instruction's Z80 address would be)
	Dim c As Integer, fnd As Integer, q As Integer, f As Integer
	' (an instruction's own address - a guard's - or one outside the tune: looked for in the list)
	Dim inb As Boolean
	fnd = -1
	q = ad - load
	If q >= 0 And q < tlen Then
		f = FL(q)
		inb = (f And 1) = 0
	End If
	If inb Then
		If f And 16 Then fnd = Memory.ReadWord(FarAT(q))
	ElseIf ns > 0 Then
		fnd = FindW(FSA, ns, ad)
	End If
	If fnd < 0 Then
		If ns > 255 Then Fail "too many ways into the emulation"
		Doke FSA + ns * 2, ad
		fnd = ns
		ns = ns + 1
		If inb Then
			Poke TB + q, f Or 16
			Memory.WriteWord FarAT(q), fnd
		End If
	End If
	If wr Then Stub = sb + fnd * 6
End Function

Function Target(ByVal ad As Integer) As Integer
	' a translated instruction, else a stub
	Dim q As Integer
	q = ad - load
	If q >= 0 And q < tlen Then
		If IsI(q) Then
			If wr Then Target = cb + Memory.ReadWord(FarAT(q))
			Exit Function
		End If
	End If
	Target = Stub(ad)
End Function

Sub Tm(ByVal t As Integer, ByVal ad As Integer, ByVal tg As Integer)
	' a template: its bytes, then its fields
	' (copied whole to where its bytes go, its length and fields count over the 2 bytes before,
	' which are kept; the fields after its bytes are read before anything goes over them)
	Dim n As Integer, nf As Integer, at0 As Integer, c As Integer, fo As Integer, fk As Integer, v As Integer, one As Boolean, c0 As Integer
	Dim k0 As Integer, k1 As Integer, fp As Integer
	c0 = cpos + 2
	k0 = CBF(c0 - 2)
	k1 = CBF(c0 - 1)
	c = Memory.Copy(XB + t, U(VarPtr(CBF(c0 - 2))), 64)
	n = CBF(c0 - 2)
	nf = CBF(c0 - 1)
	CBF(c0 - 2) = k0
	CBF(c0 - 1) = k1
	For c = 0 To nf - 1
		TBUF(c + c) = CBF(c0 + n + c + c)
		TBUF(c + c + 1) = CBF(c0 + n + c + c + 1)
	Next
	at0 = pc
	fp = 0
	For c = 0 To nf - 1
		fo = TBUF(fp)
		fk = TBUF(fp + 1)
		fp = fp + 2
		one = False
		v = 0
		Select Case fk
			Case 1
				v = gO1
				one = True
			Case 2
				v = gO2
				one = True
			Case 3
				v = ad + 1
			Case 4
				v = ad + 2
			Case 5
				v = gW
			Case 6
				v = Target(tg)
			Case 7
				v = ad
			Case 8
				v = HiB(ad + 2)
				one = True
			Case 9
				v = (ad + 2) And 255
				one = True
			Case 10
				v = at0 + Deek(VarPtr(CBF(c0 + fo)))
			Case 11
				v = codeRun + oSidw
			Case 12
				v = codeRun + oRts
			Case 13
				v = codeRun + oJmpde
			Case 14
				v = codeRun + oEmul
		End Select
		CBF(c0 + fo) = v And 255
		If Not one Then CBF(c0 + fo + 1) = HiB(v)
	Next
	pc = pc + n
	cpos = cpos + n
End Sub

Function TL(ByVal t As Integer) As Integer
	' a template's length
	TL = Memory.ReadByte(XB + t)
End Function

Sub Pass1()
	' where each instruction goes (from 0), the stubs in the order they are first needed, the size
	Dim q As Integer, ad As Integer, op As Integer, kk As Integer, n As Integer, lv As Boolean, falls As Boolean
	Dim v As Integer, t As Integer, md As Integer, hp As Integer, nq As Integer, r1 As Integer, fl0 As Integer, i As Integer, w As Integer
	wr = False
	pc = 0
	nq = Deek(FIA)
	For i = 0 To nI - 1
		q = nq
		nq = Deek(FIA + i * 2 + 2)
		ad = load + q
		op = MF(ad)
		kk = KD(op)
		n = LN(op)
		w = MFW(ad + 1)
		fl0 = FL(q)
		lv = (fl0 And 8) <> 0
		falls = True
		Memory.WriteWord FarAT(q), pc
		If fl0 And 2 Then
			r1 = Stub(ad)
			pc = pc + 8
		End If
		Select Case kk
			Case 1
				r1 = Target(Br(ad))
				pc = pc + TL(TV(op, 0))
			Case 2
				If lv Then
					pc = pc + 7
				Else
					r1 = Target(w)
					pc = pc + TL(TV(op, 0))
				End If
				falls = False
			Case 3
				If lv Then
					pc = pc + 15
				Else
					r1 = Target(w)
					pc = pc + TL(TV(op, 0))
				End If
				falls = False
			Case 4
				pc = pc + 3
				falls = False
			Case 5
				If lv Then pc = pc + TL(TV(op, 1)) Else pc = pc + TL(TV(op, 0))
				falls = False
			Case 6
				pc = pc + 6
				falls = False
			Case 7
			Case 8
				v = 1
				If (MF(ad + n) And &HDF) = &HD0 Then v = 0
				If lv Then v = v + 2
				pc = pc + TL(TV(op, v))
			Case Else
				pc = pc + TL(TV(op, VarOf(op, lv, w)))
		End Select
		If falls And nq <> q + n Then
			r1 = Target(ad + n)
			pc = pc + 3
		End If
	Next
	sb = pc
	pc = pc + ns * 6
End Sub

Function VarOf(ByVal op As Integer, ByVal lv As Boolean, ByVal w As Integer) As Integer
	' a normal instruction's template: const 0, live 1, a store not to the SID nw 2
	Dim v As Integer, md As Integer, hp As Integer
	If lv Then
		v = 1
	ElseIf (OI(op) And 4) <> 0 Then
		md = OI(op) And 3
		hp = HiB(w)
		If md = 1 And hp <> &HD4 Then v = 2
		If md = 2 And hp <> &HD4 And hp <> &HD3 Then v = 2
	End If
	If v <> 0 Then
		If TV(op, v) = 0 Then v = 0
	End If
	VarOf = v
End Function

Sub Pass2()
	' the bytes, at cb (TUNE.BIN's page in the window)
	Dim q As Integer, ad As Integer, op As Integer, kk As Integer, n As Integer, lv As Boolean, falls As Boolean
	Dim v As Integer, t As Integer, nq As Integer, tt As Integer, c As Integer, fl0 As Integer, i As Integer
	wr = True
	pc = cb
	cpos = 0
	nq = Deek(FIA)
	For i = 0 To nI - 1
		q = nq
		nq = Deek(FIA + i * 2 + 2)
		ad = load + q
		op = MF(ad)
		kk = KD(op)
		n = LN(op)
		gW = MFW(ad + 1)
		gO1 = gW And 255
		gO2 = HiB(gW)
		fl0 = FL(q)
		lv = (fl0 And 8) <> 0
		falls = True
		If fl0 And 2 Then
			' an opcode the tune writes: the emulation if it isn't this one
			t = Stub(ad)
			B1 &H3A
			B2 ad
			B1 &HFE
			B1 op
			B1 &HC2
			B2 t
		End If
		Select Case kk
			Case 1
				Tm TV(op, 0), ad, Br(ad)
			Case 2
				If lv Then
					B1 &HED
					B1 &H5B
					B2 ad + 1
					B1 &HC3
					B2 codeRun + oJmpde
				Else
					Tm TV(op, 0), ad, gW
				End If
				falls = False
			Case 3
				If lv Then
					B1 &HD9
					B1 &H36
					B1 HiB(ad + 2)
					B1 &H2D
					B1 &H36
					B1 (ad + 2) And 255
					B1 &H2D
					B1 &HD9
					B1 &HED
					B1 &H5B
					B2 ad + 1
					B1 &HC3
					B2 codeRun + oJmpde
				Else
					Tm TV(op, 0), ad, gW
				End If
				falls = False
			Case 4
				B1 &HC3
				B2 codeRun + oRts
				falls = False
			Case 5
				If lv Then
					Tm TV(op, 1), ad, 0
				Else
					Tm TV(op, 0), ad, 0
				End If
				falls = False
			Case 6
				B1 &H11
				B2 ad
				B1 &HC3
				B2 codeRun + oEmul
				falls = False
			Case 7
			Case 8
				v = 1
				If (MF(ad + n) And &HDF) = &HD0 Then v = 0
				If lv Then v = v + 2
				Tm TV(op, v), ad, 0
			Case Else
				Tm TV(op, VarOf(op, lv, gW)), ad, 0
		End Select
		If falls And nq <> q + n Then
			' on to the next instruction: a jump when it isn't the next one translated
			tt = Target(ad + n)
			B1 &HC3
			B2 tt
		End If
		Flush
	Next
	For c = 0 To ns - 1
		B1 &H11
		B2 Deek(FSA + c * 2)
		B1 &HC3
		B2 codeRun + oEmul
		If cpos > 60 Then Flush
	Next
	Flush
End Sub

' ---------------------------------------------------------------- the layout
Function PFree(ByVal p0 As Integer, ByVal n As Integer) As Boolean
	Dim p As Integer
	If p0 + n > 256 Then Exit Function
	For p = p0 To p0 + n - 1
		If Peek(FUS + p) <> 0 Then Exit Function
	Next
	PFree = True
End Function

Function Place(ByVal n As Integer, ByVal def As Integer, ByVal al As Integer) As Integer
	' where it was assembled for if free; else first outside the files as loaded (#0200-#9FFF), then anywhere
	Dim p As Integer, q As Integer, ps As Integer
	p = def
	If Not PFree(p, n) Then
		p = -1
		For ps = 0 To 1
			If p < 0 Then
				For q = 2 To 256 - n
					If p < 0 And (q And (al - 1)) = 0 Then
						If PFree(q, n) And (ps = 1 Or q + n <= 2 Or q >= &HA0) Then p = q
					End If
				Next
			End If
		Next
	End If
	If p < 0 Then Fail "no room for the player round this tune"
	For q = p To p + n - 1
		Poke FUS + q, 1
	Next
	Place = p
End Function

Function Ovl(ByVal a0 As Integer, ByVal n As Integer, ByVal b0 As Integer, ByVal m As Integer) As Boolean
	Ovl = U(a0) < U(b0) + U(m) And U(b0) < U(a0) + U(n)
End Function

Sub AddMove(ByVal src As Integer, ByVal dst As Integer, ByVal n As Integer)
	If src <> dst Then
		MS(nops) = src
		MDS(nops) = dst
		ML(nops) = n
		MK(nops) = 0
		nops = nops + 1
	End If
End Sub

' ================================================================ the program
Mode 1
Print "SIDXLAT - SID tune to Z80 for CPC SID"
Print
If Memory.Pages() < 5 Then Fail "this needs a 6128 (128K)"
pT = Memory.AllocPage(Memory.TypeUser)
pX = Memory.AllocPage(Memory.TypeUser)
pF = Memory.AllocPage(Memory.TypeUser)
PA(0) = Memory.AllocPage(Memory.TypeUser)
PA(1) = Memory.AllocPage(Memory.TypeUser)
If pT = 0 Or pX = 0 Or pF = 0 Or PA(0) = 0 Or PA(1) = 0 Then Fail "not enough RAM pages free"
XB = CLng(pX) * 65536 + &H4000
FB = CLng(pF) * 65536 + &H4000

' XTEMPL.BIN: the player's sizes and where its run time is, each opcode's entry, the templates
r = Memory.SelectPage(pX)
r = FileSystem.Load("XTEMPL.BIN", TB, &H4000)
If r < 0 Then Fail "XTEMPL.BIN is not on this disc"
If Peek(TB) <> 88 Or Peek(TB + 1) <> 84 Then Fail "XTEMPL.BIN is not the templates"
codeLen = Deek(TB + 4) : asicLen = Deek(TB + 6) : asicStage = Deek(TB + 8) : m65Len = Deek(TB + 10)
tabLen = Deek(TB + 12) : m65End = Deek(TB + 14) : tuneFile = Deek(TB + 16) : hs = Deek(TB + 18)
hdrPlaces = Deek(TB + 20) : hdrMoves = Deek(TB + 22) : hdrMask = Deek(TB + 24) : hdrSong = Deek(TB + 26)
oSidw = Deek(TB + 28) : oRts = Deek(TB + 30) : oJmpde = Deek(TB + 32) : oEmul = Deek(TB + 34)
For i = 0 To 255
	EN(i) = Deek(TB + 48 + i * 2)
	KD(i) = Peek(TB + EN(i))
	LN(i) = Peek(TB + EN(i) + 1)
	OI(i) = Peek(TB + EN(i) + 2) + Peek(TB + EN(i) + 3) * 4 + Peek(TB + EN(i) + 4) * 8
Next

r = System.Command("DIR")
Print
Input "SID file"; f
f = UCase$(Trim$(f))
If f = "" Then End
If InStr(f, ".") = 0 Then f = f & ".SID"

' the .SID file: its header, then the tune straight into TUNE.BIN's page after the header
r = Memory.SelectPage(pT)
j = FileSystem.Open(f, FileSystem.ForReadRaw)
If j < 0 Then Fail f & " is not there"
r = FileSystem.Read(j, VarPtr(HD(0)), &H76)
If r <> &H76 Or (HD(0) <> 80 And HD(0) <> 82) Or HD(1) <> 83 Or HD(3) <> 68 Then Fail f & " is not a SID tune"
doff = HD(6) * 256 + HD(7)
If doff > &H76 Then r = FileSystem.Read(j, VarPtr(HD(&H76)), doff - &H76)
load = HD(8) * 256 + HD(9)
init = HD(10) * 256 + HD(11)
play = HD(12) * 256 + HD(13)
songs = HD(14) * 256 + HD(15)
start = HD(16) * 256 + HD(17)
If load = 0 Then
	r = FileSystem.Read(j, VarPtr(HD(126)), 2)
	load = HD(126) + HD(127) * 256
End If
If init = 0 Then init = load
tlen = FileSystem.Read(j, TB + hs, MAXT)
If tlen = MAXT Then
	If FileSystem.ReadByte(j) >= 0 Then Fail "the tune is too long"
End If
r = FileSystem.Close(j)
If tlen <= 0 Then Fail "the tune is empty"
tname = ""
For i = 0 To 31
	If HD(&H16 + i) <> 0 And Len(tname) = i Then tname = tname & Chr$(HD(&H16 + i))
Next
tauth = ""
For i = 0 To 31
	If HD(&H36 + i) <> 0 And Len(tauth) = i Then tauth = tauth & Chr$(HD(&H36 + i))
Next
TFB = CLng(pT) * 65536 + &H4000 + hs
Print
Print tname
Print tauth
Print "&"; Hex$(load); "-&"; Hex$(load + tlen - 1); " init &"; Hex$(init); " play &"; Hex$(play)
If play = 0 Then Fail "the tune has no play address (it sets its own interrupt)"
If Not InT(init) Or Not InT(play) Then Fail "init or play is outside the tune"

song = start
If songs > 1 Then
	Print "Song (1-"; songs; ", Return for "; start; ")";
	Input s
	If s <> "" Then song = Val(s)
	If song < 1 Or song > songs Then song = start
End If
Print "Each SID voice can be:"
Print " L lazy - an AY tone or noise channel"
Print " S soft - its wave made by DMA"
mask = 0
For i = 1 To 3
	Print "Voice "; i; " (L/S)? ";
	Do
		s = UCase$(Inkey$)
	Loop While s <> "L" And s <> "S"
	Print s
	If s = "S" Then mask = mask + 2 ^ (i - 1)
Next
Print "Rate: 1) 7812Hz 2) 15625Hz ";
Do
	s = Inkey$
Loop While s <> "1" And s <> "2"
Print s
rate = Asc(s) - 49
If rate = 1 And mask <> 0 And mask <> 1 And mask <> 2 And mask <> 4 Then Print "(2-3 S at 15625Hz: too slow at 4MHz)"

' ---- the walk, the marks
Print
Print "Finding the code: ";
r = Memory.SelectPage(pF)
Poke TB, 0
i = 1
While i < tlen
	j = i
	If j > tlen - i Then j = tlen - i
	r = Memory.Copy(FB, FB + i, j)
	i = i * 2
Wend
' after the flags: a copy of the tune if there is room (the walk's stack and the list after it:
' the list goes over the copy if it needs the room)
For i = FUS To FUS + 255
	Poke i, 0
Next
FTC = 0
FSTK = TB + ((tlen + 1) And -2)
If CLng(tlen) * 2 + 2048 + 768 <= 16384& Then
	FTC = FSTK
	r = Memory.Copy(TFB, FB + tlen + (tlen And 1), tlen)
	FSTK = FSTK + ((tlen + 1) And -2)
End If
FIA = FSTK + 512
Walk
Marks
Print nI; " instructions"
If nPairs > 200 Then Fail "more than 200 ways into the code"

' ---- pass 1: where each instruction goes, how big the code is
Print "Pass 1: ";
codeRun = &H4100
PAB(0) = CLng(PA(0)) * 65536 + &H4000
PAB(1) = CLng(PA(1)) * 65536 + &H4000
PTB = CLng(pT) * 65536
Pass1
xcLen = pc
xlen = nPairs * 4 + xcLen
Print xcLen; " bytes of Z80"
If CLng(tuneFile) + hs + tlen + xlen > 16384& Then Fail "the tune and its Z80 are too long to load below #4000"

' ---- the layout: the pages taken, then where the player's parts run, big ones first
For i = HiB(load) To HiB(load + tlen - 1)
	If i < &HD0 Or i >= &HE0 Then Poke FUS + i, 1
Next
If Peek(FUS) Or Peek(FUS + 1) Or Peek(FUS + &HE) Or Peek(FUS + &H40) Then Fail "the tune uses memory the player needs (&0000-&01FF, &0E00, &4000)"
Poke FUS, 1 : Poke FUS + 1, 1 : Poke FUS + &HE, 1 : Poke FUS + &H40, 1
For i = &HD0 To HiB(m65End + 255) - 1
	Poke FUS + i, 1
Next
pTab = Place(HiB(tabLen), &H7A, 1)
pRing = Place(13, &HE0, 1)
pNoise = Place(8, &HA0, 8)
pCode = Place(HiB(codeLen + 255), &H41, 1)
pXc = Place(HiB(xlen + 255), &H10, 1)
pMap = Place(4, &HA, 1)
pLvl = Place(1, &H3E, 1)
pAsic = Place(1, &H30, 1)
codeRun = pCode * 256

' ---- pass 2: the bytes
Print "Pass 2"
cb = pXc * 256 + nPairs * 4
sb = cb + sb
ob = TB + hs + tlen + nPairs * 4 - cb
Pass2
r = Memory.SelectPage(pT)
' the map's pairs: each way in, and where its code is
j = TB + hs + tlen
For i = 0 To nI - 1
	o = Memory.ReadWord(FB + (FIA - TB) + i * 2)
	If (Memory.ReadByte(FB + o) And 5) = 5 Then
		Doke j, load + o
		Doke j + 2, cb + Memory.ReadWord(FarAT(o))
		j = j + 4
	End If
Next

' ---- the header
For i = 0 To hs - 1
	Poke TB + i, 0
Next
Doke TB, init : Doke TB + 2, play : Doke TB + 4, load : Doke TB + 6, tlen : Doke TB + 8, start
Poke TB + hdrPlaces, pCode : Poke TB + hdrPlaces + 1, pTab : Poke TB + hdrPlaces + 2, pNoise
Poke TB + hdrPlaces + 3, pRing : Poke TB + hdrPlaces + 4, pLvl : Poke TB + hdrPlaces + 5, pAsic
Poke TB + hdrPlaces + 6, pMap : Poke TB + hdrPlaces + 7, pXc : Poke TB + hdrPlaces + 8, nPairs
Poke TB + hdrMask, 255 : Poke TB + hdrSong, 0
' the moves: each time the first whose place covers none of the others' sources (nor the stub, nor the header)
nops = 0
AddMove &H4100, codeRun, codeLen
AddMove asicStage, pAsic * 256, asicLen
AddMove &H6000, &HD000, m65Len
AddMove &H7A00, pTab * 256, tabLen
AddMove tuneFile + hs, load, tlen
AddMove tuneFile + hs + tlen, pXc * 256, xlen
j = 0
For i = 1 To nops
	k = -1
	For o = 0 To nops - 1
		If k < 0 And MK(o) = 0 Then
			If Not Ovl(MDS(o), ML(o), &H4000, &H100) And Not Ovl(MDS(o), ML(o), tuneFile, hs) Then
				k = o
				For a = 0 To nops - 1
					If a <> o And MK(a) = 0 Then
						If Ovl(MDS(o), ML(o), MS(a), ML(a)) Then k = -1
					End If
				Next
			End If
		End If
	Next
	If k < 0 Then Fail "no safe order for the moves"
	MK(k) = 1
	Doke TB + hdrMoves + j * 6, MS(k)
	Doke TB + hdrMoves + j * 6 + 2, MDS(k)
	Doke TB + hdrMoves + j * 6 + 4, ML(k)
	j = j + 1
Next

' ---- TUNE.BIN, then the player
Print "Saving TUNE.BIN"
r = FileSystem.Save("TUNE.BIN", TB, hs + tlen + xlen)
If r < 0 Then Fail "TUNE.BIN was not saved"
' CPCSID.BIN goes over this program (#4000-#9FFF): a few bytes at #0100 load it with the
' firmware and start it
r = Memory.SelectPage(1)
Print "Playing - reset to stop"
Print "(RUN""PLAY plays TUNE.BIN again)"
#asm
	ld hl, sx_go
	ld de, #0100
	ld bc, sx_end - sx_go
	ldir
	ld a, ({mask})
	ld (sx_mask + 1 - sx_go + #0100), a
	ld a, ({song})
	ld (sx_song + 1 - sx_go + #0100), a
	ld a, ({rate})
	ld (sx_rate + 1 - sx_go + #0100), a
	ld sp, #C000
	ei
	jp #0100
sx_go:
	ld b, 10
	ld hl, sx_name - sx_go + #0100
	ld de, #0800			; the firmware's 2K buffer
	call #BC77			; CAS IN OPEN
	jr nc, sx_fail
	ld hl, #4000
	call #BC83			; CAS IN DIRECT
	call #BC7A			; CAS IN CLOSE
sx_mask:
	ld a, 0
	ld (#4003), a
sx_song:
	ld a, 0
	ld (#4004), a
sx_rate:
	ld a, 0
	ld (#4006), a
	jp #4000
sx_fail:
	rst 0
sx_name:
	db "CPCSID.BIN"
sx_end:
	ASSERT sx_go >= #0100 + sx_end - sx_go || sx_end <= #0100, "SIDXLAT's launcher would be copied over itself"
#endasm
