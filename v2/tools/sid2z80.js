// tools/sid2z80.js - a tune's 6502 code translated to Z80, with Simon Owen's 6510 emulation's
// registers and flags (the templates: tools/mkxlat.js -> build/xtempl.json). Like a two pass
// assembler: the code is found from the entry points (init, play, and any more given), each
// instruction emitted from its template, its 6502 address -> Z80 address noted in the map, jumps
// to code not emitted yet fixed up at the end. Operand bytes the tune itself writes to (an
// absolute store into its own code) are read from the 6502 bytes at run time; an opcode it writes
// to is checked before use. Anything not translated (code reached only through computed jumps,
// RTI, decimal mode) runs in the emulation (src/xrt.asm: x_emul).
// (c) 2026 Cyborg Unicorn Pty Ltd
//   var X = require('./sid2z80.js');
//   var r = X.walk(mem, entries)                  - the instructions found
//   var o = X.emit(mem, r, codeBase, rt)          - rt: {x_sidw, x_rts, x_jmpde, x_emul} -> {code, map(lo, pages, words)}
'use strict';
var fs = require('fs'), path = require('path');
var T = JSON.parse(fs.readFileSync(path.join(__dirname, '..', 'build', 'xtempl.json')));

function walk(mem, entries, lo, hi, seenWritten) {
	// lo, hi: the tune's own bytes (code outside them is left to the emulation)
	var ins = {}, work = entries.slice(), ok = function (a) { return a >= lo && a <= hi; };
	while (work.length) {
		var a = work.pop();
		if (!ok(a) || ins[a]) continue;
		var op = mem[a], t = T[op], len = t.len;
		if (!ok(a + len - 1)) continue;
		ins[a] = { op: op, len: len, kind: t.kind };
		var w = mem[a + 1] | mem[a + 2] << 8;
		switch (t.kind) {
			case 'branch': work.push(a + 2, (a + 2 + ((mem[a + 1] ^ 0x80) - 0x80)) & 0xFFFF); break;
			case 'jmp': work.push(w); break;
			case 'jsr': work.push(w, a + 3); break;
			case 'rts': case 'emul': case 'jmpi': break;
			default: work.push(a + len);
		}
	}
	// the bytes the tune writes with absolute stores (STA/STX/STY/INC/DEC/ASL/LSR/ROL/ROR $nnnn), and
	// for indexed stores ($nnnn,X / ,Y) either the bytes seen written (seenWritten, from a run:
	// tools/sidprof.py) or, without that, the whole 256 they can reach
	var written = {};
	if (seenWritten) seenWritten.forEach(function (a) { written[a] = 1; });
	Object.keys(ins).forEach(function (k) {
		var a = +k, I = ins[a], t = T[I.op];
		if (!t.writes) return;
		var m = /_(a|ax|ay)$/.exec(t.h);
		if (!m) return;
		var w = mem[a + 1] | mem[a + 2] << 8, n = m[1] == 'a' ? 1 : seenWritten ? 0 : 256;
		for (var q = 0; q < n; q++) written[(w + q) & 0xFFFF] = 1;
	});
	Object.keys(ins).forEach(function (k) {
		var a = +k, I = ins[a];
		I.live = false; for (var q = 1; q < I.len; q++) if (written[a + q]) I.live = true;
		I.guard = !!written[a];
	});
	return ins;
}

