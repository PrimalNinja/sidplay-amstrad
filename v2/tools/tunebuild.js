// tools/tunebuild.js - TUNE.BIN for a tune: its 6502 code translated to Z80 (tools/sid2z80.js),
// where the player's parts run chosen round the memory the tune uses, the moves put in an order
// where nothing is moved over what is still to move, the header. The same steps as SIDXLAT on the
// CPC (src/sidxlat.bas) when static (no profile): the code found from init and play only, the
// tune's memory from its own pages and the pages its absolute operands reach, every indexed store
// taken to reach 256 bytes - so tools/sidxlat_ref.js can check SIDXLAT's TUNE.BIN byte for byte.
// (c) 2026 Cyborg Unicorn Pty Ltd
//   var TB = require('./tunebuild.js'); var r = TB.build(sidFile, { profile: 'build/tunes/name', pages: [..], mask: 7, song: 1 })
'use strict';
var fs = require('fs'), path = require('path');
var X = require('./sid2z80.js');
var PLS = {};
function player(m) {
	// the player's sizes and where its run time is (tools/mkrel.js): the CPC's, or the Next's
	m = m || 'cpc';
	return PLS[m] || (PLS[m] = JSON.parse(fs.readFileSync(path.join(__dirname, '..', 'build', m == 'next' ? 'player_next.json' : 'player.json'))));
}

function hex(n, w) { return n.toString(16).toUpperCase().padStart(w || 4, '0'); }
function readSid(file) {
	var d = fs.readFileSync(file), off = d.readUInt16BE(6), data = d.subarray(off), load = d.readUInt16BE(8);
	if (load == 0) { load = data[0] | data[1] << 8; data = data.subarray(2); }
	function str(o) { return d.toString('latin1', o, o + 32).replace(/\0.*$/, ''); }
	return { data: data, load: load, end: load + data.length - 1, init: d.readUInt16BE(10) || load, play: d.readUInt16BE(12), songs: d.readUInt16BE(14), start: d.readUInt16BE(16), name: str(0x16), author: str(0x36) };
}
// the pages a tune's code reaches: its own, and those of its absolute operands (indexed: the 256
// bytes from the operand), not the zero page and stack, not the I/O (&D000-&DFFF)
function staticPages(mem, ins, load, end) {
	var used = {};
	for (var p = load >> 8; p <= end >> 8; p++) used[p] = 1;
	Object.keys(ins).map(Number).sort(function (a, b) { return a - b; }).forEach(function (a) {
		var t = X.T[ins[a].op], m = /_(a|ax|ay|i)$/.exec(t.h), w = mem[a + 1] | mem[a + 2] << 8;
		if (!m || t.kind == 'jmp' || t.kind == 'jsr' || (m[1] == 'i' && t.kind != 'jmpi')) return;
		var ps = [w >> 8];
		if (m[1] == 'ax' || m[1] == 'ay') ps.push(((w + 255) >> 8) & 255);
		if (t.kind == 'jmpi') ps.push(((w + 1) >> 8) & 255);
		ps.forEach(function (p) { if (p >= 2 && !(p >= 0xD0 && p < 0xE0)) used[p] = 1; });
	});
	return Object.keys(used).map(Number).sort(function (a, b) { return a - b; });
}

