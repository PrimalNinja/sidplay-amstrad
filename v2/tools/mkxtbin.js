// tools/mkxtbin.js - XTEMPL.BIN, what SIDXLAT on the CPC needs: the player's sizes and where its
// run time is (build/player.json), and the translation templates (build/xtempl.json).
//   +0 "XT", 1, 0   +4 16 words: code_len, asic_len, asic_stage, m6510_len, tables_len,
//   m6510_end, tunefile, hdrsize, hdr_places, hdr_moves, hdr_mask, hdr_song, x_sidw, x_rts,
//   x_jmpde, x_emul (the last four from CODE_RUN)   +36 the places as assembled (9 bytes)
//   +48 256 words: each opcode's entry (its offset in the file); the entries: kind (0 normal,
//   1 branch, 2 jmp, 3 jsr, 4 rts, 5 jmp (ind), 6 the emulation, 7 nothing, 8 bit), length, mode
//   (1 abs, 2 abs,X / abs,Y, 3 (zp,X) / (zp),Y), flags (1: writes memory), how many templates,
//   then their offsets in the file (0: none) - normal: const, live, nw; branch, jmp, jsr: one;
//   jmp (ind): const, live; bit: bitz, bitn, bitz_live, bitn_live
//   then the templates: length, fields, the bytes, then (offset, kind) for each field - kinds
//   1 OP1, 2 OP2, 3 OPA1, 4 OPA2, 5 ABS, 6 TGT, 7 CUR6, 8 RETH, 9 RETL, 10 REL (the template's
//   own jump: add where the template goes), 11 x_sidw, 12 x_rts, 13 x_jmpde, 14 x_emul
// (c) 2026 Cyborg Unicorn Pty Ltd
//   node tools/mkxtbin.js [out]          (default build/XTEMPL.BIN; NEXT=1: the Next's, build/XTEMPLN.BIN)
//   +45 the rings' pages (13 the CPC, 7 the Next)
'use strict';
var fs = require('fs'), path = require('path');
var B = path.join(__dirname, '..', 'build');
var NX = !!process.env.NEXT;
var T = JSON.parse(fs.readFileSync(path.join(B, 'xtempl.json'))), PL = JSON.parse(fs.readFileSync(path.join(B, NX ? 'player_next.json' : 'player.json')));
var KIND = { normal: 0, branch: 1, jmp: 2, jsr: 3, rts: 4, jmpi: 5, emul: 6, nop: 7, bit: 8 };
var VAR = { normal: ['const', 'live', 'nw'], branch: ['br'], jmp: ['jmp'], jsr: ['jsr'], jmpi: ['jmpi', 'jmpi_live'], bit: ['bitz', 'bitn', 'bitz_live', 'bitn_live'] };
var FK = { OP1: 1, OP2: 2, OPA1: 3, OPA2: 4, ABS: 5, TGT: 6, CUR6: 7, RETH: 8, RETL: 9, REL: 10, x_sidw: 11, x_rts: 12, x_jmpde: 13, x_emul: 14 };
var hdr = Buffer.alloc(48), idx = Buffer.alloc(512), ent = [], tpl = [], seen = {};
hdr.write('XT', 0, 'latin1'); hdr[2] = 1;
['code_len', 'asic_len', 'asic_stage', 'm6510_len', 'tables_len', 'm6510_end', 'tunefile', 'hdrsize', 'hdr_places', 'hdr_moves', 'hdr_mask', 'hdr_song', 'x_sidw', 'x_rts', 'x_jmpde', 'x_emul']
	.forEach(function (k, i) { if (PL[k] == null) throw new Error('player.json: no ' + k); hdr.writeUInt16LE(PL[k] & 0xFFFF, 4 + i * 2); });
PL.places.forEach(function (p, i) { hdr[36 + i] = Math.round(p[1] / p[2]); });
hdr[45] = PL.ring_pages || 13;              // (+45: the rings' pages - the CPC's 13, the Next's 7)
function tmpl(t) {
	var b = [t.b.length, t.f.length].concat(t.b);
	t.f.forEach(function (f) { b.push(f[0], FK[f[1]]); });
	var key = b.join(',');
	if (seen[key] == null) { seen[key] = tpl.length; tpl.push.apply(tpl, b); }
	return seen[key];
}
var ents = [];
for (var op = 0; op < 256; op++) {
	var t = T[op], m = /_(a|ax|ay|ix|iy)$/.exec(t.h), vs = (VAR[t.kind] || []).map(function (v) { return t.t[v] ? tmpl(t.t[v]) : -1; });
	ents.push([KIND[t.kind], t.len, t.kind == 'jmpi' ? 1 : !m ? 0 : m[1] == 'a' ? 1 : (m[1] == 'ax' || m[1] == 'ay') ? 2 : 3, t.writes ? 1 : 0, vs]);
}
// the entries (each: kind, length, mode, flags, how many templates, their offsets as words), then the templates
var entBytes = [], entAt = [];
ents.forEach(function (e) { entAt.push(entBytes.length); entBytes.push(e[0], e[1], e[2], e[3], e[4].length); e[4].forEach(function () { entBytes.push(0, 0); }); });
var TBASE = 48 + 512 + entBytes.length;
ents.forEach(function (e, op) {
	var o = entAt[op]; idx.writeUInt16LE(48 + 512 + o, op * 2);
	e[4].forEach(function (v, i) { var a = v < 0 ? 0 : TBASE + v; entBytes[o + 5 + i * 2] = a & 255; entBytes[o + 6 + i * 2] = a >> 8; });
});
var tab = Buffer.concat([idx, Buffer.from(entBytes)]);
var out = Buffer.concat([hdr, tab, Buffer.from(tpl)]), f = process.argv[2] || path.join(B, NX ? 'XTEMPLN.BIN' : 'XTEMPL.BIN');
if (out.length > 0x2400) throw new Error('XTEMPL.BIN is ' + out.length + ' bytes: more than its 9K at &7C00');
fs.writeFileSync(f, out);
console.log('mkxtbin: ' + out.length + ' bytes (' + tpl.length + ' of templates) -> ' + f);
