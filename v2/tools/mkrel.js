// tools/mkrel.js - CPC SID's player made once for every tune: assembled at its own places
// (src/cpcsid.asm's defaults), then once more for each place moved on by one, and the bytes that
// change each time are its references to that place. The stub at &4000 adds each place's move to
// them (from TUNE.BIN's header) before it moves anything. Writes build/reloc.bin (the table, at
// RELOC in CPCSID.BIN), build/CPCSID.BIN, and build/player.json (the places as assembled, the
// sizes and where things are, for tools/mkplayer.js and SIDXLAT on the CPC). Checks itself: three
// other layouts assembled for real must equal the relocated player byte for byte.
// NEXT=1: the ZX Spectrum Next's player (src/cpcsid.asm with NEXT defined): build/reloc_next.bin,
// build/NEXTSID.BIN, build/player_next.json.
// (c) 2026 Cyborg Unicorn Pty Ltd
//   node tools/mkrel.js          NEXT=1 node tools/mkrel.js
'use strict';
var fs = require('fs'), cp = require('child_process'), path = require('path');
var ROOT = path.join(__dirname, '..'), B = path.join(ROOT, 'build');
var SJ = process.env.SJASMPLUS || '/home/claude/tools/sjasmplus/sjasmplus';
var NX = !!process.env.NEXT, NAME = NX ? 'NEXTSID' : 'CPCSID', RELF = NX ? 'reloc_next' : 'reloc', DEF = NX ? ' -DNEXT' : '';
// the places, in the header's order: name, as assembled, its unit (256 for an address: the header
// has its high byte)
var P = [['CODE_RUN', 0x4100, 256], ['TAB_PG', 0x7A, 1], ['NOISEPAGE', 0xA0, 1], ['RING_PG', 0xE0, 1], ['LVLNOW', 0x3E, 1],
	['ASICCODE', 0x3000, 256], ['XMAP_H', 0x0A, 1], ['XCODE', 0x1000, 256], ['NPAIRS', 1, 1]];
function asm(vals) {
	fs.writeFileSync(path.join(B, 'layout.inc'), '; tools/mkrel.js\n            define  LAYOUT\n' + P.map(function (p, i) {
		return p[0] + ' '.repeat(12 - p[0].length) + 'equ     #' + vals[i].toString(16);
	}).join('\n') + '\n');
	cp.execSync(SJ + ' --nologo --msg=err' + DEF + ' --outprefix=build/ --sym=build/' + NAME + '.sym src/cpcsid.asm', { cwd: ROOT, stdio: 'inherit' });
	var sym = {};
	fs.readFileSync(path.join(B, NAME + '.sym'), 'latin1').split('\n').forEach(function (l) { var m = /^(\w+): EQU 0x([0-9A-F]+)/.exec(l); if (m) sym[m[1]] = parseInt(m[2], 16); });
	return { bin: fs.readFileSync(path.join(B, NAME + '.BIN')), sym: sym };
}
if (!fs.existsSync(path.join(B, RELF + '.bin'))) fs.writeFileSync(path.join(B, RELF + '.bin'), Buffer.from([0xFF]));
var base = P.map(function (p) { return p[1]; });
var A = asm(base), RELOC = A.sym.RELOC - 0x4000, RELEND = 0x2000;          // (the table's own bytes: RELOC-&5FFF)
var groups = {};
P.forEach(function (p, i) {
	var v = base.slice(); v[i] += p[2];
	var Bv = asm(v);
	for (var k = 0; k < A.bin.length; k++) {
		if (k >= RELOC && k < RELEND) continue;
		if (A.bin[k] == Bv.bin[k]) continue;
		var d = (Bv.bin[k] - A.bin[k]) & 255, key = i + ',' + d;
		(groups[key] = groups[key] || []).push(k);
	}
});
var tab = [];
Object.keys(groups).sort().forEach(function (key) {
	var g = groups[key], ik = key.split(',').map(Number);
	tab.push(ik[0], ik[1], g.length & 255, g.length >> 8);
	g.forEach(function (o) { tab.push(o & 255, o >> 8); });
});
tab.push(0xFF);
if (tab.length > RELEND - RELOC) throw new Error('the relocation table is ' + tab.length + ' bytes: more than its ' + (RELEND - RELOC));
fs.writeFileSync(path.join(B, RELF + '.bin'), Buffer.from(tab));
fs.writeFileSync(path.join(B, RELF + '.json'), JSON.stringify(Object.keys(groups).sort().map(function (key) { var ik = key.split(',').map(Number); return [ik[0], ik[1], groups[key]]; })));
// the player as it goes on the disc, and the check
A = asm(base);
var player = fs.readFileSync(path.join(B, NAME + '.BIN')), psym = A.sym;
function relocate(img, vals) {
	var o = Buffer.from(img);
	Object.keys(groups).forEach(function (key) {
		var ik = key.split(',').map(Number), p = P[ik[0]], delta = Math.round((vals[ik[0]] - p[1]) / p[2]), add = (delta * ik[1]) & 255;
		groups[key].forEach(function (off) { o[off] = (o[off] + add) & 255; });
	});
	return o;
}
[[0xA800, 0x7A, 0xB8, 0xA0, 0x3F, 0xA000, 0x10, 0x1F00, 30], [0x2000, 0x60, 0x88, 0x10, 0x05, 0x3100, 0xF0, 0xC800, 200], [0x4100, 0x7A, 0xA0, 0x0F, 0x3E, 0x3000, 0x0A, 0x1000, 27]].forEach(function (vals) {
	var R = relocate(player, vals), Q = asm(vals).bin, bad = 0;
	for (var k = 0; k < R.length; k++) if (R[k] != Q[k]) bad++;
	if (bad) throw new Error('relocated player differs from the one assembled for ' + vals.map(function (x) { return x.toString(16); }).join(' ') + ': ' + bad + ' bytes');
});
asm(base);                                                                   // (build/CPCSID.BIN, .sym as assembled)
fs.writeFileSync(path.join(B, 'layout.inc'), '; (the default layout)\n');
var off = function (n) { return psym[n] - base[0]; };
fs.writeFileSync(path.join(B, NX ? 'player_next.json' : 'player.json'), JSON.stringify({
	machine: NX ? 'next' : 'cpc', ring_pages: NX ? 7 : 13, hdr_rate: psym.HDR_RATE,
	places: P.map(function (p) { return [p[0], p[1], p[2]]; }),
	code_len: psym.code_len, asic_len: psym.asic_len, asic_stage: psym.asic_stage, m6510_len: psym.m6510_len, tables_len: psym.tables_len,
	m6510_end: psym.m6510_end, tunefile: psym.TUNEFILE, hdrsize: psym.HDRSIZE, hdr_places: psym.HDR_PLACES, hdr_moves: psym.HDR_MOVES, hdr_mask: psym.HDR_MASK, hdr_song: psym.HDR_SONG,
	x_sidw: off('x_sidw'), x_rts: off('x_rts'), x_jmpde: off('x_jmpde'), x_emul: off('x_emul')
}, null, 1));
var n = 0; Object.keys(groups).forEach(function (k) { n += groups[k].length; });
console.log('mkrel: ' + NAME + ': ' + n + ' references to ' + P.length + ' places in ' + Object.keys(groups).length + ' groups, a ' + tab.length + ' byte table; relocated = assembled for 3 other layouts');
