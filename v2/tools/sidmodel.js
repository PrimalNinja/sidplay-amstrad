// tools/sidmodel.js - CPC SID's player, step for step as the Z80 does it, on the PC: the tables it
// uses (written to build/TABLES.BIN for the player to include) and its sound, to hear each method
// and to check the CPC's sound against.
// (c) 2026 Cyborg Unicorn Pty Ltd
//
// The methods, one bit a SID voice (the mask): set - soft (synthesised as samples), clear - lazy
// (the AY's own tone or noise). Mask 0 is all lazy, 7 all soft, 1-6 the hybrids.
//   - every 7812.5th of a second each soft voice's AY channel's volume is written by the DMA (a
//     ring each): its wave x its level, to the nearest of the AY's 16 steps; lazy voices'
//     channels get their envelope's volume twice a third
//   - lazy voices' tone periods, the noise period and the mixer go in ring 0's spare slots,
//     once a third (64 samples, 8.2 ms)
//   - the envelopes step every 32 samples
//   - once a frame (50 a second) the tune's player runs and the voices are set from the SID
//
//   node tools/sidmodel.js dump.json out.wav [--mask=0-7] [--seconds=n]
//   node tools/sidmodel.js --tables build/TABLES.BIN
'use strict';
var fs = require('fs');
var SIDCLK = 985248, FS = 7812.5, TICK = 32, THIRD = 64;
var AMP = [0, 836, 1212, 1773, 2619, 3875, 5397, 8823, 10392, 16706, 23339, 29292, 36969, 46421, 55195, 65535].map(function (v) { return v / 65535; });

// ---- the tables ----
var T = {};
T.TRI = []; for (var i = 0; i < 256; i++) T.TRI.push(i < 128 ? i * 2 : 511 - i * 2);
// VOL[l][w]: a soft voice's AY volume at level l (0-31) for wave value w: the amplitude w/255 x
// l/31 to the nearest of the AY's 16 log steps (each soft voice has its own channel)
T.VOL = [];
for (var l = 0; l < 32; l++) {
	var row = [];
	for (i = 0; i < 256; i++) { var want = i / 255 * l / 31, k = 0; for (var q = 1; q < 16; q++) if (Math.abs(AMP[q] - want) < Math.abs(AMP[k] - want)) k = q; row.push(k); }
	T.VOL.push(row);
}
// ladders of 1, 2 and 3 channels: a sum (0 - 85 x n, as a byte) -> each channel's volume
function ladder(n) {
	var st = [], v = [], lv = [0]; for (var c = 0; c < n; c++) v.push(0); st.push(v.slice());
	while (v.reduce(function (a, b) { return a + b; }) < 15 * n) {
		var best = null;
		for (c = 0; c < n; c++) if (v[c] < 15) { var w = v.slice(); w[c]++; var L = w.reduce(function (a, b) { return a + AMP[b]; }, 0); if (!best || L < best.L) best = { L: L, w: w }; }
		v = best.w; st.push(v.slice()); lv.push(best.L);
	}
	var out = [];
	for (var s = 0; s < 256; s++) {
		var want = s / 85, k = 0;
		for (var j = 1; j < lv.length; j++) if (Math.abs(lv[j] - want) < Math.abs(lv[k] - want)) k = j;
		out.push(st[k]);
	}
	return out;
}
T.OUT = [null, ladder(1), ladder(2), ladder(3)];
// a lazy voice's AY volume for level 0-31 (linear level -> the nearest log step); triangles softer
T.ENVVOL = [[], []];
for (l = 0; l < 32; l++) [1, 0.6].forEach(function (g, t) {
	var want = l / 31 * g, k = 0; for (var v = 0; v < 16; v++) if (Math.abs(AMP[v] - want) < Math.abs(AMP[k] - want)) k = v; T.ENVVOL[t].push(k);
});
// the master volume (0-15) x the envelope's top 5 bits -> the level 0-31
T.VSCALE = [];
for (var vm = 0; vm < 16; vm++) for (var e = 0; e < 32; e++) T.VSCALE.push(Math.floor(e * vm / 15));
// the envelope: a step per tick in 8.8 (SID clocks in a tick / the rate's clocks a step), at most a
// whole 255; the exponential fall's shift by level (the SID's 1, 2, 4, 8, 16, 30 -> 32)
var RATE = [9, 32, 63, 95, 149, 220, 267, 313, 392, 977, 1954, 3126, 3907, 11720, 19532, 31251];
var CLK_TICK = SIDCLK / FS * TICK;
T.INC = RATE.map(function (r) { return Math.min(65280, Math.round(256 * CLK_TICK / r)); });
T.EXPSH = []; for (e = 0; e < 256; e++) T.EXPSH.push(e >= 93 ? 0 : e >= 54 ? 1 : e >= 26 ? 2 : e >= 14 ? 3 : e >= 6 ? 4 : 5);
// NOISE: 2K of the SID's own noise - its 23-bit shift register clocked 2048 times from its
// start, the output byte from bits 22, 20, 16, 13, 11, 7, 4, 2 each time
T.NOISE = [];
(function () { var r = 0x7FFFF8; for (var i = 0; i < 2048; i++) {
	r = ((r << 1) | (((r >> 22) ^ (r >> 17)) & 1)) & 0x7FFFFF;
	T.NOISE.push((r >> 22 & 1) << 7 | (r >> 20 & 1) << 6 | (r >> 16 & 1) << 5 | (r >> 13 & 1) << 4 | (r >> 11 & 1) << 3 | (r >> 7 & 1) << 2 | (r >> 4 & 1) << 1 | (r >> 2 & 1));
} })();
var KSTEP = Math.round(SIDCLK / 16777216 * 65536 / FS * 65536);     // phase step = F x KSTEP >> 16

