// tools/sid2ay.js - a SID tune's registers (tools/siddump.py) made into AY registers, and both
// played as WAVs: the SID (a simple model: three oscillators, their waves, ADSR; no filter) and
// the AY (a CPC's: 1 MHz, tone, noise, 16 log volumes), to hear what the conversion keeps.
// (c) 2026 Cyborg Unicorn Pty Ltd
//   node tools/sid2ay.js dump.json out [--rate=50|100|200] [--seconds=n]
//     writes out_sid.wav, out_ay.wav, out_ay.json (the AY registers, rate a second)
//   --rate: how often the AY's registers are set (50 = once a frame, as the CPU player would;
//     higher = the DMA updating volumes inside the frame, for smoother envelopes)
'use strict';
var fs = require('fs');
var a = process.argv.slice(2), opt = {};
a = a.filter(function (x) { var m = /^--(\w+)=(.*)$/.exec(x); if (m) { opt[m[1]] = +m[2]; return false; } return true; });
var D = JSON.parse(fs.readFileSync(a[0], 'utf8')), OUT = a[1] || 'out';
var SIDCLK = 985248, AYCLK = 1000000, SR = 44100;
var NF = Math.min(D.frames.length, Math.round((opt.seconds || 1e9) * D.rate));
var UP = Math.max(1, Math.round((opt.rate || D.rate) / D.rate));   // AY updates per SID frame

// ---- the SID's envelope (rates in ms per the datasheet: attack, decay/release) ----
var ATT = [2, 8, 16, 24, 38, 56, 68, 80, 100, 250, 500, 800, 1000, 3000, 5000, 8000];
var DR = ATT.map(function (v) { return v * 3; });
function Env() { this.lvl = 0; this.st = 'rel'; this.gate = 0; }
Env.prototype.step = function (dt, ad, sr) {           // dt in ms; a level 0-1 (linear)
	var A = ATT[ad >> 4], Dc = DR[ad & 15], S = (sr >> 4) / 15, R = DR[sr & 15];
	if (this.st == 'att') { this.lvl += dt / A; if (this.lvl >= 1) { this.lvl = 1; this.st = 'dec'; } }
	else if (this.st == 'dec') { if (this.lvl > S) this.lvl = Math.max(S, this.lvl - (dt / Dc) * 3 * this.lvl); }
	else this.lvl = Math.max(0, this.lvl - (dt / R) * 3 * this.lvl - 1e-5);
	return this.lvl;
};
Env.prototype.gateTo = function (g) {
	if (g && !this.gate) this.st = 'att';
	if (!g && this.gate) this.st = 'rel';
	this.gate = g;
};

// ---- the SID, simply (for listening against) ----
function renderSID() {
	var per = SR / D.rate, N = Math.floor(NF * per), out = new Float64Array(N);
	var ph = [0, 0, 0], env = [new Env(), new Env(), new Env()], lf = [0x7FFFF8, 0x7FFFF8, 0x7FFFF8], nz = [0, 0, 0], lastPh = [0, 0, 0];
	for (var f = 0; f < NF; f++) {
		var R = D.frames[f];
		// the control writes this frame, in order (a gate off then on retriggers)
		D.ctrl[f].forEach(function (w) { env[w[0]].gateTo(w[1] & 1); });
		for (var v = 0; v < 3; v++) env[v].gateTo(R[v * 7 + 4] & 1);
		var s0 = Math.floor(f * per), s1 = Math.floor((f + 1) * per);
		for (var s = s0; s < s1; s++) {
			var sum = 0;
			for (v = 0; v < 3; v++) {
				var o = v * 7, F = R[o] | R[o + 1] << 8, PW = (R[o + 2] | (R[o + 3] & 15) << 8) / 4096, C = R[o + 4];
				var e = env[v].step(1000 / SR, R[o + 5], R[o + 6]);
				ph[v] = (ph[v] + F * SIDCLK / 16777216 / SR) % 1;
				if (ph[v] < lastPh[v]) { lf[v] = ((lf[v] << 1) | (((lf[v] >> 22) ^ (lf[v] >> 17)) & 1)) & 0x7FFFFF; nz[v] = (lf[v] >> 15 & 255) / 128 - 1; }
				lastPh[v] = ph[v];
				if (C & 8) continue;                         // test bit
				var p = ph[v], w = 0, n = 0;
				if (C & 16) { w += p < 0.5 ? 4 * p - 1 : 3 - 4 * p; n++; }
				if (C & 32) { w += 2 * p - 1; n++; }
				if (C & 64) { w += p < PW ? 1 : -1; n++; }
				if (C & 128) { w += nz[v] * 4; n++; }
				if (n) sum += (w / n) * e;
			}
			out[s] = sum * (R[24] & 15) / 15 / 3;
		}
	}
	return out;
}

