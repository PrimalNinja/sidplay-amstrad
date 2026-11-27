// tools/mkxlat.js - the 6502 -> Z80 translation templates, made from Simon Owen's 6510 emulation
// (src/m6510.asm): each opcode's handler with its operand fetches turned into constants (or into
// reads of the 6502's own bytes, for operands the tune patches), its jp (ix) into falling on to
// the next instruction, its stores' jp write_loop into a $D4xx check only where one is needed.
// So the translated code keeps his register use and his flag handling exactly (B = A, C = N/Z,
// AF' carry, IYH X, IYL Y, HL' the 6502 stack, D' P, E' V) and can drop into his emulation at
// any 6502 address. Each template is assembled twice with different placeholder values; the bytes
// that differ are its fields.
// (c) 2026 Cyborg Unicorn Pty Ltd
//   node tools/mkxlat.js            -> build/xtempl.json (and build/XTEMPL.BIN for the CPC)
'use strict';
var fs = require('fs'), cp = require('child_process'), path = require('path');
var ROOT = path.join(__dirname, '..'), B = path.join(ROOT, 'build');
var SJ = process.env.SJASMPLUS || '/home/claude/tools/sjasmplus/sjasmplus';
var src = fs.readFileSync(path.join(ROOT, 'src/m6510.asm'), 'latin1').split('\n');

// ---- Simon's source, as labels and instructions ----
var lines = [], at = {};
src.forEach(function (raw) {
	var l = raw.replace(/;.*$/, '').replace(/\s+$/, '');
	if (!l.trim()) return;
	var m = /^([A-Za-z_][\w]*):?\s*(.*)$/.exec(l), label = null, ins = l.trim();
	if (m && !/^\s/.test(l)) { label = m[1]; ins = m[2].trim(); }
	if (label) { if (/^equ\b/i.test(ins)) { lines.push({ label: label, equ: ins.replace(/^equ\s+/i, '') }); at[label] = lines.length - 1; return; } at[label] = lines.length; if (ins) lines.push({ label: label, ins: ins }); else lines.push({ label: label, ins: null }); }
	else lines.push({ label: null, ins: ins });
});
// the decode table: opcode -> handler
var dt = [], i0 = at['decode_table'];
for (var i = i0; i < lines.length && dt.length < 256; i++) {
	var s = (lines[i].ins || '');
	var m = /^defw\s+(.*)$/i.exec(s);
	if (m) m[1].split(',').forEach(function (x) { dt.push(x.trim()); });
}
if (dt.length != 256) throw new Error('decode table: ' + dt.length);
function alias(h) { var k = at[h]; if (k != null && lines[k].equ) return alias(lines[k].equ.trim()); return h; }

// ---- a handler's code: from its label, falling into what follows, with the blocks it jumps to ----
var TERM = /^(jp\s+\(ix\)|jp\s+write_loop|jp\s+read_write_loop|jp\s+(i_\w+)|jr\s+(i_\w+)|ret)$/i;
function region(label) {
	var out = [], k = at[label];
	if (k == null) throw new Error('no label ' + label);
	for (; k < lines.length; k++) {
		var L = lines[k];
		if (L.equ) continue;
		if (L.label && out.length && /^i_/.test(L.label) && !continues(out)) break;
		out.push(L);
		var s = (L.ins || '').toLowerCase().replace(/\s+/g, ' ');
		var j = /^jp (i_\w+)$/.exec(s);
		if (j && j[1] != 'i_branch' && j[1] != 'i_branch_ex') { out.pop(); out = out.concat(region(j[1])); return out; }
		if (/^jp \(ix\)$/.test(s) && !inner(k + 1)) return out;
		if (/^jp (write_loop|read_write_loop)$/.test(s) && !inner(k + 1)) return out;
	}
	return out;
}
// the internal blocks a handler jumps to but doesn't contain (SBC's jp pe,adcsbc_v), appended
function withBlocks(out) {
	for (var pass = 0; pass < 4; pass++) {
		var have = {}; out.forEach(function (L) { if (L.label) have[L.label] = 1; });
		var need = [];
		out.forEach(function (L) { var m = /^(?:jp|jr)\s+(?:(?:n?z|n?c|p|m|pe|po),\s*)?(\w+)$/i.exec((L.ins || '').trim()); if (m && at[m[1]] != null && !/^i_|main_loop|write_loop|read_write_loop/.test(m[1]) && !have[m[1]] && need.indexOf(m[1]) < 0) need.push(m[1]); });
		if (!need.length) break;
		need.forEach(function (l) { out = out.concat(blockOf(l)); });
	}
	return out;
}
function continues(out) { var s = (out[out.length - 1].ins || '').toLowerCase(); return !/^(jp|jr|ret)\b/.test(s) || /^(jp|jr)\s+(n?z|n?c|p|m|pe|po),/.test(s) || /^ret\s+\w/.test(s); }
// an internal label (not a handler) right after: part of this handler (adcsbc_v, bit_setz ...)
function inner(k) { while (k < lines.length && !lines[k].label) k++; return k < lines.length && lines[k].label && !/^i_/.test(lines[k].label) && !/^gap/.test(lines[k].label) && lines[k].label != 'reorder_256'; }
function blockOf(label) { var out = [], k = at[label]; for (; k < lines.length; k++) { var L = lines[k]; if (L.equ) continue; if (L.label && out.length) break; out.push(L); if (TERM.test((L.ins || '').toLowerCase().replace(/\s+/g, ' '))) break; } return out; }

