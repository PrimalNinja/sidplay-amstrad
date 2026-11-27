// tools/xtport.js - SIDXLAT's steps, in plain JS the way the NTC BASIC does them (src/sidxlat.bas):
// the .SID file and XTEMPL.BIN as bytes, byte arrays for the walk, two passes for the code (sizes,
// then the bytes), the layout, the moves, the header. Its TUNE.BIN must equal tools/sidxlat_ref.js's
// byte for byte; then the BASIC is checked against this, step by step.
// (c) 2026 Cyborg Unicorn Pty Ltd
//   node tools/xtport.js tune.sid build/XTEMPL.BIN out.bin mask song
'use strict';
var fs = require('fs');
var F = fs.readFileSync(process.argv[2]), XT = fs.readFileSync(process.argv[3]);
var mask = +process.argv[5], song = +process.argv[6];
function xb(o) { return XT[o]; }
function xw(o) { return XT[o] | XT[o + 1] << 8; }
function fb(o) { return F[o]; }
function fw(o) { return F[o] << 8 | F[o + 1]; }                   // (the .SID header is big-endian)

// ---- the .SID file ----
var doff = fw(6), load = fw(8), init = fw(10), play = fw(12), songs = fw(14), start = fw(16);
if (load == 0) { load = fb(doff) | fb(doff + 1) << 8; doff += 2; }
if (init == 0) init = load;
var tlen = F.length - doff, tend = load + tlen - 1;
function mem(a) { a &= 0xFFFF; return a >= load && a <= tend ? F[doff + a - load] : 0; }     // the tune's bytes (0 elsewhere)

// ---- the player (XTEMPL.BIN's header) ----
var codeLen = xw(4), asicLen = xw(6), asicStage = xw(8), m65Len = xw(10), tabLen = xw(12), m65End = xw(14), tuneFile = xw(16), hdrSize = xw(18),
	hdrPlaces = xw(20), hdrMoves = xw(22), hdrMask = xw(24), hdrSong = xw(26), oSidw = xw(28), oRts = xw(30), oJmpde = xw(32), oEmul = xw(34);
function ent(op) { return xw(48 + op * 2); }
function kind(op) { return xb(ent(op)); }
function ilen(op) { return xb(ent(op) + 1); }
function imode(op) { return xb(ent(op) + 2); }
function iwrites(op) { return xb(ent(op) + 3); }
function tvar(op, i) { var e = ent(op); return i < xb(e + 4) ? xw(e + 5 + i * 2) : 0; }

// ---- the walk: flags for each byte of the tune (1 an instruction starts here, 2 written by an
// absolute store, 4 a map target) ----
var FL = new Uint8Array(tlen), stack = [];
function push(a) { if (a >= load && a <= tend && !(FL[a - load] & 1)) stack.push(a); }
push(init); push(play);
while (stack.length) {
	var a = stack.pop();
	if (FL[a - load] & 1) continue;
	var op = mem(a), k = kind(op), n = ilen(op);
	if (a + n - 1 > tend) continue;
	FL[a - load] |= 1;
	var w = mem(a + 1) | mem(a + 2) << 8;
	if (k == 1) { push(a + 2); push((a + 2 + ((mem(a + 1) ^ 0x80) - 0x80)) & 0xFFFF); }
	else if (k == 2) push(w);
	else if (k == 3) { push(w); push(a + 3); }
	else if (k == 4 || k == 5 || k == 6) { }
	else push(a + n);
}
// the stores into the tune's own bytes; the map's targets
for (var a = load; a <= tend; a++) {
	if (!(FL[a - load] & 1)) continue;
	var op = mem(a), w = mem(a + 1) | mem(a + 2) << 8, k = kind(op);
	if (iwrites(op) && (imode(op) == 1 || imode(op) == 2)) {
		var cnt = imode(op) == 1 ? 1 : 256;
		for (var q = 0; q < cnt; q++) { var t = (w + q) & 0xFFFF; if (t >= load && t <= tend) FL[t - load] |= 2; }
	}
	var tg = -1;
	if (k == 1) tg = (a + 2 + ((mem(a + 1) ^ 0x80) - 0x80)) & 0xFFFF;
	if (k == 2 || k == 3) tg = w;
	if (tg >= load && tg <= tend) FL[tg - load] |= 4;
	if (k == 3 && a + 3 <= tend) FL[a + 3 - load] |= 4;
}
FL[init - load] |= 4; FL[play - load] |= 4;
function isIns(a) { return a >= load && a <= tend && (FL[a - load] & 1); }
function live(a, n) { for (var q = 1; q < n; q++) if (a + q <= tend && (FL[a + q - load] & 2)) return true; return false; }
var nIns = 0, nPairs = 0;
for (var a = load; a <= tend; a++) { if (isIns(a)) { nIns++; if (FL[a - load] & 4) nPairs++; } }
// the pages the code reaches
var used = new Uint8Array(256);
for (var p = load >> 8; p <= tend >> 8; p++) used[p] = 1;
for (var a = load; a <= tend; a++) {
	if (!isIns(a)) continue;
	var op = mem(a), md = imode(op), k = kind(op), w = mem(a + 1) | mem(a + 2) << 8;
	if (k == 2 || k == 3 || md == 0 || md == 3) continue;
	var p1 = w >> 8, p2 = md == 2 ? ((w + 255) >> 8) & 255 : k == 5 ? ((w + 1) >> 8) & 255 : p1;
	if (p1 >= 2 && !(p1 >= 0xD0 && p1 < 0xE0)) used[p1] = 1;
	if (p2 >= 2 && !(p2 >= 0xD0 && p2 < 0xE0)) used[p2] = 1;
}

