// tools/mksidxlat.js - SIDXLAT.BIN (src/sidxlat.bas) compiled with NTC BASIC (cpcfw) and assembled,
// XTEMPL.BIN made (tools/mkxtbin.js), and a disc: SIDXLAT.BIN, XTEMPL.BIN, CPCSID.BIN, PLAY.BAS
// (src/play.bas: TUNE.BIN played again, other voices), the tunes
// (c) 2026 Cyborg Unicorn Pty Ltd
//   node tools/mksidxlat.js [out.dsk [NAME.SID=file.sid ...]] [--noplay]   (--noplay: no PLAY.BAS, so an
//   emulator's autorun starts SIDXLAT)
//   NTC: the NTC folder (default ../ntc beside this project), SJASMPLUS: the assembler
'use strict';
var fs = require('fs'), cp = require('child_process'), path = require('path');
var ROOT = path.join(__dirname, '..'), B = path.join(ROOT, 'build', 'sx');
var NTC = process.env.NTC || path.join(ROOT, '..', 'ntc'), SJ = process.env.SJASMPLUS || '/home/claude/tools/sjasmplus/sjasmplus';
fs.mkdirSync(B, { recursive: true });
var r = cp.spawnSync('node', [path.join(NTC, 'test', 'cli.js'), path.join(ROOT, 'src', 'sidxlat.bas'), '--platform=cpcfw', '--amsdos=SIDXLAT'], { maxBuffer: 1 << 26 });
var err = r.stderr.toString();
if (/^ERR/m.test(err) || r.status) { console.error(err); process.exit(1); }
if (err.trim()) console.error(err.trim());
fs.writeFileSync(path.join(B, 'sidxlat.asm'), r.stdout);
var out = cp.execSync(SJ + ' --nologo --msg=war --sym=sidxlat.sym sidxlat.asm 2>&1', { cwd: B }).toString();
if (/error/i.test(out)) { console.error(out); process.exit(1); }
console.log('mksidxlat: ' + out.split('\n').filter(function (l) { return /NTC memory: program/.test(l); }).join('').replace(/^> /, ''));
cp.execSync('node tools/mkxtbin.js', { cwd: ROOT, stdio: 'inherit' });
var noplay = process.argv.indexOf('--noplay') > 0, args = process.argv.filter(function (a) { return a != '--noplay'; });
var dsk = args[2];
if (dsk) cp.execSync('node tools/mkdsk.js ' + dsk + ' SIDXLAT.BIN=build/sx/SIDXLAT.BIN XTEMPL.BIN=build/XTEMPL.BIN@4000 CPCSID.BIN=build/CPCSID.BIN@4000,4000 ' + (noplay ? '' : 'PLAY.BAS=src/play.bas@ascii ') +
	args.slice(3).map(function (a) { return a + '@0'; }).join(' '), { cwd: ROOT, stdio: 'inherit' });