// ---- the conversion: per AY update, three voices to AY tone periods, volumes and noise ----
var AMP = [0, 836, 1212, 1773, 2619, 3875, 5397, 8823, 10392, 16706, 23339, 29292, 36969, 46421, 55195, 65535].map(function (v) { return v / 65535; });
function toVol(x) { var b = 0; for (var i = 0; i < 16; i++) if (Math.abs(AMP[i] - x) < Math.abs(AMP[b] - x)) b = i; return b; }
function convert() {
	var env = [new Env(), new Env(), new Env()], steps = [];
	for (var f = 0; f < NF; f++) {
		var R = D.frames[f];
		D.ctrl[f].forEach(function (w) { env[w[0]].gateTo(w[1] & 1); });
		for (var v = 0; v < 3; v++) env[v].gateTo(R[v * 7 + 4] & 1);
		for (var u = 0; u < UP; u++) {
			var st = { period: [0, 0, 0], vol: [0, 0, 0], tone: [0, 0, 0], noise: [0, 0, 0], np: 31 };
			for (v = 0; v < 3; v++) {
				var o = v * 7, F = R[o] | R[o + 1] << 8, C = R[o + 4];
				var e = env[v].step(1000 / D.rate / UP, R[o + 5], R[o + 6]);
				var hz = F * SIDCLK / 16777216;
				st.period[v] = hz > 0 ? Math.max(1, Math.min(4095, Math.round(AYCLK / 16 / hz))) : 0;
				var waves = C & 0xF0, lv = e * (R[24] & 15) / 15;
				if (C & 8 || !waves) lv = 0;
				if (waves & 0x10 && !(waves & 0x60)) lv *= 0.6;   // a triangle: softer than a square
				if (waves & 0x80) {                                // noise: the AY's (one for all three)
					st.noise[v] = 1;
					st.np = Math.max(1, Math.min(31, Math.round(AYCLK / 16 / Math.max(1, hz * 8))));
				} else st.tone[v] = 1;
				st.vol[v] = toVol(lv);
			}
			steps.push(st);
		}
	}
	return steps;
}

// ---- the AY (its square tones, its 17-bit noise, the volumes) ----
function renderAY(steps) {
	var rate = D.rate * UP, per = SR / rate, N = Math.floor(steps.length * per), out = new Float64Array(N);
	var cnt = [0, 0, 0], out1 = [0, 0, 0], ncnt = 0, lfsr = 1, step = AYCLK / 8 / SR;   // tone counters run at 1 MHz / 8
	for (var s = 0; s < N; s++) {
		var st = steps[Math.min(steps.length - 1, Math.floor(s / per))], sum = 0;
		for (var k = 0; k < step; k++) {
			if (++ncnt >= st.np * 2) { ncnt = 0; var bit = (lfsr ^ (lfsr >> 3)) & 1; lfsr = (lfsr >> 1) | (bit << 16); }
			for (var v = 0; v < 3; v++) if (st.period[v] && ++cnt[v] >= st.period[v]) { cnt[v] = 0; out1[v] ^= 1; }
		}
		for (v = 0; v < 3; v++) {
			var on = (st.tone[v] ? out1[v] : 1) & (st.noise[v] ? lfsr & 1 : 1);
			sum += on ? AMP[st.vol[v]] : 0;
		}
		out[s] = sum / 3;
	}
	var m = 0; for (s = 0; s < N; s++) m += out[s]; m /= N;
	for (s = 0; s < N; s++) out[s] -= m;
	return out;
}

function wav(file, x) {
	var n = x.length, b = Buffer.alloc(44 + n * 2), pk = 1e-9;
	for (var i = 0; i < n; i++) pk = Math.max(pk, Math.abs(x[i]));
	b.write('RIFF', 0); b.writeUInt32LE(36 + n * 2, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16);
	b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(SR, 24); b.writeUInt32LE(SR * 2, 28);
	b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(n * 2, 40);
	for (i = 0; i < n; i++) b.writeInt16LE(Math.round(x[i] / pk * 28000), 44 + i * 2);
	fs.writeFileSync(file, b);
}

var steps = convert();
wav(OUT + '_sid.wav', renderSID());
wav(OUT + '_ay.wav', renderAY(steps));
fs.writeFileSync(OUT + '_ay.json', JSON.stringify({ rate: D.rate * UP, steps: steps }));
console.log(OUT + ': ' + NF + ' frames, AY set ' + D.rate * UP + ' times a second');
