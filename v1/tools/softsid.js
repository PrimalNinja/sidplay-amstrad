// tools/softsid.js - a software SID for the 6128 Plus, made on the PC with only what the Z80 can
// do: the samples the DMA would play, as a WAV. Everything is bytes, tables and 16-bit adds:
//   - each voice: a 16-bit phase, stepped by the SID frequency x a constant (set once a frame)
//   - the wave from the phase's high byte: saw (itself), triangle (a table), pulse (compared
//     with the pulse width's high byte), noise (a 23-bit shift register clocked as the phase's
//     bit 11 changes, its top 8 bits); combined waves ANDed (as the SID roughly does)
//   - ring modulation (the triangle flipped by the voice before's top bit) and sync (the phase
//     reset when the voice before wraps)
//   - the envelope: a byte, the SID's ADSR stepped every 32 samples (not every sample), applied
//     through 32 tables of 256 (wave x level), so a voice is one table lookup
//   - the three voices' bytes (0-85 each) added: one byte 0-255, played as a step on the
//     three-channel ladder (46 steps, the AY's three volumes, as the speech player does)
// (c) 2026 Cyborg Unicorn Pty Ltd
//   node tools/softsid.js dump.json out.wav [--fs=7812|15625] [--seconds=n] [--ideal]
//     --ideal: the same voices without the ladder's steps (what the tables alone make)
'use strict';
var fs = require('fs');
var a = process.argv.slice(2), opt = {};
a = a.filter(function (x) { var m = /^--(\w+)(?:=(.*))?$/.exec(x); if (m) { opt[m[1]] = m[2] === undefined ? true : +m[2]; return false; } return true; });
var D = JSON.parse(fs.readFileSync(a[0], 'utf8'));
var FS = opt.fs == 15625 ? 15625 : 7812.5, SIDCLK = 985248;
var NF = Math.min(D.frames.length, Math.round((opt.seconds || 1e9) * D.rate));
var PERFRAME = FS / D.rate, TICK = 32;                      // samples a frame; an envelope step

// ---- the tables (all of them the Z80 holds) ----
var TRI = [], i, l;
for (i = 0; i < 256; i++) TRI.push(i < 128 ? i * 2 : 511 - i * 2);
// a voice's level: 32 envelope steps x 256 wave values -> 0-85 (85 = a third of 255)
var VOL = [];
for (l = 0; l < 32; l++) { var row = []; for (i = 0; i < 256; i++) row.push(Math.round(42.5 + (i - 127.5) / 255 * 85 * (l / 31))); VOL.push(row); }
// the ladder: 46 steps, A, B, C each up by one in turn (the quietest next), and a byte -> step
var AMP = [0, 836, 1212, 1773, 2619, 3875, 5397, 8823, 10392, 16706, 23339, 29292, 36969, 46421, 55195, 65535].map(function (v) { return v / 65535; });
var LAD = [[0, 0, 0]], LL = [0], s3 = [0, 0, 0];
while (s3[0] + s3[1] + s3[2] < 45) {
	var bb = null;
	for (var c = 0; c < 3; c++) if (s3[c] < 15) { var w = s3.slice(); w[c]++; var lv = AMP[w[0]] + AMP[w[1]] + AMP[w[2]]; if (!bb || lv < bb.l) bb = { l: lv, w: w }; }
	s3 = bb.w; LAD.push(s3); LL.push(bb.l);
}
var OUTB = [];                                              // a byte 0-255 -> the nearest step's level
for (i = 0; i < 256; i++) { var want = i / 255 * 3, k = 0; for (var j = 1; j < LL.length; j++) if (Math.abs(LL[j] - want) < Math.abs(LL[k] - want)) k = j; OUTB.push(LL[k]); }