function emit(mem, ins, base, rt) {
	var addrs = Object.keys(ins).map(Number).sort(function (x, y) { return x - y; });
	var code = [], at = {}, fix = [], stubs = {}, st = { ins: addrs.length, live: 0, guard: 0, stubs: 0, bytes: 0 };
	function pc() { return base + code.length; }
	function put(tm, a, I, tgt) {
		var b = tm.b.slice(), w = mem[a + 1] | mem[a + 2] << 8, o = code.length;
		tm.f.forEach(function (f) {
			var k = f[0], v;
			switch (f[1]) {
				case 'OP1': b[k] = mem[a + 1]; break;
				case 'OP2': b[k] = mem[a + 2]; break;
				case 'OPA1': b[k] = (a + 1) & 255; b[k + 1] = (a + 1) >> 8; break;
				case 'OPA2': b[k] = (a + 2) & 255; b[k + 1] = (a + 2) >> 8; break;
				case 'ABS': b[k] = w & 255; b[k + 1] = w >> 8; break;
				case 'CUR6': b[k] = a & 255; b[k + 1] = a >> 8; break;
				case 'RETH': b[k] = (a + 2) >> 8; break;
				case 'RETL': b[k] = (a + 2) & 255; break;
				case 'TGT': fix.push([o + k, tgt]); break;
				case 'REL': v = base + o + (b[k] | b[k + 1] << 8); b[k] = v & 255; b[k + 1] = v >> 8; break;
				case 'x_sidw': case 'x_rts': case 'x_jmpde': case 'x_emul': b[k] = rt[f[1]] & 255; b[k + 1] = rt[f[1]] >> 8; break;
			}
		});
		code.push.apply(code, b);
	}
	function abs(x, v) { code.push(x, v & 255, v >> 8); }
	for (var n = 0; n < addrs.length; n++) {
		var a = addrs[n], I = ins[a], t = T[I.op], w = mem[a + 1] | mem[a + 2] << 8, falls = true;
		at[a] = pc();
		if (I.live) st.live++;
		if (I.guard) {                   // an opcode the tune writes: the emulation if it isn't this one
			st.guard++;
			code.push(0x3A, a & 255, a >> 8, 0xFE, I.op); fix.push([code.length + 1, -1 - a]); code.push(0xC2, 0, 0);    // ld a,(a) / cp op / jp nz,stub
		}
		switch (t.kind) {
			case 'branch': put(t.t.br, a, I, (a + 2 + ((mem[a + 1] ^ 0x80) - 0x80)) & 0xFFFF); break;
			case 'jmp':
				if (I.live) { code.push(0xED, 0x5B, (a + 1) & 255, (a + 1) >> 8); abs(0xC3, rt.x_jmpde); }         // ld de,(a+1) / jp x_jmpde
				else put(t.t.jmp, a, I, w);
				falls = false; break;
			case 'jsr':
				if (I.live) { code.push(0xD9, 0x36, (a + 2) >> 8, 0x2D, 0x36, (a + 2) & 255, 0x2D, 0xD9, 0xED, 0x5B, (a + 1) & 255, (a + 1) >> 8); abs(0xC3, rt.x_jmpde); }
				else put(t.t.jsr, a, I, w);
				falls = false; break;
			case 'rts': abs(0xC3, rt.x_rts); falls = false; break;
			case 'jmpi': put(I.live ? t.t.jmpi_live : t.t.jmpi, a, I); falls = false; break;
			case 'emul': code.push(0x11, a & 255, a >> 8); abs(0xC3, rt.x_emul); falls = false; break;
			case 'nop': break;
			case 'bit':
				var nx = mem[a + I.len] & 0xDF, z = nx == 0xD0;
				put(t.t[(z ? 'bitz' : 'bitn') + (I.live ? '_live' : '')], a, I); break;
			default:
				var v = 'const';
				if (I.live) v = 'live';
				else if (t.writes) {
					var m = /_(a|ax|ay|ix|iy)$/.exec(t.h);
					if (m && m[1] == 'a') v = (w >> 8) == 0xD4 ? 'const' : 'nw';
					else if (m && (m[1] == 'ax' || m[1] == 'ay')) v = ((w >> 8) == 0xD4 || (w >> 8) == 0xD3) ? 'const' : 'nw';
				}
				if (I.live && t.writes) { var m2 = /_(a|ax|ay)$/.exec(t.h); }
				put(t.t[v] || t.t.const, a, I);
		}
		var next = a + I.len;
		if (falls && addrs[n + 1] !== next) { fix.push([code.length + 1, next]); code.push(0xC3, 0, 0); }
	}
	// the stubs: 6502 addresses not translated -> the emulation
	function stub(a6) {
		if (stubs[a6] == null) { stubs[a6] = -1; }
		return a6;
	}
	var stubAt = {};
	fix.forEach(function (f) {
		var tg = f[1], six = tg < 0 ? -1 - tg : tg;
		if (tg >= 0 && at[tg] != null) return;
		if (stubAt[six] == null) { stubAt[six] = pc(); code.push(0x11, six & 255, six >> 8); abs(0xC3, rt.x_emul); st.stubs++; }
	});
	fix.forEach(function (f) {
		var tg = f[1], v = tg >= 0 && at[tg] != null ? at[tg] : stubAt[tg < 0 ? -1 - tg : tg];
		code[f[0]] = v & 255; code[f[0] + 1] = v >> 8;
	});
	// the map: the pages the translated code covers
	var lo = addrs[0] >> 8, hi = addrs[addrs.length - 1] >> 8, pages = hi - lo + 1, map = new Uint8Array(pages * 512);
	addrs.forEach(function (a) { var o = ((a >> 8) - lo) * 512 + (a & 255) * 2; map[o] = at[a] & 255; map[o + 1] = at[a] >> 8; });
	st.bytes = code.length;
	return { code: Uint8Array.from(code), map: map, mapLo: lo, mapPages: pages, at: at, st: st };
}

// the map as src/xrt.asm reads it: 256 slots in 4 pages (keys' low bytes, high bytes, values' low,
// high), slot = high XOR low, then on to the next free one
function hashMap(pairs) {
	var t = new Uint8Array(1024);
	pairs.forEach(function (p) {
		var a = p[0], z = p[1], s = (a & 255) ^ (a >> 8), n = 0;
		while (t[s] | t[256 + s]) { s = (s + 1) & 255; if (++n > 256) throw new Error('map full'); }
		t[s] = a & 255; t[256 + s] = a >> 8; t[512 + s] = z & 255; t[768 + s] = z >> 8;
	});
	return t;
}
// the 6502 addresses the map needs: init, play (given), every JSR's return, every branch's and
// jump's target (the starts of blocks: where computed jumps and RTS tricks almost always go), and
// any others given (where a profile saw RTS, JMP go)
function mapTargets(ins, extra, mem) {
	var t = {};
	extra.forEach(function (a) { t[a] = 1; });
	Object.keys(ins).forEach(function (k) {
		var a = +k, I = ins[a];
		if (I.kind == 'jsr') t[a + 3] = 1;
		if (mem && I.kind == 'branch') t[(a + 2 + ((mem[a + 1] ^ 0x80) - 0x80)) & 0xFFFF] = 1;
		if (mem && (I.kind == 'jmp' || I.kind == 'jsr')) t[mem[a + 1] | mem[a + 2] << 8] = 1;
	});
	return Object.keys(t).map(Number).filter(function (a) { return ins[a]; }).sort(function (a, b) { return a - b; });
}
function loadSid(file) {
	var d = fs.readFileSync(file), off = d.readUInt16BE(6), load = d.readUInt16BE(8), data = d.subarray(off);
	if (load == 0) { load = data[0] | data[1] << 8; data = data.subarray(2); }
	var mem = new Uint8Array(65536); mem.set(data, load);
	return { mem: mem, load: load, end: load + data.length - 1, init: d.readUInt16BE(10), play: d.readUInt16BE(12), songs: d.readUInt16BE(14), start: d.readUInt16BE(16) };
}
module.exports = { walk: walk, emit: emit, loadSid: loadSid, hashMap: hashMap, mapTargets: mapTargets, T: T };
