// tools/sidrender.js - a C64 SID (6581) rendered on the PC from a tune's writes (tools/sidtrace.py):
// each write applied on its cycle, then for each output sample
//   - three oscillators: 24-bit phases stepped by the frequency x the cycles a sample (985248 Hz
//     PAL clock); saw, triangle (with ring modulation), pulse, noise (the 23-bit LFSR clocked as
//     the phase's bit 19 rises); combined waves ANDed; hard sync; the test bit
//   - the envelopes as the SID counts them: rate periods in cycles, the exponential steps of decay
//     and release, sustain levels x 17
//   - the 6581's state-variable filter (low, band, high pass, resonance) on the voices routed to
//     it, 2x oversampled; voice 3 off; the master volume over the voices and a DC level, so writes
//     to $D418 alone make sound (digis)
//   - a high pass at the output (as the C64's audio stage), 16-bit WAV
// (c) 2026 Cyborg Unicorn Pty Ltd
//   node tools/sidrender.js trace.bin out.wav [--rate=44100] [--fade=seconds]
'use strict';
var fs = require('fs');
var a = process.argv.slice(2), opt = {};
a.filter(function (x) { return /^--/.test(x); }).forEach(function (x) { var m = /^--(\w+)=?(.*)$/.exec(x); opt[m[1]] = m[2] === '' ? true : m[2]; });
a = a.filter(function (x) { return !/^--/.test(x); });
var T = fs.readFileSync(a[0]), FS = +(opt.rate || 44100), CLK = 985248, FRAME = 19656, CPS = CLK / FS;
var RATE = [9, 32, 63, 95, 149, 220, 267, 313, 392, 977, 1954, 3126, 3907, 11720, 19532, 31251];

function Voice() {
	this.acc = 0; this.freq = 0; this.pw = 0; this.ctrl = 0; this.ad = 0; this.sr = 0;
	this.lfsr = 0x7FFFF8; this.env = 0; this.state = 3; this.rc = 0; this.ec = 0; this.wrapped = false;
}
var V = [new Voice(), new Voice(), new Voice()], fc = 0, resfilt = 0, modevol = 0;
// the filter's state
var lp = 0, bp = 0, hpOut = 0, dcx = 0, dcy = 0;
function cutoffHz(f) {                  // the 6581's cutoff (approximately its curve): flat low, rising steeply
	var x = f / 2047;
	return 220 + 14000 * Math.pow(Math.max(0, x - 0.08) / 0.92, 1.9);
}
function expDiv(e) { return e > 93 ? 1 : e > 54 ? 2 : e > 26 ? 4 : e > 14 ? 8 : e > 6 ? 16 : 30; }

function write(r, v) {
	if (r < 21) {
		var n = (r / 7) | 0, o = V[n], k = r % 7;
		if (k == 0) o.freq = (o.freq & 0xFF00) | v;
		else if (k == 1) o.freq = (o.freq & 0xFF) | (v << 8);
		else if (k == 2) o.pw = (o.pw & 0xF00) | v;
		else if (k == 3) o.pw = (o.pw & 0xFF) | ((v & 15) << 8);
		else if (k == 4) {
			if ((v & 1) && !(o.ctrl & 1)) { o.state = 0; o.ec = 0; }           // gate on: attack
			if (!(v & 1) && (o.ctrl & 1)) { o.state = 3; o.ec = 0; }           // gate off: release
			if (v & 8) { o.acc = 0; o.lfsr = 0x7FFFF8; }                       // test
			o.ctrl = v;
		}
		else if (k == 5) o.ad = v;
		else o.sr = v;
	}
	else if (r == 21) fc = (fc & 0x7F8) | (v & 7);
	else if (r == 22) fc = (fc & 7) | (v << 3);
	else if (r == 23) resfilt = v;
	else if (r == 24) modevol = v;
}

function envStep(o, cyc) {
	// the envelope over cyc cycles
	var per;
	if (o.state == 0) per = RATE[o.ad >> 4];
	else if (o.state == 1) per = RATE[o.ad & 15] * expDiv(o.env);
	else if (o.state == 2) return;
	else per = RATE[o.sr & 15] * expDiv(o.env);
	o.ec += cyc;
	while (o.ec >= per) {
		o.ec -= per;
		if (o.state == 0) { if (++o.env >= 255) { o.env = 255; o.state = 1; } }
		else if (o.state == 1) { var s = (o.sr >> 4) * 17; if (o.env > s) o.env--; if (o.env <= s) { o.env = s; o.state = 2; return; } per = RATE[o.ad & 15] * expDiv(o.env); }
		else { if (o.env > 0) o.env--; per = RATE[o.sr & 15] * expDiv(o.env); }
	}
}

function noiseOut(l) {
	return ((l >> 20 & 1) << 11) | ((l >> 18 & 1) << 10) | ((l >> 14 & 1) << 9) | ((l >> 11 & 1) << 8) |
		((l >> 9 & 1) << 7) | ((l >> 5 & 1) << 6) | ((l >> 2 & 1) << 5) | ((l & 1) << 4);
}