// ---- the transformation ----
// kinds of field: OP1, OP2 (operand bytes), OPA1 (the address of operand byte 1, for live reads),
// ABS (an address, = OP2:OP1), TGT (a Z80 address), RET (the 6502 return address - 1, for JSR),
// NXT6 (the next instruction's 6502 address), CUR6 (this instruction's)
var PH = { A: { OP1: 0x5A, OP2: 0x3C, OPA1: 0x1357, ABS: 0x2468, TGT: 0x4321, RETH: 0x77, RETL: 0x66, NXT6: 0x6543, CUR6: 0x7654, x_sidw: 0xF101, x_rts: 0xF202, x_jmpde: 0xF303, x_emul: 0xF404 },
	B: { OP1: 0xA5, OP2: 0xC3, OPA1: 0x9BDF, ABS: 0xACE0, TGT: 0x8765, RETH: 0x88, RETL: 0x99, NXT6: 0xFEDC, CUR6: 0xEDCB, x_sidw: 0xE111, x_rts: 0xE222, x_jmpde: 0xE333, x_emul: 0xE444 } };
function transform(body, variant) {
	// variant: 'const' (operands as constants), 'live' (operands read from the 6502 bytes),
	// writes: 'ck' (check $D4 at run time), 'nw' (no check), 'sw' (always a SID write)
	var out = [], fetch = 0, used = {}, n = body.length;
	for (var k = 0; k < n; k++) {
		var L = body[k], s = (L.ins || '').replace(/\s+/g, ' ').trim(), sl = s.toLowerCase();
		var lab = L.label && k > 0 ? '.' + L.label + ':' : null;
		if (lab) out.push(lab);
		if (!s) continue;
		// ex de,hl / ld e,(hl) / inc hl / ld d,(hl) / inc hl / ex de,hl: an absolute address into HL
		if (sl == 'ex de,hl' && k + 5 < n && body.slice(k + 1, k + 6).map(function (x) { return (x.ins || '').toLowerCase().replace(/\s+/g, ' '); }).join('|') == 'ld e,(hl)|inc hl|ld d,(hl)|inc hl|ex de,hl') {
			out.push(variant.ops == 'live' ? '  ld hl,(Q_OPA1)' : '  ld hl,Q_ABS'); fetch = 2; k += 5; continue;
		}
		// ld a,(de) / inc de: an operand byte
		if (sl == 'ld a,(de)' && k + 1 < n && (body[k + 1].ins || '').toLowerCase().replace(/\s+/g, ' ') == 'inc de') {
			fetch++;
			out.push(variant.ops == 'live' ? '  ld a,(Q_OPA1' + (fetch == 2 ? '+1' : '') + ')' : '  ld a,Q_OP' + fetch); k++; continue;
		}
		// ld h,d / ld l,e / inc de: HL at the immediate operand (read live: patched immediates work)
		if (sl == 'ld h,d' && k + 2 < n && (body[k + 1].ins || '').toLowerCase().replace(/\s+/g, ' ') == 'ld l,e' && (body[k + 2].ins || '').toLowerCase().replace(/\s+/g, ' ') == 'inc de') {
			out.push('  ld hl,Q_OPA1'); fetch = 1; k += 2; continue;
		}
		if (/^jp \(ix\)$/.test(sl)) { out.push(k == n - 1 ? '' : '  jp .end'); continue; }
		if (/^jp (write_loop|read_write_loop)$/.test(sl)) {
			if (variant.w == 'ck') out.push('  ld a,h', '  cp #d4', '  call z,x_sidw');
			else if (variant.w == 'sw') out.push('  call x_sidw');
			if (k < n - 1) out.push('  jp .end');
			continue;
		}
		if (/\bde\b|\(de\)/.test(sl) && !/^ex af/.test(sl)) throw new Error('unhandled DE use: ' + s);
		// jumps to internal labels become local
		s = s.replace(/^(jp|jr)(\s+(?:n?z|n?c|p|m|pe|po),|\s+)(\w+)$/i, function (all, op, cc, t) { return op + cc + (at[t] != null && !/^i_/.test(t) ? '.' + t : t); });
		out.push('  ' + s);
	}
	out.push('.end:');
	transform.fetched = fetch;
	return out;
}

