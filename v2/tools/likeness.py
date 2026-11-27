# tools/likeness.py - how alike two renders of a tune sound, second by second: the correlation of
# their spectra (log, 50 Hz-3.9 kHz bands, each second). 1 = the same spectrum.
# (c) 2026 Cyborg Unicorn Pty Ltd
#   python3 tools/likeness.py reference.wav other.wav [other.wav ...]
import sys, wave, numpy as np
def load(f):
    w = wave.open(f); x = np.frombuffer(w.readframes(w.getnframes()), dtype='<i2').astype(float)
    return x, w.getframerate()
def spec(x, r, sec):
    s = x[sec * r:(sec + 1) * r]
    X = np.abs(np.fft.rfft(s * np.hanning(len(s)))); f = np.fft.rfftfreq(len(s), 1 / r)
    edges = np.geomspace(50, 3900, 41)
    return np.array([np.log10(X[(f >= a) & (f < b)].mean() + 1e-3) for a, b in zip(edges[:-1], edges[1:])])
ref, r = load(sys.argv[1])
for other in sys.argv[2:]:
    x, r2 = load(other)
    n = min(len(ref), len(x)) // r
    c = [np.corrcoef(spec(ref, r, s), spec(x, r2, s))[0, 1] for s in range(n) if ref[s * r:(s + 1) * r].std() > 100]
    print('%-34s %.3f (%d seconds)' % (other, np.mean(c), len(c)))