// TABLES.BIN, page by page (each table on its own 256-byte page), from &7A00:
//   7A TRI  7B ENVVOL square (and from &7B40 the shifted envelope steps)  7C ENVVOL triangle
//   7D EXPSH (&40 + shift x 32)  7E VSCALE lo (vol 0-7)  7F VSCALE hi
//   80-9F VOL (32 pages: a soft voice's AY volume, its level x its wave), to &9FFF
// (NOISE, &A000-&A7FF, the player makes itself at its start: past BASIC's top of memory)
// and build/tables.inc: the envelope steps (INC, 16 words) and KSTEP for the code
function tables() {
	var pages = [];
	function page(a) { var b = Buffer.alloc(256, 0); a.forEach(function (x, j) { b[j] = x; }); pages.push(b); }
	page(T.TRI);
	// the ENVVOL square page's spare: from &40, the envelope steps already shifted (shift x 32 +
	// rate x 2, words), the decay's and release's exponential slowing done by one lookup
	var e7b = T.ENVVOL[0].concat(new Array(32).fill(0));
	for (var sh = 0; sh < 6; sh++) T.INC.forEach(function (v) { e7b.push((v >> sh) & 255, v >> sh >> 8); });
	page(e7b);
	page(T.ENVVOL[1]);
	page(T.EXPSH.map(function (x) { return 0x40 + x * 32; }));     // (where its steps start, in the page above)
	page(T.VSCALE.slice(0, 256)); page(T.VSCALE.slice(256));
	pages.push(Buffer.alloc(512, 0)); pages.pop();     // (no gap)
	for (l = 0; l < 32; l++) page(T.VOL[l]);
	return Buffer.concat(pages);
}

// the AY period for a SID frequency, the Z80's way: F's top bits normalised, a reciprocal from a
// 512-word table, shifted back: 1064283 / F to within about 0.1%
T.RECIP = []; for (var r9 = 0; r9 < 512; r9++) T.RECIP.push(Math.round(1064283 / 64 * 64 / (512 + r9 + 0.5)));
function period(F) {
	if (!F) return 0;
	var n = 0, Fn = F;
	while (!(Fn & 0x8000)) { Fn = (Fn << 1) & 0xFFFF; n++; }
	var p = T.RECIP[(Fn >> 6) & 511];                  // = 1064283 x 64 / Fn
	p = n >= 6 ? p << (n - 6) : p >> (6 - n);
	return Math.max(1, Math.min(4095, p));
}

