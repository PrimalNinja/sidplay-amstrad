// tools/keys.js - cpcrun.py's --key list for typed text: node tools/keys.js startframe gap "TEXT|" ...
// (| is Return; each argument starts after the previous one)
// (c) 2026 Cyborg Unicorn Pty Ltd
var f = +process.argv[2], gap = +process.argv[3], out = [];
process.argv.slice(4).forEach(function (t) {
	for (var c of t) { out.push(f + ':' + (c == '|' ? 13 : c.toLowerCase().charCodeAt(0))); f += gap; }
});
console.log(out.join(','));
