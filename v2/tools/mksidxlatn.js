// tools/mksidxlatn.js - SIDXLATN, the ZX Spectrum Next's translator (src/sidxlatn.bas), compiled with
// NTC BASIC (zxn) and assembled into SIDXLATN.NEX, with the Next's player (NEXTSID.BIN, NEXT=1
// tools/mkrel.js) and its templates (XTEMPLN.BIN, NEXT=1 tools/mkxtbin.js) inside it (Option
// SaveNex); then a folder for the Next's card: SIDXLATN.NEX and the tunes as 8.3 names
// (c) 2026 Cyborg Unicorn Pty Ltd
//   node tools/mksidxlatn.js [folder]   (default build/next/SIDXLATN)
//   NTC: the NTC folder (default ../ntc beside this project), SJASMPLUS: the assembler
'use strict';
var fs = require('fs'), cp = require('child_process'), path = require('path');
var ROOT = path.join(__dirname, '..'), B = path.join(ROOT, 'build', 'sxn');
var NTC = process.env.NTC || path.join(ROOT, '..', 'ntc'), SJ = process.env.SJASMPLUS || '/home/claude/tools/sjasmplus/sjasmplus';
var OUT = process.argv[2] || path.join(ROOT, 'build', 'next', 'SIDXLATN');
fs.mkdirSync(B, { recursive: true }); fs.mkdirSync(OUT, { recursive: true });
var env = Object.assign({}, process.env, { NEXT: '1' });
cp.execSync('node tools/mkrel.js', { cwd: ROOT, env: env, stdio: 'inherit' });
cp.execSync('node tools/mkxtbin.js', { cwd: ROOT, env: env, stdio: 'inherit' });
// the pieces Option SaveNex takes: whole 16K banks
function pad(f, n) { var d = fs.readFileSync(path.join(ROOT, 'build', f)); if (d.length > n) throw new Error(f + ' is over ' + n); fs.writeFileSync(path.join(B, f), Buffer.concat([d, Buffer.alloc(n - d.length)])); }
pad('NEXTSID.BIN', 32768); pad('XTEMPLN.BIN', 16384);
var r = cp.spawnSync('node', [path.join(NTC, 'test', 'cli.js'), path.join(ROOT, 'src', 'sidxlatn.bas'), '--platform=zxn'], { maxBuffer: 1 << 26 });
var err = r.stderr.toString();
if (/^ERR/m.test(err) || r.status) { console.error(err); process.exit(1); }
if (err.trim()) console.error(err.trim());
fs.writeFileSync(path.join(B, 'sidxlatn.asm'), r.stdout);
var out = cp.execSync(SJ + ' --nologo --msg=war --sym=sidxlatn.sym sidxlatn.asm 2>&1', { cwd: B }).toString();
if (/error/i.test(out)) { console.error(out); process.exit(1); }
var nex = out.match(/NTC memory: program[^\n]*/);
fs.copyFileSync(path.join(B, 'NTC.NEX'), path.join(OUT, 'SIDXLATN.NEX'));
// the tunes: 8.3 names for the card
var NAMES = { Commando: 'COMMANDO', Cybernoid: 'CYBERNOI', Cybernoid_II: 'CYBERNO2', Ocean_Loader_5: 'OCEANLD5', Sanxion: 'SANXION', Task_III: 'TASKIII', Warhawk: 'WARHAWK' };
fs.readdirSync(path.join(ROOT, 'assets')).filter(function (f) { return /\.sid$/i.test(f); }).forEach(function (f) {
	var b = f.replace(/\.sid$/i, ''), n = NAMES[b] || b.replace(/[^A-Za-z0-9]/g, '').slice(0, 8).toUpperCase();
	fs.copyFileSync(path.join(ROOT, 'assets', f), path.join(OUT, n + '.SID'));
});
console.log('mksidxlatn: SIDXLATN.NEX ' + fs.statSync(path.join(OUT, 'SIDXLATN.NEX')).size + ' bytes' + (nex ? ' (' + nex[0].replace(/^> /, '') + ')' : '') + ' and the tunes in ' + path.relative(ROOT, OUT));
