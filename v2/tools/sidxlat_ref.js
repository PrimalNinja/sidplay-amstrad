// tools/sidxlat_ref.js - TUNE.BIN made the way SIDXLAT makes it on the CPC (static: no profile, the
// tune's memory from its code), to check SIDXLAT's against byte for byte
// (c) 2026 Cyborg Unicorn Pty Ltd
//   node tools/sidxlat_ref.js tune.sid out.bin [mask] [song]
'use strict';
var fs = require('fs'), TB = require('./tunebuild.js');
var r = TB.build(process.argv[2], { mask: process.argv[4] != null ? +process.argv[4] : null, song: process.argv[5] != null ? +process.argv[5] : 0 });
fs.writeFileSync(process.argv[3], r.tune);
console.log('sidxlat_ref: ' + r.sid.name + ': ' + r.xaddr.length + ' instructions, ' + r.xcodeLen + ' bytes of Z80, ' + r.pairs.length + ' pairs, TUNE.BIN ' + r.tune.length + ' bytes; ' +
	r.PL.places.map(function (p, i) { return p[0] + ' ' + TB.hex(r.vals[i]); }).join(', '));