function build(sidf, opts) {
	opts = opts || {};
	var PL = player(opts.machine);
	var S = readSid(sidf), mem = new Uint8Array(65536);
	mem.set(S.data, S.load);
	function prof(f) { f = opts.profile ? opts.profile + f : null; return f && fs.existsSync(f) ? JSON.parse(fs.readFileSync(f)) : null; }
	var ins = X.walk(mem, [S.init, S.play].concat(prof('_prof.json') || []), S.load, S.end, prof('_prof_wr.json'));
	var xaddr = Object.keys(ins).map(Number).sort(function (a, b) { return a - b; });
	var pairs = X.mapTargets(ins, [S.init, S.play].concat(prof('_prof_dyn.json') || []), mem);
	if (pairs.length > 200) throw new Error('more than 200 map pairs (' + pairs.length + ')');
	var xcodeLen = X.emit(mem, ins, 0, { x_sidw: 0, x_rts: 0, x_jmpde: 0, x_emul: 0 }).code.length, xlen = pairs.length * 4 + xcodeLen;
	var tunePages = opts.pages || staticPages(mem, ins, S.load, S.end);

	// the pages taken, then where things run: the big ones first, the small ones into what is left
	var used = new Array(256).fill(null);
	function take(p0, n, what) { for (var p = p0; p < p0 + n; p++) { if (used[p]) throw new Error('page &' + hex(p, 2) + ': ' + what + ' and ' + used[p]); used[p] = what; } }
	take(0x00, 2, 'the 6502 zero page and stack'); take(0x0E, 1, 'the Z80 stack'); take(0x40, 1, 'the stub');
	take(0xD0, (PL.m6510_end - 0xD000 + 255) >> 8, 'the 6510 emulation');
	tunePages.forEach(function (p) { if (p >= 0xD0 && p < 0xE0) return; if (used[p]) throw new Error('the tune uses page &' + hex(p, 2) + ': ' + used[p]); used[p] = 'the tune'; });
	function free(p0, n) { if (p0 + n > 256) return false; for (var p = p0; p < p0 + n; p++) if (used[p]) return false; return true; }
	function place(what, n, def, align) {
		// where it was assembled for if free; else first outside the files as loaded (&0200-&9FFF), then anywhere
		var p = def;
		if (!free(p, n)) {
			p = -1;
			for (var pass = 0; pass < 2 && p < 0; pass++)
				for (var q = 2; q + n <= 256; q++) if (q % align == 0 && free(q, n) && (pass || q + n <= 0x02 || q >= 0xA0)) { p = q; break; }
		}
		if (p < 0) throw new Error('no room for ' + what + ' (' + n + ' pages)');
		take(p, n, what);
		return p;
	}
	var V = {};
	V.TAB_PG = place('the tables', PL.tables_len >> 8, 0x7A, 1);
	V.RING_PG = place('the rings', PL.ring_pages || 13, 0xE0, 1);    // (the CPC: from &xxFE of its page to +12's vectors; the Next: 7)
	V.NOISEPAGE = place('the noise table', 8, 0xA0, 8);
	V.CODE_RUN = place('the code', (PL.code_len + 255) >> 8, 0x41, 1) * 256;
	V.XCODE = place('the translated tune', (xlen + 255) >> 8, 0x10, 1) * 256;
	V.XMAP_H = place('the map', 4, 0x0A, 1);
	V.LVLNOW = place('the level page', 1, 0x3E, 1);
	V.ASICCODE = place('the ASIC code', 1, 0x30, 1) * 256;
	V.NPAIRS = pairs.length;
	var vals = PL.places.map(function (p) { return V[p[0]]; });

	// the translation for those places: the map's pairs, then the code
	var rt = { x_sidw: V.CODE_RUN + PL.x_sidw, x_rts: V.CODE_RUN + PL.x_rts, x_jmpde: V.CODE_RUN + PL.x_jmpde, x_emul: V.CODE_RUN + PL.x_emul };
	var xo = X.emit(mem, ins, V.XCODE + pairs.length * 4, rt);
	if (xo.code.length != xcodeLen) throw new Error('the translation changed size');
	var xb = Buffer.alloc(xlen);
	pairs.forEach(function (a, i) { xb.writeUInt16LE(a, i * 4); xb.writeUInt16LE(xo.at[a], i * 4 + 2); });
	Buffer.from(xo.code).copy(xb, pairs.length * 4);

	// the moves [source as loaded, where it runs, length]: each time the first one whose place
	// covers none of the others' sources (nor the stub, nor the header)
	var TF = PL.tunefile + PL.hdrsize, tlen = S.data.length;
	if (TF + tlen + xlen > 0x4000) throw new Error('the tune and its translation are too long to load at &' + hex(TF) + ' (' + (tlen + xlen) + ' bytes)');
	var ops = [[0x4100, V.CODE_RUN, PL.code_len], [PL.asic_stage, V.ASICCODE, PL.asic_len], [0x6000, 0xD000, PL.m6510_len],
		[0x7A00, V.TAB_PG * 256, PL.tables_len], [TF, S.load, tlen], [TF + tlen, V.XCODE, xlen]].filter(function (o) { return o[0] != o[1]; });
	function overlap(a0, n, b0, m) { return a0 < b0 + m && b0 < a0 + n; }
	var order = [];
	while (ops.length) {
		var k = -1;
		for (var i = 0; i < ops.length && k < 0; i++) {
			var o = ops[i], okk = !overlap(o[1], o[2], 0x4000, 0x100) && !overlap(o[1], o[2], PL.tunefile, PL.hdrsize);
			for (var j = 0; j < ops.length && okk; j++) if (j != i && overlap(o[1], o[2], ops[j][0], ops[j][2])) okk = false;
			if (okk) k = i;
		}
		if (k < 0) throw new Error('no safe order for the moves');
		order.push(ops[k]); ops.splice(k, 1);
	}

	// the header
	var h = Buffer.alloc(PL.hdrsize);
	h.writeUInt16LE(S.init, 0); h.writeUInt16LE(S.play, 2); h.writeUInt16LE(S.load, 4); h.writeUInt16LE(tlen, 6); h.writeUInt16LE(S.start, 8);
	PL.places.forEach(function (p, i) { h[PL.hdr_places + i] = Math.round(vals[i] / p[2]) & 255; });
	h[PL.hdr_mask] = opts.mask == null ? 0xFF : opts.mask; h[PL.hdr_song] = opts.song || 0;
	order.forEach(function (o, i) { var q = PL.hdr_moves + i * 6; h.writeUInt16LE(o[0], q); h.writeUInt16LE(o[1], q + 2); h.writeUInt16LE(o[2], q + 4); });
	return { tune: Buffer.concat([h, S.data, xb]), sid: S, V: V, vals: vals, order: order, ins: ins, xaddr: xaddr, pairs: pairs, xcodeLen: xcodeLen, PL: PL, tunePages: tunePages };
}
module.exports = { build: build, readSid: readSid, staticPages: staticPages, hex: hex, player: player };
