# tools/cpccheck.py - the CPC's sound (an emulator's WAV) against tools/sidmodel.js's for the same
# mask: the CPC's cut from where its sound starts, then how alike they are second by second
# (spectra, as tools/likeness.py) and the whole waves' correlation once lined up.
# (c) 2026 Cyborg Unicorn Pty Ltd
#   python3 tools/cpccheck.py cpc.wav model.wav [seconds]
import sys, wave, numpy as np
def load(f):
    w = wave.open(f); x = np.frombuffer(w.readframes(w.getnframes()), dtype='<i2').astype(float)
    if w.getnchannels() == 2: x = x[0::2] + x[1::2]
    return x, w.getframerate()
c, r = load(sys.argv[1]); m, r2 = load(sys.argv[2])
secs = float(sys.argv[3]) if len(sys.argv) > 3 else 10
d = np.where(np.abs(np.diff(c)) > 0)[0]; c = c[d[0]:]
d = np.where(np.abs(np.diff(m)) > 0)[0]; m = m[d[0]:]
n = int(min(len(c), len(m), secs * r))
c = c[:n] - c[:n].mean(); m = m[:n] - m[:n].mean()
# line up within 20 ms (the CPC's start is the first change, the model's too)
best = (-2, 0)
for lag in range(-880, 881, 4):
    a = c[max(0, lag):n + min(0, lag)]; b = m[max(0, -lag):n - max(0, lag)]
    k = min(len(a), len(b), r * 3)
    cc = np.corrcoef(a[:k], b[:k])[0, 1]
    if cc > best[0]: best = (cc, lag)
lag = best[1]
a = c[max(0, lag):]; b = m[max(0, -lag):]; k = min(len(a), len(b))
def spec(x, s):
    seg = x[s * r:(s + 1) * r]; X = np.abs(np.fft.rfft(seg * np.hanning(len(seg)))); f = np.fft.rfftfreq(len(seg), 1 / r)
    e = np.geomspace(50, 3900, 41)
    return np.array([np.log10(X[(f >= p) & (f < q)].mean() + 1e-3) for p, q in zip(e[:-1], e[1:])])
sp = [np.corrcoef(spec(a, s), spec(b, s))[0, 1] for s in range(int(k // r))]
print('lined up at %+.1f ms; wave correlation (first 3 s) %.3f; spectra each second: %s; mean %.3f' %
      (lag / r * 1000, best[0], ' '.join('%.2f' % v for v in sp), np.mean(sp)))
