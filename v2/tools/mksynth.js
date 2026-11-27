// tools/mksynth.js - CPC SID's sample loops, unrolled (32 samples, one envelope tick), written as
// build/synth.inc for src/cpcsid.asm. A soft voice is done 32 samples at a time, its phase kept
// in HL, its step in DE; each sample's AY volume written straight into its channel's ring
// (IY + 4n: the LOAD's value byte). B = its level's table page (or, for pulse, the high volume).
// (c) 2026 Cyborg Unicorn Pty Ltd
//   node tools/mksynth.js build/synth.inc
'use strict';
var fs = require('fs'), o = ['; build/synth.inc - made by tools/mksynth.js: 32 samples each, unrolled', ''];
function rout(name, comment, each) {
	o.push('; ' + comment, name + ':');
	for (var n = 0; n < 32; n++) each(n);
	o.push('            ret', '');
}
rout('vs_pulse', 'pulse: the phase\'s top byte against the width (C): the high volume (B) or 0 (12 us a sample)', function (n) {
	o.push('            add     hl, de', '            ld      a, h', '            cp      c', '            sbc     a, a', '            and     b', '            ld      (iy+' + 4 * n + '), a');
});
rout('vs_saw', 'saw: the top byte through the level\'s table (11 us)', function (n) {
	o.push('            add     hl, de', '            ld      c, h', '            ld      a, (bc)', '            ld      (iy+' + 4 * n + '), a');
});
rout('vs_tri', 'triangle: the top byte doubled and folded on the way down, through the table (about 15 us)', function (n) {
	o.push('            add     hl, de', '            ld      a, h', '            add     a, a', '            jr      nc, $ + 3', '            cpl',
		'            ld      c, a', '            ld      a, (bc)', '            ld      (iy+' + 4 * n + '), a');
});
rout('vs_noise', 'noise: HL the noise position, DE its step; B the noise page, IXL it kept, IXH the level\'s page (about 20 us)', function (n) {
	o.push('            add     hl, de', '            jr      nc, $ + 12', '            ld      a, ixl', '            inc     a', '            and     7', '            or      NOISEPAGE', '            ld      ixl, a', '            ld      b, a',
		'            ld      c, h', '            ld      a, (bc)', '            ld      c, a', '            ld      b, ixh', '            ld      a, (bc)', '            ld      (iy+' + 4 * n + '), a', '            ld      b, ixl');
});
// the combined waves: the parts ANDed (a pulse part all or nothing), the width in IXL
var tri = ['            add     a, a', '            jr      nc, $ + 3', '            cpl'];
rout('vs_sawtri', 'saw AND triangle (about 18 us)', function (n) {
	o.push.apply(o, ['            add     hl, de', '            ld      a, h'].concat(tri, ['            and     h', '            ld      c, a', '            ld      a, (bc)', '            ld      (iy+' + 4 * n + '), a']));
});
rout('vs_ptri', 'pulse AND triangle (about 23 us)', function (n) {
	o.push.apply(o, ['            add     hl, de', '            ld      a, h', '            cp      ixl', '            sbc     a, a', '            ld      c, a', '            ld      a, h'].concat(tri, ['            and     c', '            ld      c, a', '            ld      a, (bc)', '            ld      (iy+' + 4 * n + '), a']));
});
rout('vs_psaw', 'pulse AND saw (about 16 us)', function (n) {
	o.push('            add     hl, de', '            ld      a, h', '            cp      ixl', '            sbc     a, a', '            and     h', '            ld      c, a', '            ld      a, (bc)', '            ld      (iy+' + 4 * n + '), a');
});
rout('vs_psawtri', 'pulse AND saw AND triangle (about 24 us)', function (n) {
	o.push.apply(o, ['            add     hl, de', '            ld      a, h', '            cp      ixl', '            sbc     a, a', '            and     h', '            ld      c, a', '            ld      a, h'].concat(tri, ['            and     c', '            ld      c, a', '            ld      a, (bc)', '            ld      (iy+' + 4 * n + '), a']));
});
rout('vz_zero', 'silence: A (0) into each entry', function (n) { o.push('            ld      (iy+' + 4 * n + '), a'); });
fs.writeFileSync(process.argv[2] || 'build/synth.inc', o.join('\n') + '\n');
console.log('mksynth: ' + (process.argv[2] || 'build/synth.inc'));