// ---- the code: pass 1 its size and where each instruction goes, pass 2 its bytes ----
var AT = new Uint16Array(tlen), stubs = [], stubAt = {}, out = null, pc = 0, base = 0;
function rt(o) { return CODE_RUN + o; }
var CODE_RUN = 0x4100;
function emitTmpl(t, a, tgt) {
	var n = xb(t), nf = xb(t + 1), o = pc;
	if (out) for (var q = 0; q < n; q++) out[pc - base + q] = xb(t + 2 + q);
	for (var f = 0; f < nf; f++) {
		var fo = xb(t + 2 + n + f * 2), fk = xb(t + 3 + n + f * 2), v = -1, one = false;
		switch (fk) {
			case 1: v = mem(a + 1); one = true; break;
			case 2: v = mem(a + 2); one = true; break;
			case 3: v = a + 1; break;
			case 4: v = a + 2; break;
			case 5: v = mem(a + 1) | mem(a + 2) << 8; break;
			case 6: v = target(tgt); break;
			case 7: v = a; break;
			case 8: v = (a + 2) >> 8 & 255; one = true; break;
			case 9: v = (a + 2) & 255; one = true; break;
			case 10: v = o + (xb(t + 2 + fo) | xb(t + 3 + fo) << 8); break;
			case 11: v = rt(oSidw); break; case 12: v = rt(oRts); break; case 13: v = rt(oJmpde); break; case 14: v = rt(oEmul); break;
		}
		if (out) { out[o - base + fo] = v & 255; if (!one) out[o - base + fo + 1] = v >> 8 & 255; }
	}
	pc += n;
}
function target(a6) {
	// a translated instruction, else a stub that hands it to the emulation
	if (isIns(a6)) return out ? AT[a6 - load] : 0;
	return stub(a6);
}
function stub(a6) { if (stubAt[a6] == null) { stubAt[a6] = stubs.length; stubs.push(a6); } return out ? stubBase + stubAt[a6] * 6 : 0; }
function bytes(arr) { if (out) for (var q = 0; q < arr.length; q++) out[pc - base + q] = arr[q] & 255; pc += arr.length; }
var stubBase = 0;
function pass(b, o) {
	base = b; pc = b; out = o;
	for (var a = load; a <= tend; a++) {
		if (!isIns(a)) continue;
		var op = mem(a), k = kind(op), n = ilen(op), w = mem(a + 1) | mem(a + 2) << 8, lv = live(a, n), falls = true;
		if (!out) AT[a - load] = pc;
		if (FL[a - load] & 2) { var s = stub(a); bytes([0x3A, a, a >> 8, 0xFE, op, 0xC2, s, s >> 8]); }
		if (k == 1) emitTmpl(tvar(op, 0), a, (a + 2 + ((mem(a + 1) ^ 0x80) - 0x80)) & 0xFFFF);
		else if (k == 2) { if (lv) { var j = rt(oJmpde); bytes([0xED, 0x5B, a + 1, (a + 1) >> 8, 0xC3, j, j >> 8]); } else emitTmpl(tvar(op, 0), a, w); falls = false; }
		else if (k == 3) { if (lv) { var j = rt(oJmpde); bytes([0xD9, 0x36, (a + 2) >> 8, 0x2D, 0x36, a + 2, 0x2D, 0xD9, 0xED, 0x5B, a + 1, (a + 1) >> 8, 0xC3, j, j >> 8]); } else emitTmpl(tvar(op, 0), a, w); falls = false; }
		else if (k == 4) { var j = rt(oRts); bytes([0xC3, j, j >> 8]); falls = false; }
		else if (k == 5) { emitTmpl(tvar(op, lv ? 1 : 0), a, 0); falls = false; }
		else if (k == 6) { var j = rt(oEmul); bytes([0x11, a, a >> 8, 0xC3, j, j >> 8]); falls = false; }
		else if (k == 7) { }
		else if (k == 8) { var z = (mem(a + n) & 0xDF) == 0xD0; emitTmpl(tvar(op, (z ? 0 : 1) + (lv ? 2 : 0)), a, 0); }
		else {
			var v = 0;
			if (lv) v = 1;
			else if (iwrites(op)) {
				var md = imode(op);
				if (md == 1) v = (w >> 8) == 0xD4 ? 0 : 2;
				else if (md == 2) v = ((w >> 8) == 0xD4 || (w >> 8) == 0xD3) ? 0 : 2;
			}
			var t = tvar(op, v);
			if (t == 0) t = tvar(op, 0);
			emitTmpl(t, a, 0);
		}
		var nx = a + n;
		if (falls) {
			var nextIns = a + 1; while (nextIns <= tend && !isIns(nextIns)) nextIns++;
			if (nextIns != nx) { var tt = target(nx); bytes([0xC3, tt, tt >> 8]); }
		}
	}
	if (!out) stubBase = pc;
	for (var q = 0; q < stubs.length; q++) { var j = rt(oEmul); bytes([0x11, stubs[q], stubs[q] >> 8, 0xC3, j, j >> 8]); }
}
pass(0, null);
var codeLenX = pc, xlen = nPairs * 4 + codeLenX;

