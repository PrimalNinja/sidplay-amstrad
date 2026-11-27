// tools/mksidxlat.js - SIDXLAT.BIN (src/sidxlat.bas) and SIDXLAT2.BIN (src/sidxlat2.bas) compiled with
// NTC BASIC (cpcfw) and assembled,
// XTEMPL.BIN made (tools/mkxtbin.js), and a disc: SIDXLAT.BIN, SIDXLAT2.BIN, SIDXLAT2.BAS, XTEMPL.BIN,
// CPCSID.BIN, PLAY.BAS
// (src/play.bas: TUNE.BIN played again, other voices), the tunes
// (c) 2026 Cyborg Unicorn Pty Ltd
//   node tools/mksidxlat.js [out.dsk [NAME.SID=file.sid ...]] [--noplay]   (--noplay: no PLAY.BAS, so an
//   emulator's autorun starts SIDXLAT2.BAS); --only1: SIDXLAT only (no BASIC at all,
//   so it starts SIDXLAT); --only2: SIDXLAT2 only
//   NTC: the NTC folder (default ../ntc beside this project), SJASMPLUS: the assembler
'use strict';
var fs = require('fs'), cp = require('child_process'), path = require('path');
var ROOT = path.join(__dirname, '..'), B = path.join(ROOT, 'build', 'sx');
var NTC = process.env.NTC || path.join(ROOT, '..', 'ntc'), SJ = process.env.SJASMPLUS || '/home/claude/tools/sjasmplus/sjasmplus';
fs.mkdirSync(B, { recursive: true });
// SIDXLAT (src/sidxlat.bas: all of it in NTC, RUN"SIDXLAT) and SIDXLAT2 (src/sidxlat2.bas, CALLed
// from SIDXLAT2.BAS - src/sidxlat2_loader.bas - which does the asking in Locomotive BASIC)
['sidxlat', 'sidxlat2'].forEach(function (n) {
	var N = n.toUpperCase(), r = cp.spawnSync('node', [path.join(NTC, 'test', 'cli.js'), path.join(ROOT, 'src', n + '.bas'), '--platform=cpcfw', '--amsdos=' + N], { maxBuffer: 1 << 26 });
	var err = r.stderr.toString();
	if (/^ERR/m.test(err) || r.status) { console.error(err); process.exit(1); }
	if (err.trim()) console.error(err.trim());
	fs.writeFileSync(path.join(B, n + '.asm'), r.stdout);
	var out = cp.execSync(SJ + ' --nologo --msg=war --sym=' + n + '.sym ' + n + '.asm 2>&1', { cwd: B }).toString();
	if (/error/i.test(out)) { console.error(out); process.exit(1); }
	console.log('mksidxlat: ' + N + ': ' + out.split('\n').filter(function (l) { return /NTC memory: program/.test(l); }).join('').replace(/^> /, ''));
});
cp.execSync('node tools/mkxtbin.js', { cwd: ROOT, stdio: 'inherit' });
var noplay = process.argv.indexOf('--noplay') > 0, only1 = process.argv.indexOf('--only1') > 0, only2 = process.argv.indexOf('--only2') > 0;
var args = process.argv.filter(function (a) { return !/^--(noplay|only1|only2)$/.test(a); });
var dsk = args[2];
if (dsk) cp.execSync('node tools/mkdsk.js ' + dsk + ' ' + (only2 ? '' : 'SIDXLAT.BIN=build/sx/SIDXLAT.BIN ') + (only1 ? '' : 'SIDXLAT2.BIN=build/sx/SIDXLAT2.BIN@1000 SIDXLAT2.BAS=src/sidxlat2_loader.bas@ascii ') + 'XTEMPL.BIN=build/XTEMPL.BIN@4000 CPCSID.BIN=build/CPCSID.BIN@4000,4000 ' + (noplay ? '' : 'PLAY.BAS=src/play.bas@ascii ') +
	args.slice(3).map(function (a) { return a + '@0'; }).join(' '), { cwd: ROOT, stdio: 'inherit' });
