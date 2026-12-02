// tools/mkplayer.js - a tune for CPC SID: its 6502 code translated to Z80 (tools/sid2z80.js), where
// the player's parts run chosen round the memory the tune uses (tools/sidmem.py), the order of the
// stub's moves found (nothing moved over what is still to move), and TUNE.BIN made: its header
// (init, play, load, length, song, the places, the moves), the tune, the translation (the map's
// pairs, then the code). CPCSID.BIN is the same for every tune (tools/mkrel.js): the stub moves
// its references to the places in the header. Then a disc with SID.BAS, the menu.
// (c) 2026 Cyborg Unicorn Pty Ltd
//   python3 tools/sidmem.py tune.sid build/tunes/name.json        (the memory it uses)
//   python3 tools/sidprof.py tune.sid build/tunes/name_prof.json  (what runs: the code's entries)
//   node tools/mkplayer.js tune.sid build/tunes/name.json out.dsk [--static]
//   (--static: from init and play only, the tune's memory from its code - as SIDXLAT on the CPC)
// As loaded: CPCSID.BIN at &4000-&9FFF (BASIC), TUNE.BIN at &0200 (the stub, through the firmware).
// For the test tools it also assembles this layout (build/CPCSID.sym: where things are) and checks
// that it is the relocated player.
'use strict';
var fs = require('fs'), cp = require('child_process'), path = require('path');
var ROOT = path.join(__dirname, '..'), B = path.join(ROOT, 'build');
var SJ = process.env.SJASMPLUS || '/home/claude/tools/sjasmplus/sjasmplus';
var stat = process.argv.indexOf('--static') > 0, argv = process.argv.filter(function (a) { return a != '--static'; });
var sidf = argv[2], info = JSON.parse(fs.readFileSync(argv[3])), dsk = argv[4];
var PL = JSON.parse(fs.readFileSync(path.join(B, 'player.json')));
function hex(n, w) { return n.toString(16).toUpperCase().padStart(w || 4, '0'); }

var TB = require('./tunebuild.js');
var tname = path.basename(argv[3], '.json'), tdir = path.dirname(argv[3]);
var r = TB.build(sidf, stat ? {} : { profile: path.join(tdir, tname), pages: info.pages });
var vals = r.vals, order = r.order, xaddr = r.xaddr, pairs = r.pairs, xcodeLen = r.xcodeLen;
fs.writeFileSync(path.join(B, 'TUNE.BIN'), r.tune);

// this layout assembled (for the test tools' symbols) and checked against the relocated player
var generic = fs.readFileSync(path.join(B, 'CPCSID.BIN'));
fs.writeFileSync(path.join(B, 'layout.inc'), '; tools/mkplayer.js: ' + info.name + '\n            define  LAYOUT\n' + PL.places.map(function (p, i) {
	return p[0] + ' '.repeat(12 - p[0].length) + 'equ     #' + vals[i].toString(16);
}).join('\n') + '\n');
fs.mkdirSync(path.join(B, 'lay'), { recursive: true });
cp.execSync(SJ + ' --nologo --msg=err --outprefix=build/lay/ --sym=build/CPCSID_layout.sym src/cpcsid.asm', { cwd: ROOT, stdio: 'inherit' });
fs.writeFileSync(path.join(B, 'layout.inc'), '; (the default layout)\n');
var lay = fs.readFileSync(path.join(B, 'lay', 'CPCSID.BIN')), REL = JSON.parse(fs.readFileSync(path.join(B, 'reloc.json')));
var R = Buffer.from(generic);
REL.forEach(function (g) { var p = PL.places[g[0]], add = (Math.round((vals[g[0]] - p[1]) / p[2]) * g[1]) & 255; g[2].forEach(function (o) { R[o] = (R[o] + add) & 255; }); });
for (var k = 0; k < R.length; k++) if (R[k] != lay[k]) throw new Error('the relocated player differs from this layout assembled, at &' + hex(0x4000 + k));

// the menu
function q(s) { return s.replace(/"/g, "'").slice(0, 38); }
var bas = [
	'5 IF HIMEM<&9FFF THEN PRINT"CPC SID needs memory up to &9FFF:":PRINT"HIMEM is &";HEX$(HIMEM);" (too many ROMs?)":END',
	'10 MODE 1:INK 0,0:INK 1,24:BORDER 0',
	'20 PRINT"CPC SID - 6128 Plus, DMA":PRINT',
	'30 PRINT"' + q(info.name) + '":PRINT"' + q(info.author) + '":PRINT',
	'40 PRINT"Each SID voice can be:"',
	'50 PRINT" L lazy - an AY tone or noise channel"',
	'60 PRINT" S soft - its wave made by DMA"',
	'70 PRINT:m=0:s=' + info.start
];
if (info.songs > 1) bas.push('75 PRINT"Song (1-' + info.songs + ', Return for ' + info.start + ')";:INPUT s$:IF s$<>"" THEN s=VAL(s$):IF s<1 OR s>' + info.songs + ' THEN 75');
bas = bas.concat([
	'80 FOR v=1 TO 3',
	'90 PRINT"Voice";v;"(L/S)? ";',
	'100 a$=UPPER$(INKEY$):IF a$<>"L" AND a$<>"S" THEN 100',
	'110 PRINT a$:IF a$="S" THEN m=m+2^(v-1)',
	'120 NEXT',
	'125 PRINT"Rate: 1) 7812Hz 2) 15625Hz ";:GOSUB 200',
	'130 PRINT:PRINT"Playing - reset to stop"',
	'140 MEMORY &3FFF:LOAD"CPCSID.BIN",&4000',
	'150 POKE &4003,m:POKE &4004,s:POKE &4006,r:CALL &4000',
	'200 a$=INKEY$:IF a$<>"1" AND a$<>"2" THEN 200',
	'210 PRINT a$:r=VAL(a$)-1:IF r=1 AND m<>0 AND m<>1 AND m<>2 AND m<>4 THEN PRINT"(2-3 S at 15625Hz: too slow at 4MHz)"',
	'220 RETURN'
]);
fs.writeFileSync(path.join(B, 'SID.BAS'), bas.join('\r\n') + '\r\n');
if (dsk) cp.execSync('node tools/mkdsk.js ' + dsk + ' SID.BAS=build/SID.BAS@ascii TUNE.BIN=build/TUNE.BIN@200 CPCSID.BIN=build/CPCSID.BIN@4000,4000', { cwd: ROOT, stdio: 'ignore' });
console.log('mkplayer: ' + info.name + ' (' + hex(info.load) + '-' + hex(info.end) + '): ' + xaddr.length + ' instructions -> ' + xcodeLen + ' bytes of Z80, ' + pairs.length + ' map pairs; ' +
	PL.places.map(function (p, i) { return p[0] + ' ' + hex(vals[i]); }).join(', ') + '; moves ' + order.map(function (o) { return hex(o[0]) + '>' + hex(o[1]); }).join(' ') + (dsk ? ' -> ' + dsk : ''));