// ---- the player ----
function Voice() { this.ph = 0; this.step = 0; this.env = 0; this.st = 2; this.gate = 0; this.np = 0; this.pg = 0; this.lvl = 0; }
function play(D, mask, seconds) {
	var NF = Math.min(D.frames.length, Math.round(seconds * D.rate));
	var N = Math.floor(NF * FS / D.rate);
	var V = [new Voice(), new Voice(), new Voice()];
	var nsoft = (mask & 1) + (mask >> 1 & 1) + (mask >> 2 & 1), dac = [];
	for (var c = 0; c < 3; c++) if (mask >> c & 1) dac.push(c);
	var vol = new Uint8Array(N * 3);                     // each sample, each channel's AY volume
	var regsAt = [];                                     // each third: the AY registers ring 0 sets
	var cur = { per: [0, 0, 0], np: 1, mixer: 0x3F, wave: [0, 0, 0], pw: [0, 0, 0], ad: [0, 0, 0], sr: [0, 0, 0], tri: [0, 0, 0], mvol: 0, on: [0, 0, 0] };
	var frameAcc = 0, fi = 0;
	for (var s = 0; s < N; s++) {
		if (s % THIRD == 0) {
			// the interrupt: frames due (156.25 samples each) run first (as the main loop would)
			frameAcc += 256;
			while (frameAcc >= 625 && fi < NF) { frameAcc -= 625; frame(D, fi++, V, cur, mask); }
			regsAt.push({ per: cur.per.slice(), np: cur.np, mixer: cur.mixer });
		}
		if (s % TICK == 0) for (var v = 0; v < 3; v++) {
			envTick(V[v], cur.ad[v], cur.sr[v]);
			V[v].lvl = T.VSCALE[cur.mvol * 32 + (V[v].env >> 11)];
		}
		var sum = 0;
		for (v = 0; v < 3; v++) {
			var X = V[v];
			if (mask >> v & 1) {
				X.ph = (X.ph + X.step) & 0xFFFF;
				var hi = X.ph >> 8, C = cur.wave[v], w = 255;
				if (!cur.on[v]) w = 128;
				else if (C & 8) {
					// noise (alone, or with others: a 6581 makes those near-silent anyway): the noise
					// position steps step/16 a sample, its top byte through a page of NOISE, the
					// next page (of 8) each time it wraps: the SID's noise clock (step/4096 a sample)
					X.np += X.step >> 4;
					if (X.np > 0xFFFF) { X.np &= 0xFFFF; X.pg = (X.pg + 1) & 7; }
					w = T.NOISE[X.pg * 256 + (X.np >> 8)];
				} else {
					if (C & 1) w &= T.TRI[hi];
					if (C & 2) w &= hi;
					if (C & 4) w &= hi < cur.pw[v] ? 255 : 0;
				}
				vol[s * 3 + v] = cur.on[v] ? T.VOL[X.lvl][w] : 0;
			} else vol[s * 3 + v] = cur.on[v] ? T.ENVVOL[cur.tri[v]][X.lvl] : 0;
		}
	}
	return { vol: vol, regsAt: regsAt, N: N };
}
function envTick(X, ad, sr) {
	if (X.st == 0) { X.env += T.INC[ad >> 4]; if (X.env >= 0xFF00) { X.env = 0xFF00; X.st = 1; } }
	else {
		var S = ((sr >> 4) * 17) << 8, inc = T.INC[X.st == 1 ? ad & 15 : sr & 15] >> T.EXPSH[X.env >> 8];
		var floor = X.st == 1 ? S : 0;
		if (X.env > floor) X.env = Math.max(floor, X.env - inc);
	}
}
function frame(D, f, V, cur, mask) {
	var R = D.frames[f], chg = [0, 0, 0];
	D.ctrl[f].forEach(function (w) { chg[w[0]] = 1; });
	cur.mvol = R[24] & 15;
	var mixer = 0x3F;
	for (var v = 0; v < 3; v++) {
		var o = v * 7, F = R[o] | R[o + 1] << 8, C = R[o + 4], X = V[v], g = C & 1;
		if (g != X.gate || (chg[v] && g && D.ctrl[f].filter(function (w) { return w[0] == v; }).some(function (w) { return !(w[1] & 1); }))) X.st = g ? 0 : 2;
		X.gate = g;
		cur.ad[v] = R[o + 5]; cur.sr[v] = R[o + 6];
		cur.wave[v] = C >> 4; cur.pw[v] = (R[o + 3] & 15) << 4 | R[o + 2] >> 4;
		cur.on[v] = !(C & 8) && (C >> 4) != 0 && F != 0;
		X.step = (F >> 1) - (F >> 7);                    // (the Z80's: x 0.4922, the SID's 0.4926)
		cur.tri[v] = (C >> 4) == 1 ? 1 : 0;
		if (!(mask >> v & 1)) {                              // lazy: the AY's tone or noise
			var per = period(F);
			if (C & 0x80) { mixer &= ~(8 << v); cur.np = Math.max(1, Math.min(31, (per + 4) >> 3)); cur.per[v] = 0; }
			else { mixer &= ~(1 << v); cur.per[v] = F ? per : 0; }
		}
	}
	cur.mixer = mixer;
}

