// tools/mksid.js - a PSID tune made into TUNE.BIN for CPC SID: init, play, load address, length,
// song (words, little-endian), then the tune's bytes. Checks the tune doesn't land on the player.
// (c) 2026 Cyborg Unicorn Pty Ltd
//   node tools/mksid.js tune.sid TUNE.BIN [song]
'use strict';
var fs = require('fs');
var d = fs.readFileSync(process.argv[2]);
if (d.toString('latin1', 0, 4) != 'PSID') throw new Error('mksid: not a PSID file (RSID needs a real C64)');
var off = d.readUInt16BE(6), load = d.readUInt16BE(8), init = d.readUInt16BE(10), play = d.readUInt16BE(12);
var start = d.readUInt16BE(16), data = d.subarray(off);
if (load == 0) { load = data[0] | data[1] << 8; data = data.subarray(2); }
if (play == 0) throw new Error('mksid: the tune sets its own interrupt (play address 0): not handled yet');
var song = +(process.argv[4] || start), end = load + data.length;
// the player's places: the 6502's zero page and stack, the Z80 stack, the tune file as loaded,
// the ASIC code, the player and its tables, the 6510 emulation, the rings and vectors
[[0x0000, 0x0200, 'the zero page and stack'], [0x0E00, 0x1000, 'the Z80 stack'], [0x2000, 0x2000 + 10 + data.length, 'TUNE.BIN itself'],
 [0x3000, 0x3100, 'the ASIC code'], [0x3E00, 0x3F00, 'the level table'], [0x4000, 0xA800, 'the player and its tables'], [0xD000, 0xE000, 'the 6510 emulation'],
 [0xE0FE, 0xED00, 'the DMA rings']].forEach(function (r) {
	if (load < r[1] && end > r[0]) throw new Error('mksid: the tune (&' + load.toString(16) + '-&' + end.toString(16) + ') is on ' + r[2]);
});
var h = Buffer.alloc(10);
h.writeUInt16LE(init, 0); h.writeUInt16LE(play, 2); h.writeUInt16LE(load, 4); h.writeUInt16LE(data.length, 6); h.writeUInt16LE(song, 8);
fs.writeFileSync(process.argv[3], Buffer.concat([h, data]));
console.log('mksid: ' + d.toString('latin1', 0x16, 0x36).replace(/\0+$/, '') + ' - &' + load.toString(16) + '-&' + end.toString(16) +
	', init &' + init.toString(16) + ', play &' + play.toString(16) + ', song ' + song);