function sample(cyc) {
	// one output sample, cyc cycles long
	var i, o, src, out = [0, 0, 0];
	for (i = 0; i < 3; i++) {
		o = V[i];
		if (o.ctrl & 8) { o.wrapped = false; continue; }
		var d = o.freq * cyc, old = o.acc, nw = old + d;
		o.wrapped = nw >= 0x1000000;
		// noise: clocked each time bit 19 rises
		var clocks = Math.floor((nw + 0x80000) / 0x100000) - Math.floor((old + 0x80000) / 0x100000);
		for (var c = 0; c < clocks && c < 64; c++) { var b = ((o.lfsr >> 22) ^ (o.lfsr >> 17)) & 1; o.lfsr = ((o.lfsr << 1) | b) & 0x7FFFFF; }
		o.acc = nw % 0x1000000;
	}
	for (i = 0; i < 3; i++) {                   // hard sync: the voice before wrapped
		o = V[i]; src = V[(i + 2) % 3];
		if ((o.ctrl & 2) && src.wrapped) o.acc = (o.freq * cyc * 0.5) % 0x1000000;
	}
	for (i = 0; i < 3; i++) {
		o = V[i]; src = V[(i + 2) % 3];
		envStep(o, cyc);
		var w = o.ctrl >> 4, wav = 0xFFF, any = false;
		if (w & 1) {                            // triangle (ring: the voice before's top bit)
			var msb = (o.acc >> 23) & 1; if (o.ctrl & 4) msb ^= (src.acc >> 23) & 1;
			wav &= ((msb ? ~o.acc : o.acc) >> 11) & 0xFFF; any = true;
		}
		if (w & 2) { wav &= o.acc >> 12; any = true; }
		if (w & 4) { wav &= ((o.acc >> 12) >= o.pw || (o.ctrl & 8)) ? 0xFFF : 0; any = true; }
		if (w & 8) { wav &= noiseOut(o.lfsr); any = true; }
		if (!any) wav = 0x800;
		out[i] = (wav - 0x800) / 2048 * (o.env / 255);
	}
	// the mix: the filtered voices, the others, voice 3 off, the volume over them and a DC level
	var fin = 0, dir = 0;
	for (i = 0; i < 3; i++) {
		if (resfilt & (1 << i)) fin += out[i];
		else if (!(i == 2 && (modevol & 0x80))) dir += out[i];
	}
	var f = cutoffHz(fc), q = 0.707 + (resfilt >> 4) / 15 * 1.6, w0 = 2 * Math.sin(Math.PI * f / (FS * 2)), fo = 0;
	for (var s = 0; s < 2; s++) {           // (2x oversampled)
		var hp = fin - lp - bp / q;
		bp += w0 * hp; lp += w0 * bp; hpOut = hp;
	}
	if (modevol & 0x10) fo += lp;
	if (modevol & 0x20) fo += bp;
	if (modevol & 0x40) fo += hpOut;
	var mix = (dir + fo + 0.35) * (modevol & 15) / 15 * 0.33;
	// the output's high pass (the C64's coupling, about 16 Hz)
	var y = mix - dcx + 0.9977 * dcy; dcx = mix; dcy = y;
	return y;
}

// the frames: each write on its cycle
var p = 0, tcyc = 0, frac = 0, outS = [];
function frameWrites() {
	var w = [];
	while (p + 4 <= T.length) {
		var c = T.readUInt16LE(p), r = T[p + 2], v = T[p + 3]; p += 4;
		if (c == 0xFFFF && r == 0xFF) break;
		w.push([c, r, v]);
	}
	return w;
}
frameWrites().forEach(function (x) { write(x[1], x[2]); });            // init's
while (p < T.length) {
	var w = frameWrites(), k = 0, t = 0;
	while (t < FRAME) {
		while (k < w.length && w[k][0] <= t) { write(w[k][1], w[k][2]); k++; }
		var c = Math.floor(CPS + frac); frac = CPS + frac - c;
		outS.push(sample(c)); t += c;
	}
	while (k < w.length) { write(w[k][1], w[k][2]); k++; }
}
// a fade at the end
var fade = +(opt.fade || 0) * FS;
for (var i = 0; i < fade && i < outS.length; i++) outS[outS.length - 1 - i] *= i / fade;
var peak = 0; outS.forEach(function (x) { peak = Math.max(peak, Math.abs(x)); });
var g = peak > 0 ? 0.95 / peak : 1, buf = Buffer.alloc(44 + outS.length * 2);
buf.write('RIFF', 0); buf.writeUInt32LE(36 + outS.length * 2, 4); buf.write('WAVEfmt ', 8); buf.writeUInt32LE(16, 16);
buf.writeUInt16LE(1, 20); buf.writeUInt16LE(1, 22); buf.writeUInt32LE(FS, 24); buf.writeUInt32LE(FS * 2, 28); buf.writeUInt16LE(2, 32); buf.writeUInt16LE(16, 34);
buf.write('data', 36); buf.writeUInt32LE(outS.length * 2, 40);
outS.forEach(function (x, i) { buf.writeInt16LE(Math.round(Math.max(-1, Math.min(1, x * g)) * 32767), 44 + i * 2); });
fs.writeFileSync(a[1], buf);
console.log('sidrender: ' + a[1] + ': ' + (outS.length / FS).toFixed(1) + ' s at ' + FS + ' Hz (peak gain ' + g.toFixed(2) + ')');