// ---- the AY, the DMA's way: volumes each sample, tone and noise registers each third ----
function renderAY(p, rate) {
	rate = rate || 44100;
	var M = Math.floor(p.N * rate / FS), out = new Float64Array(M), cnt = [0, 0, 0], sq = [0, 0, 0], nc = 0, lfsr = 1;
	var clk = 125000 / rate, acc = 0;                    // tone and noise counters run at 1 MHz / 8
	for (var m = 0; m < M; m++) {
		var s = Math.min(p.N - 1, Math.floor(m * FS / rate)), r = p.regsAt[Math.floor(s / THIRD)];
		acc += clk;
		while (acc >= 1) {
			acc--;
			if (++nc >= r.np * 2) { nc = 0; var bit = (lfsr ^ (lfsr >> 3)) & 1; lfsr = (lfsr >> 1) | (bit << 16); }
			for (var c = 0; c < 3; c++) if (r.per[c] && ++cnt[c] >= r.per[c]) { cnt[c] = 0; sq[c] ^= 1; }
		}
		var sum = 0;
		for (c = 0; c < 3; c++) {
			var toneOn = !(r.mixer >> c & 1), noiseOn = !(r.mixer >> (c + 3) & 1);
			var g = (toneOn ? sq[c] : 1) & (noiseOn ? lfsr & 1 : 1);
			sum += g ? AMP[p.vol[s * 3 + c]] : 0;
		}
		out[m] = sum / 3;
	}
	return { x: out, rate: rate };
}
function wav(file, a) {
	var n = a.x.length, b = Buffer.alloc(44 + n * 2), mean = 0, pk = 1e-9, i;
	for (i = 0; i < n; i++) mean += a.x[i]; mean /= n;
	for (i = 0; i < n; i++) pk = Math.max(pk, Math.abs(a.x[i] - mean));
	b.write('RIFF', 0); b.writeUInt32LE(36 + n * 2, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16);
	b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(a.rate, 24); b.writeUInt32LE(a.rate * 2, 28);
	b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(n * 2, 40);
	for (i = 0; i < n; i++) b.writeInt16LE(Math.round((a.x[i] - mean) / pk * 28000), 44 + i * 2);
	fs.writeFileSync(file, b);
}
module.exports = { T: T, tables: tables, play: play, renderAY: renderAY, wav: wav, KSTEP: KSTEP };

if (require.main === module) {
	var a = process.argv.slice(2), opt = {};
	a = a.filter(function (x) { var m = /^--(\w+)(?:=(.*))?$/.exec(x); if (m) { opt[m[1]] = m[2] === undefined ? true : m[2]; return false; } return true; });
	if (opt.tables) {
		var tf = opt.tables === true ? a[0] : opt.tables;
		fs.writeFileSync(tf, tables());
		fs.writeFileSync(require('path').join(require('path').dirname(tf), 'tables.inc'),
			'; made by tools/sidmodel.js\nKSTEP EQU ' + KSTEP + '\nenv_inc: dw ' + T.INC.join(',') + '\n' +
			'            ifndef  NEXT\nrecip:\n' + T.RECIP.map(function (v, i) { return (i % 16 ? ',' : (i ? '\n' : '') + '            dw ') + v; }).join('') + '\n            else\n' +
			'; the Next (its AY at 1.75MHz: 1862495 / F)\nrecip_next:\n' +
			T.RECIP.map(function (v, i) { return (i % 16 ? ',' : (i ? '\n' : '') + '            dw ') + Math.round(1862495 / 64 * 64 / (512 + i + 0.5)); }).join('') + '\n            endif\n');
		console.log('tables: ' + tables().length + ' bytes, KSTEP ' + KSTEP); process.exit(0);
	}
	var D = JSON.parse(fs.readFileSync(a[0], 'utf8'));
	var p = play(D, +(opt.mask || 0), +(opt.seconds || 60));
	wav(a[1], renderAY(p));
	console.log(a[1] + ': mask ' + (opt.mask || 0) + ', ' + (p.N / FS).toFixed(1) + ' s');
}
