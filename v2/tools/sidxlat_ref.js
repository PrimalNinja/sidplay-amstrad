// tools/sidxlat_ref.js - TUNE.BIN made the way SIDXLAT makes it on the CPC (static: no profile, the
// tune's memory from its code), to check SIDXLAT's against byte for byte
// (c) 2026 Cyborg Unicorn Pty Ltd
//   node tools/sidxlat_ref.js tune.sid out.bin [mask] [song] [--next]   (--next: for the Next's player)
'use strict';
var fs = require('fs'), TB = require('./tunebuild.js');
var NX = process.argv.indexOf('--next') > 0, A = process.argv.filter(function (a) { return a != '--next'; });
var r = TB.build(A[2], { mask: A[4] != null ? +A[4] : null, song: A[5] != null ? +A[5] : 0, machine: NX ? 'next' : 'cpc' });
fs.writeFileSync(A[3], r.tune);
console.log('sidxlat_ref: ' + r.sid.name + ': ' + r.xaddr.length + ' instructions, ' + r.xcodeLen + ' bytes of Z80, ' + r.pairs.length + ' pairs, TUNE.BIN ' + r.tune.length + ' bytes; ' +
	r.PL.places.map(function (p, i) { return p[0] + ' ' + TB.hex(r.vals[i]); }).join(', '));