// ---- the envelope, the SID's way: counter periods (in SID clocks per step) ----
var RATE = [9, 32, 63, 95, 149, 220, 267, 313, 392, 977, 1954, 3126, 3907, 11720, 19532, 31251];
function expDiv(e) { return e >= 93 ? 1 : e >= 54 ? 2 : e >= 26 ? 4 : e >= 14 ? 8 : e >= 6 ? 16 : 30; }
var CLK_TICK = SIDCLK / FS * TICK;                          // SID clocks in one envelope tick
function Voice() { this.ph = 0; this.env = 0; this.st = 2; this.gate = 0; this.acc = 0; this.lfsr = 0x7FFFF8; this.nz = 0; this.wrapped = 0; }
Voice.prototype.envTick = function (ad, sr) {
	var S = (sr >> 4) * 17;
	this.acc += CLK_TICK;
	for (;;) {
		var per = this.st == 0 ? RATE[ad >> 4] : (this.st == 1 ? RATE[ad & 15] : RATE[sr & 15]) * expDiv(this.env);
		if (this.acc < per) break;
		this.acc -= per;
		if (this.st == 0) { if (++this.env >= 255) { this.env = 255; this.st = 1; } }
		else if (this.st == 1) { if (this.env > S) this.env--; }
		else if (this.env > 0) this.env--;
	}
};
Voice.prototype.setGate = function (g) {
	if (g && !this.gate) this.st = 0;
	if (!g && this.gate) this.st = 2;
	this.gate = g;
};

var v = [new Voice(), new Voice(), new Voice()];
var N = Math.floor(NF * PERFRAME), out = new Float64Array(N), step = [0, 0, 0];
var KSTEP = SIDCLK / 16777216 * 65536 / FS;                 // 16-bit phase step per SID frequency unit
var cost = { samples: 0 };
for (var f = 0; f < NF; f++) {
	var R = D.frames[f];
	D.ctrl[f].forEach(function (cw) { v[cw[0]].setGate(cw[1] & 1); });
	for (var n = 0; n < 3; n++) {
		v[n].setGate(R[n * 7 + 4] & 1);
		step[n] = Math.round((R[n * 7] | R[n * 7 + 1] << 8) * KSTEP) & 0xFFFF;   // once a frame
	}
	var s0 = Math.floor(f * PERFRAME), s1 = Math.floor((f + 1) * PERFRAME);
	var vol = R[24] & 15;
	for (var s = s0; s < s1; s++) {
		if (s % TICK == 0) for (n = 0; n < 3; n++) v[n].envTick(R[n * 7 + 5], R[n * 7 + 6]);
		var sum = 0;
		for (n = 0; n < 3; n++) {
			var o = n * 7, C = R[o + 4], V = v[n], prev = v[(n + 2) % 3];
			var old = V.ph;
			V.ph = (V.ph + step[n]) & 0xFFFF;
			V.wrapped = V.ph < old;
			if (C & 2 && prev.wrapped) V.ph = 0;                                    // sync
			if ((V.ph ^ old) & 0x0800) { V.lfsr = ((V.lfsr << 1) | (((V.lfsr >> 22) ^ (V.lfsr >> 17)) & 1)) & 0x7FFFFF; V.nz = V.lfsr >> 15 & 255; }
			var hi = V.ph >> 8, wv = 255, any = 0;
			if (C & 8) { sum += 42; continue; }                                     // test bit
			if (C & 16) { var t = TRI[hi]; if (C & 4 && prev.ph & 0x8000) t ^= 255; wv &= t; any = 1; }   // triangle, ring mod
			if (C & 32) { wv &= hi; any = 1; }
			if (C & 64) { wv &= hi < ((R[o + 3] & 15) << 4 | R[o + 2] >> 4) ? 255 : 0; any = 1; }      // pulse
			if (C & 128) { wv &= V.nz; any = 1; }
			if (!any) wv = 128;
			var lvl = (V.env * vol / 15) >> 3;                                      // 0-31
			sum += VOL[lvl][wv];
		}
		out[s] = opt.ideal ? sum / 255 * 3 : OUTB[Math.min(255, sum)];
		cost.samples++;
	}
}
// to a WAV (44.1 kHz, each sample held, the mean taken off)
var SR = 44100, M = Math.floor(N * SR / FS), x = new Float64Array(M), mean = 0;
for (i = 0; i < M; i++) { x[i] = out[Math.floor(i * FS / SR)]; mean += x[i]; }
mean /= M;
var b = Buffer.alloc(44 + M * 2), pk = 1e-9;
for (i = 0; i < M; i++) pk = Math.max(pk, Math.abs(x[i] - mean));
b.write('RIFF', 0); b.writeUInt32LE(36 + M * 2, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16);
b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(SR, 24); b.writeUInt32LE(SR * 2, 28);
b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(M * 2, 40);
for (i = 0; i < M; i++) b.writeInt16LE(Math.round((x[i] - mean) / pk * 28000), 44 + i * 2);
fs.writeFileSync(a[1], b);
console.log(a[1] + ': ' + (N / FS).toFixed(1) + ' s at ' + FS + ' Hz' + (opt.ideal ? ' (no ladder)' : ' (the ladder)'));
