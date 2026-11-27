// tools/xbuild.js - a tune translated for the PC test (tools/xtest.py): its code found (init, play
// and the addresses tools/sidprof.py saw run), the map and the code placed in free memory, the
// run time assembled (tools/xharness.asm), the code emitted (tools/sid2z80.js)
// (c) 2026 Cyborg Unicorn Pty Ltd
//   node tools/xbuild.js tune.sid build/tunes/name.json [build/tunes/name_prof.json] -> build/xt/name.*
'use strict';
var fs = require('fs'), cp = require('child_process'), path = require('path');
var X = require('./sid2z80.js');
var ROOT = path.join(__dirname, '..'), SJ = process.env.SJASMPLUS || '/home/claude/tools/sjasmplus/sjasmplus';
var S = X.loadSid(process.argv[2]), info = JSON.parse(fs.readFileSync(process.argv[3]));
var prof = process.argv[4] && fs.existsSync(process.argv[4]) ? JSON.parse(fs.readFileSync(process.argv[4])) : [];
var name = path.basename(process.argv[3], '.json');
var wrf = process.argv[4] ? process.argv[4].replace('.json', '_wr.json') : '';
var ins = X.walk(S.mem, [S.init, S.play].concat(prof), S.load, S.end, wrf && fs.existsSync(wrf) ? JSON.parse(fs.readFileSync(wrf)) : null);
var addrs = Object.keys(ins).map(Number).sort(function (a, b) { return a - b; });
var mapLo = addrs[0] >> 8, mapPages = (addrs[addrs.length - 1] >> 8) - mapLo + 1;
// free pages: not the tune's, not the zero page / stack, not the emulation (D0-DF), not the driver
var used = new Array(256).fill(0);
[0, 1, 0x0E].forEach(function (p) { used[p] = 1; }); for (var p = 0xD0; p < 0xE0; p++) used[p] = 1;
info.pages.forEach(function (p) { used[p] = 1; });
function place(n, align) { for (var q = 2; q + n <= 256; q++) if (q % (align || 1) == 0) { var ok = true; for (var k = q; k < q + n; k++) if (used[k]) ok = false; if (ok) { for (k = q; k < q + n; k++) used[k] = 1; return q; } } throw new Error('no room: ' + n + ' pages'); }
var rtPg = place(1), mapPg = place(4), codePg;
fs.mkdirSync(path.join(ROOT, 'build/xt'), { recursive: true });
fs.writeFileSync(path.join(ROOT, 'build/xh_layout.inc'), 'XRT_ORG equ #' + (rtPg * 256).toString(16) + '\nXMAP_H equ #' + mapPg.toString(16) + '\n');
cp.execSync(SJ + ' --nologo --msg=err --outprefix=build/ --sym=build/xt/' + name + '_h.sym tools/xharness.asm', { cwd: ROOT, stdio: 'inherit' });
fs.copyFileSync(path.join(ROOT, 'build/xh_lo.bin'), path.join(ROOT, 'build/xt/' + name + '_hlo.bin')); fs.copyFileSync(path.join(ROOT, 'build/xh_hi.bin'), path.join(ROOT, 'build/xt/' + name + '_hhi.bin'));
var sym = {};
fs.readFileSync(path.join(ROOT, 'build/xt/' + name + '_h.sym'), 'latin1').split('\n').forEach(function (l) { var m = /^(\w+): EQU 0x([0-9A-F]+)/.exec(l); if (m) sym[m[1]] = parseInt(m[2], 16); });
if (sym.xrt_end > (rtPg + 1) * 256) throw new Error('the run time is more than a page');
var rt = { x_sidw: sym.x_sidw, x_rts: sym.x_rts, x_jmpde: sym.x_jmpde, x_emul: sym.x_emul };
var o = X.emit(S.mem, ins, 0, rt);                  // (its size, then placed)
codePg = place(Math.ceil(o.code.length / 256));
o = X.emit(S.mem, ins, codePg * 256, rt);
fs.writeFileSync(path.join(ROOT, 'build/xt/' + name + '_code.bin'), o.code);
var inv = {}; Object.keys(o.at).forEach(function (a) { inv[o.at[a]] = +a; });
fs.writeFileSync(path.join(ROOT, 'build/xt/' + name + '_at.json'), JSON.stringify(inv));
var dynf = process.argv[4] ? process.argv[4].replace('.json', '_dyn.json') : '';
var targets = X.mapTargets(ins, [S.init, S.play].concat(dynf && fs.existsSync(dynf) ? JSON.parse(fs.readFileSync(dynf)) : []), S.mem);
fs.writeFileSync(path.join(ROOT, 'build/xt/' + name + '_map.bin'), X.hashMap(targets.map(function (a) { return [a, o.at[a]]; })));
fs.writeFileSync(path.join(ROOT, 'build/xt/' + name + '.json'), JSON.stringify({ load: S.load, init: S.init, play: S.play, songs: S.songs, start: S.start,
	rt: rtPg * 256, code: codePg * 256, map: mapPg * 256, mapLo: mapLo, drv_init: sym.drv_init, drv_exec: sym.drv_exec, drv_init_end: sym.drv_init_end, drv_exec_end: sym.drv_exec_end, x_emul: sym.x_emul, main_loop: sym.main_loop, st: o.st }));
console.log('xbuild ' + name + ': ' + o.st.ins + ' instructions (' + o.st.live + ' with live operands, ' + o.st.guard + ' guarded), ' + o.st.stubs + ' stubs to the emulation, ' + o.code.length + ' bytes of Z80 at &' + (codePg * 256).toString(16) + ', map of ' + targets.length + ' at &' + (mapPg * 256).toString(16));
