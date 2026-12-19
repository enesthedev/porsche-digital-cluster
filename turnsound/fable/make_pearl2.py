#!/usr/bin/env python3
"""Refinements of the `pearl` tick + a measurement report. Stdlib only.
Reuses the synth in make_fable_ticks.py; writes only pearl2* files and
preview_pearl_compare.wav. Run: python3 make_pearl2.py
"""
import math, os
from make_fable_ticks import (SR, HERE, VARIANTS, TOCK_PITCH, TOCK_GAIN, synth, pcm,
                              write_wav, preview, fft, read_raw)

P = VARIANTS["pearl"]
REFINED = {
    # softer, cleaner strike: longer contact time, less grit in the force pulse
    "pearl2a": dict(P, contact=0.6, texture=0.1),
    # a touch more body and a longer, two-stage tail: one extra low mode
    "pearl2b": dict(P, ms=50, modes=[(1020, 5, 0.5)] + P["modes"]),
    # more presence for the road: +2 dB and a stronger 2.45 kHz mode
    "pearl2c": dict(P, peak=-12.0, modes=[(1600, 3, 1.0), (2450, 2.2, 1.2), (3700, 1.3, 0.4)]),
}


def analyse(x):
    n, pk = len(x), max(abs(s) for s in x)
    ip = max(range(n), key=lambda i: abs(x[i]))
    w = int(SR * 0.001)                                   # 1 ms peak-hold envelope
    env = [max(abs(s) for s in x[i:i + w]) for i in range(n)]
    def t_below(db):                                      # ms after peak until env stays under db
        th = pk * 10 ** (db / 20)
        last = max(i for i in range(n) if env[i] >= th)
        return (last - ip) * 1000 / SR
    i0 = next(i for i, s in enumerate(x) if abs(s) >= pk * 0.001)
    N = 8192
    X = fft([complex(s) for s in (list(x) + [0.0] * N)[:N]])
    mag = [abs(X[k]) for k in range(N // 2)]
    p = [m * m for m in mag]
    tot = sum(p)
    hz = SR / N
    band = lambda lo, hi: sum(p[int(lo / hz):int(hi / hz)])
    peaks = sorted((k for k in range(2, N // 2 - 2) if mag[k] > mag[k - 1] and mag[k] >= mag[k + 1]
                    and mag[k] > max(mag[max(0, k - 30):k] + mag[k + 1:k + 31])), key=lambda k: -mag[k])[:3]
    e = sum(s * s for s in x)
    return dict(
        peak=20 * math.log10(pk), energy=10 * math.log10(e / SR),
        pres=10 * math.log10(band(1000, 4000) * e / tot / SR),   # 1-4 kHz energy: what survives road noise
        cen=sum(k * hz * mag[k] for k in range(N // 2)) / sum(mag),
        onset=(ip - i0) * 1000 / SR,                              # -60 dB -> peak
        slope=max(abs(x[i] - x[i - 1]) for i in range(1, n)) / pk,  # 1.0 would be a full-scale step
        t20=t_below(-20), t40=t_below(-40),
        peaks=", ".join("%d" % (k * hz) for k in sorted(peaks)),
        bands=" ".join("%2.0f" % (100 * band(a, b) / tot) for a, b in
                       ((0, 150), (150, 500), (500, 1000), (1000, 2000), (2000, 4000), (4000, 10000))),
        hf=100 * band(10000, SR / 2) / tot, first=x[0], last=x[-1], ms=n * 1000 / SR)


if __name__ == "__main__":
    sounds = {"pearl": (read_raw(os.path.join(HERE, "tick_pearl.raw")),
                        read_raw(os.path.join(HERE, "tock_pearl.raw")))}     # the files the owner heard
    for name, v in REFINED.items():
        tick, tock = synth(v), synth(v, TOCK_PITCH, TOCK_GAIN)
        for kind, x in (("tick", tick), ("tock", tock)):
            path = os.path.join(HERE, "%s_%s.raw" % (kind, name))
            open(path, "wb").write(pcm(x))
        write_wav(os.path.join(HERE, "preview_%s.wav" % name), preview(tick, tock))
        sounds[name] = (read_raw(os.path.join(HERE, "tick_%s.raw" % name)),
                        read_raw(os.path.join(HERE, "tock_%s.raw" % name)))
    comp = []
    for name, (tick, tock) in sounds.items():
        comp += preview(tick, tock) + [0.0] * SR
        for kind, x in (("tick", tick), ("tock", tock)):
            a = analyse(x)
            assert a["first"] == 0 and a["last"] == 0 and a["ms"] < 150 and a["peak"] <= -9, name
            print("%s_%s: peak %.1f dBFS, energy %.1f dB, 1-4k energy %.1f dB, centroid %.0f Hz, len %.0f ms\n"
                  "   onset(-60dB->peak) %.2f ms, max step %.2f of peak, decay -20dB %.1f ms / -40dB %.1f ms\n"
                  "   spectral peaks %s Hz | energy %% in <150,150-500,500-1k,1-2k,2-4k,4-10k: %s | >10k %.3f%%\n"
                  "   first/last sample %g/%g"
                  % (kind, name, a["peak"], a["energy"], a["pres"], a["cen"], a["ms"], a["onset"], a["slope"],
                     a["t20"], a["t40"], a["peaks"], a["bands"], a["hf"], a["first"], a["last"]))
    write_wav(os.path.join(HERE, "preview_pearl_compare.wav"), comp[:-SR])