// ---- the layout (the pages taken, then the parts: big first) ----
used[0] = used[1] = used[0x0E] = used[0x40] = 1;
for (var p = 0xD0; p < ((m65End + 255) >> 8); p++) used[p] = 1;
function free(p0, n) { if (p0 + n > 256) return false; for (var p = p0; p < p0 + n; p++) if (used[p]) return false; return true; }
function place(n, def, align) {
	var p = def;
	if (!free(p, n)) {
		p = -1;
		for (var ps = 0; ps < 2 && p < 0; ps++)
			for (var q = 2; q + n <= 256; q++) if (q % align == 0 && free(q, n) && (ps || q + n <= 0x02 || q >= 0xA0)) { p = q; break; }
	}
	if (p < 0) throw new Error('no room (' + n + ' pages)');
	for (var k = p; k < p + n; k++) used[k] = 1;
	return p;
}
var TAB = place(tabLen >> 8, 0x7A, 1), RING = place(13, 0xE0, 1), NOISE = place(8, 0xA0, 8), CODEP = place((codeLen + 255) >> 8, 0x41, 1),
	XCODEP = place((xlen + 255) >> 8, 0x10, 1), XMAP = place(4, 0x0A, 1), LVL = place(1, 0x3E, 1), ASICP = place(1, 0x30, 1);
CODE_RUN = CODEP * 256;

// ---- TUNE.BIN: the header, the tune, the pairs, the code ----
var TB = Buffer.alloc(hdrSize + tlen + xlen), xstart = hdrSize + tlen;
F.copy(TB, hdrSize, doff, doff + tlen);
var pi = 0;
for (var a = load; a <= tend; a++) if (isIns(a) && (FL[a - load] & 4)) pi++;
pass(XCODEP * 256 + nPairs * 4, null);                                             // (where each goes, now with its real base)
var code = Buffer.alloc(codeLenX);
pass(XCODEP * 256 + nPairs * 4, code);
code.copy(TB, xstart + nPairs * 4);
pi = 0;
for (var a = load; a <= tend; a++) if (isIns(a) && (FL[a - load] & 4)) { var z = AT[a - load]; TB.writeUInt16LE(a, xstart + pi * 4); TB.writeUInt16LE(z, xstart + pi * 4 + 2); pi++; }
TB.writeUInt16LE(init, 0); TB.writeUInt16LE(play, 2); TB.writeUInt16LE(load, 4); TB.writeUInt16LE(tlen, 6); TB.writeUInt16LE(start, 8);
[CODEP, TAB, NOISE, RING, LVL, ASICP, XMAP, XCODEP, nPairs].forEach(function (v, i) { TB[hdrPlaces + i] = v; });
TB[hdrMask] = mask; TB[hdrSong] = song;
// the moves: each time the first whose place covers none of the others' sources
var TF = tuneFile + hdrSize, ops = [[0x4100, CODE_RUN, codeLen], [asicStage, ASICP * 256, asicLen], [0x6000, 0xD000, m65Len], [0x7A00, TAB * 256, tabLen], [TF, load, tlen], [TF + tlen, XCODEP * 256, xlen]];
ops = ops.filter(function (o) { return o[0] != o[1]; });
function ov(a0, n, b0, m) { return a0 < b0 + m && b0 < a0 + n; }
var nm = 0;
while (ops.length) {
	var kk = -1;
	for (var i = 0; i < ops.length && kk < 0; i++) {
		var o = ops[i], good = !ov(o[1], o[2], 0x4000, 0x100) && !ov(o[1], o[2], tuneFile, hdrSize);
		for (var j = 0; j < ops.length && good; j++) if (j != i && ov(o[1], o[2], ops[j][0], ops[j][2])) good = false;
		if (good) kk = i;
	}
	if (kk < 0) throw new Error('no safe order for the moves');
	var q = hdrMoves + nm * 6; TB.writeUInt16LE(ops[kk][0], q); TB.writeUInt16LE(ops[kk][1], q + 2); TB.writeUInt16LE(ops[kk][2], q + 4);
	nm++; ops.splice(kk, 1);
}
fs.writeFileSync(process.argv[4], TB);
console.log('xtport: ' + nIns + ' instructions, ' + codeLenX + ' bytes of Z80, ' + nPairs + ' pairs, ' + stubs.length + ' stubs, TUNE.BIN ' + TB.length + ' bytes');