// ---- the opcodes ----
var T = {};
function special(op, h) {
	if (/^i_(bpl|bmi|bvc|bvs|bcc|bcs|beq|bne)$/.test(h)) return 'branch';
	if (h == 'i_jmp_a') return 'jmp'; if (h == 'i_jmp_i') return 'jmpi'; if (h == 'i_jsr') return 'jsr';
	if (h == 'i_rts' || h == 'i_brk') return 'rts'; if (h == 'i_rti') return 'emul';
	if (h == 'i_sed' || h == 'i_cld') return 'emul';                   // (decimal mode: the emulation's patched ADC/SBC)
	if (/^i_bit_/.test(h)) return 'bit';
	if (/^i_undoc_/.test(h) || h == 'main_loop') return 'nop';
	return null;
}
var BR = {                                    // a branch: its test, then jp cc,TGT
	i_bpl: ['  inc c', '  dec c', '  jp p,Q_TGT'], i_bmi: ['  inc c', '  dec c', '  jp m,Q_TGT'],
	i_beq: ['  inc c', '  dec c', '  jp z,Q_TGT'], i_bne: ['  inc c', '  dec c', '  jp nz,Q_TGT'],
	i_bvc: ['  exx', '  bit 6,e', '  exx', '  jp z,Q_TGT'], i_bvs: ['  exx', '  bit 6,e', '  exx', '  jp nz,Q_TGT'],
	i_bcc: ['  ex af,af\'', '  jr c,.n', '  ex af,af\'', '  jp Q_TGT', '.n:', '  ex af,af\''],
	i_bcs: ['  ex af,af\'', '  jr nc,.n', '  ex af,af\'', '  jp Q_TGT', '.n:', '  ex af,af\'']
};
var UNDOC = { i_undoc_1: 1, i_undoc_2: 2, i_undoc_3: 3, main_loop: 1 };
var variants = {};
for (var op = 0; op < 256; op++) {
	var h = alias(dt[op]), sp = special(op, h), V = {};
	if (sp == 'branch') V.br = BR[h];
	else if (sp == 'jmp') V.jmp = ['  jp Q_TGT'];
	else if (sp == 'jsr') V.jsr = ['  exx', '  ld (hl),Q_RETH', '  dec l', '  ld (hl),Q_RETL', '  dec l', '  exx', '  jp Q_TGT'];
	else if (sp == 'rts') V.rts = ['  jp x_rts'];
	else if (sp == 'jmpi') { V.jmpi = ['  ld hl,Q_ABS', '  ld e,(hl)', '  inc l', '  ld d,(hl)', '  jp x_jmpde']; V.jmpi_live = ['  ld hl,(Q_OPA1)', '  ld e,(hl)', '  inc l', '  ld d,(hl)', '  jp x_jmpde']; }
	else if (sp == 'emul') V.emul = ['  ld de,Q_CUR6', '  jp x_emul'];
	else if (sp == 'nop') V.nop = [];
	else if (sp == 'bit') {
		// BIT: Simon looks at the next opcode - BEQ/BNE next: C = A AND M (Z); else C = M (N)
		var body = region(h).filter(function (L) { return !/^(bit_setz)$/.test(L.label || ''); });
		var pre = [];
		for (var k = 0; k < body.length; k++) { if ((body[k].ins || '').toLowerCase().replace(/\s+/g, ' ') == 'ld c,(hl)') break; pre.push(body[k]); }
		var vz = pre.concat([{ ins: 'ld c,(hl)' }, { ins: 'ld a,c' }, { ins: 'and %01000000' }, { ins: 'exx' }, { ins: 'ld e,a' }, { ins: 'exx' }, { ins: 'ld a,b' }, { ins: 'and c' }, { ins: 'ld c,a' }]);
		var vn = pre.concat([{ ins: 'ld c,(hl)' }, { ins: 'ld a,c' }, { ins: 'and %01000000' }, { ins: 'exx' }, { ins: 'ld e,a' }, { ins: 'exx' }]);
		V.bitz = transform(vz, { ops: 'const' }); V.fetch = transform.fetched; V.bitz_live = transform(vz, { ops: 'live' });
		V.bitn = transform(vn, { ops: 'const' }); V.bitn_live = transform(vn, { ops: 'live' });
	} else {
		var body = withBlocks(region(h)), writes = body.some(function (L) { return /^jp\s+(write_loop|read_write_loop)$/i.test((L.ins || '').trim()); });
		var absmode = body.some(function (L) { return (L.ins || '').toLowerCase().replace(/\s+/g, ' ') == 'ex de,hl'; }) && !/_(ix|iy|ax|ay|zx|zy)$/.test(h);
		V.const = transform(body, { ops: 'const', w: 'ck' }); V.fetch = transform.fetched;
		V.live = transform(body, { ops: 'live', w: 'ck' });
		if (writes) { V.nw = transform(body, { ops: 'const', w: 'nw' }); V.sw = transform(body, { ops: 'const', w: 'sw' }); V.nw_live = transform(body, { ops: 'live', w: 'nw' }); }
		V.writes = writes; V.abs = absmode;
	}
	var len = sp == 'nop' ? UNDOC[h] || 1 : sp == 'branch' ? 2 : /^(jmp|jsr|jmpi)$/.test(sp) ? 3 : /^(rts|emul)$/.test(sp) ? 1 : 1 + V.fetch;
	variants[op] = { h: h, kind: sp || 'normal', len: len, V: V };
}

// ---- assemble each template twice; the differing bytes are the fields ----
function asmAll(P, ORG) {
	ORG = ORG || 0;
	var o = ['  device NOSLOT64K', 'x_sidw equ #' + P.x_sidw.toString(16), 'x_rts equ #' + P.x_rts.toString(16), 'x_jmpde equ #' + P.x_jmpde.toString(16), 'x_emul equ #' + P.x_emul.toString(16), 'zero_page_msb equ #00',
		'Q_OP1 equ #' + P.OP1.toString(16), 'Q_OP2 equ #' + P.OP2.toString(16), 'Q_OPA1 equ #' + P.OPA1.toString(16), 'Q_ABS equ #' + P.ABS.toString(16),
		'Q_TGT equ #' + P.TGT.toString(16), 'Q_RETH equ #' + P.RETH.toString(16), 'Q_RETL equ #' + P.RETL.toString(16), 'Q_CUR6 equ #' + P.CUR6.toString(16)];
	var slot = 0, list = [];
	for (var op = 0; op < 256; op++) Object.keys(variants[op].V).forEach(function (vk) {
		var v = variants[op].V[vk];
		if (!Array.isArray(v)) return;
		o.push('  org #' + (ORG + slot * 128).toString(16), 't' + slot + ':');
		v.forEach(function (x) { o.push(x.replace(/^\.(\w+):$/, '.$1:').replace(/^  /, '        ')); });
		o.push('t' + slot + '_end:', '  assert t' + slot + '_end - t' + slot + ' <= 128');
		list.push([op, vk, slot]); slot++;
	});
	o.push('  savebin "xt.bin", #' + ORG.toString(16) + ', ' + slot * 128);
	fs.writeFileSync(path.join(B, 'xt.asm'), o.join('\n') + '\n');
	cp.execSync(SJ + ' --nologo --msg=err --outprefix=build/ --sym=build/xt.sym build/xt.asm', { cwd: ROOT, stdio: 'inherit' });
	var sym = {};
	fs.readFileSync(path.join(B, 'xt.sym'), 'latin1').split('\n').forEach(function (l) { var m = /^(\w+): EQU 0x([0-9A-F]+)/.exec(l); if (m) sym[m[1]] = parseInt(m[2], 16); });
	return { bin: fs.readFileSync(path.join(B, 'xt.bin')), list: list, sym: sym };
}
var txt = [];
for (var op = 0; op < 256; op++) Object.keys(variants[op].V).forEach(function (vk) { var v = variants[op].V[vk]; if (Array.isArray(v)) txt.push('; ' + op.toString(16).toUpperCase().padStart(2, '0') + ' ' + variants[op].h + ' ' + vk, v.join('\n')); });
fs.writeFileSync(path.join(B, 'xtempl.txt'), txt.join('\n') + '\n');
var A = asmAll(PH.A), Bb = asmAll(PH.B), C = asmAll(PH.A, 0x0100);     // (C: moved - the words that move with it are the template's own jumps)
var out = {};
A.list.forEach(function (e) {
	var op = e[0], vk = e[1], slot = e[2], len = A.sym['t' + slot + '_end'] - A.sym['t' + slot];
	var a = A.bin.subarray(slot * 128, slot * 128 + len), b = Bb.bin.subarray(slot * 128, slot * 128 + len), c = C.bin.subarray(slot * 128, slot * 128 + len), fields = [];
	for (var k = 0; k < len; k++) {
		// a word that moved with the template (its high byte 1 more in C): one of its own jumps
		if (k + 1 < len && a[k] == b[k] && a[k + 1] == b[k + 1] && a[k] == c[k] && ((c[k + 1] - a[k + 1]) & 255) == 0x01) { fields.push([k, 'REL', (a[k] | a[k + 1] << 8) - slot * 128]); k++; continue; }
		if (a[k] == b[k]) continue;
		// which placeholder: match a 16-bit (low then high) or 8-bit value
		var found = null;
		['OPA1', 'ABS', 'TGT', 'CUR6', 'x_sidw', 'x_rts', 'x_jmpde', 'x_emul'].forEach(function (f) { if (!found && k + 1 < len && (a[k] | a[k + 1] << 8) == PH.A[f] && (b[k] | b[k + 1] << 8) == PH.B[f]) found = [f, 2]; });
		if (!found && k + 1 < len && (a[k] | a[k + 1] << 8) == PH.A.OPA1 + 1 && (b[k] | b[k + 1] << 8) == PH.B.OPA1 + 1) found = ['OPA2', 2];
		['OP1', 'OP2', 'RETH', 'RETL'].forEach(function (f) { if (!found && a[k] == PH.A[f] && b[k] == PH.B[f]) found = [f, 1]; });
		if (!found) throw new Error('op ' + op.toString(16) + ' ' + vk + ': unknown field at ' + k);
		fields.push([k, found[0]]); k += found[1] - 1;
	}
	var bytes = Array.from(a);
	fields.forEach(function (f) { if (f[1] == 'REL') { bytes[f[0]] = f[2] & 255; bytes[f[0] + 1] = f[2] >> 8; return; } bytes[f[0]] = 0; if (/^(OPA1|OPA2|ABS|TGT|CUR6|x_\w+)$/.test(f[1])) bytes[f[0] + 1] = 0; });
	out[op] = out[op] || { h: variants[op].h, kind: variants[op].kind, len: variants[op].len, writes: variants[op].V.writes || false, abs: variants[op].V.abs || false, t: {} };
	out[op].t[vk] = { b: bytes, f: fields };
});
fs.writeFileSync(path.join(B, 'xtempl.json'), JSON.stringify(out));
var n = 0, tot = 0; Object.keys(out).forEach(function (op) { Object.keys(out[op].t).forEach(function (k) { n++; tot += out[op].t[k].b.length; }); });
console.log('mkxlat: ' + Object.keys(out).length + ' opcodes, ' + n + ' templates, ' + tot + ' bytes -> build/xtempl.json');
