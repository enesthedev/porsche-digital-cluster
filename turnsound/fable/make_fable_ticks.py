#!/usr/bin/env python3
"""Soft ("naif") turn-signal ticks, synthesized by physical modelling. Stdlib only.

Model: a soft striker (Hann force pulse = contact time) excites a few damped
modes of a small body (two-pole resonators). A longer contact time means a
softer striker: it rounds the attack and starves the high modes, which is what
makes a click gentle instead of clacky. No samples, no sine beeps.

Run:  python3 make_fable_ticks.py     -> writes tick_/tock_/preview_ files next to this script
Output: raw mono s16le 44100 Hz.
"""
import cmath, math, os, random, struct, wave

SR = 44100
HERE = os.path.dirname(os.path.abspath(__file__))
BLINK_HALF = 0.333   # s between lamp edges (~1.5 Hz)
BLINKS = 8
TOCK_PITCH = 0.97    # tock a hair lower than tick, like a relay releasing
TOCK_GAIN = 0.89     # and ~1 dB quieter

# name: length ms, peak dBFS, contact ms, texture (noise in the strike), lowpass Hz,
#       strikes [(time ms, gain)], modes [(Hz, decay tau ms, gain)]
VARIANTS = {
    # felt-tipped tap on a small plastic housing: round, warm, the "default gentle"
    "felt": dict(ms=60, peak=-12.0, contact=1.0, texture=0.0, lp=4000, strikes=[(0, 1)],
                 modes=[(780, 7, 1.0), (1270, 6, 0.9), (1730, 4, 0.7), (2600, 2.5, 0.5)]),
    # small wooden bar tap (free-bar mode ratios 1 : 2.76 : 5.4): a soft "tok"
    "wood": dict(ms=70, peak=-11.0, contact=0.7, texture=0.15, lp=5000, strikes=[(0, 1)],
                 modes=[(980, 8, 1.0), (2705, 3.5, 0.6), (5290, 1.2, 0.25)]),
    # very delicate: tiny, short, watch-like tick. The quiet one.
    "pearl": dict(ms=40, peak=-14.0, contact=0.45, texture=0.25, lp=5500, strikes=[(0, 1)],
                  modes=[(1600, 3, 1.0), (2450, 2.2, 0.7), (3700, 1.3, 0.4)]),
    # A4-B5 reference, softened: relay armature (faint) then contact 7 ms later,
    # heard through the dashboard
    "relay": dict(ms=60, peak=-11.0, contact=0.6, texture=0.2, lp=3200, strikes=[(0, 0.3), (7, 1)],
                  modes=[(900, 5, 1.0), (1450, 4.5, 0.9), (2100, 3, 0.6), (3100, 1.8, 0.35)]),
}


def synth(v, pitch=1.0, gain=1.0, seed=7):
    n = int(SR * v["ms"] / 1000)
    rnd = random.Random(seed)            # fixed seed: every click is identical
    # excitation: one Hann force pulse per strike, optionally slightly gritty
    exc = [0.0] * n
    cn = max(2, int(SR * v["contact"] / 1000))
    for t_ms, g in v["strikes"]:
        s = int(SR * t_ms / 1000)
        for i in range(cn):
            h = 0.5 - 0.5 * math.cos(2 * math.pi * i / (cn - 1))
            exc[s + i] += g * h * (1 + v["texture"] * rnd.uniform(-1, 1))
    # body: sum of two-pole resonators
    out = [0.0] * n
    for f, tau, a in v["modes"]:
        w = 2 * math.pi * f * pitch / SR
        r = math.exp(-1 / (tau / 1000 * SR))
        c1, c2, k = 2 * r * math.cos(w), -r * r, a * math.sin(w)
        y1 = y2 = 0.0
        for i in range(n):
            y = exc[i] + c1 * y1 + c2 * y2
            out[i] += k * y
            y2, y1 = y1, y
    # cabin/dashboard: one-pole lowpass, twice (12 dB/oct)
    al = 1 - math.exp(-2 * math.pi * v["lp"] / SR)
    for _ in range(2):
        z = 0.0
        for i in range(n):
            z += al * (out[i] - z)
            out[i] = z
    # remove DC from the one-sided force pulse (small speaker can't play it anyway)
    z = x1 = 0.0
    R = 1 - 2 * math.pi * 150 / SR
    for i in range(n):
        z = out[i] - x1 + R * z
        x1 = out[i]
        out[i] = z
    # fade the last 8 ms so the file ends at true zero
    fn = int(SR * 0.008)
    for i in range(fn):
        out[n - 1 - i] *= 0.5 - 0.5 * math.cos(math.pi * i / fn)
    pk = max(abs(x) for x in out)
    g = gain * 10 ** (v["peak"] / 20) / pk
    return [x * g for x in out]


def pcm(x):
    return struct.pack("<%dh" % len(x), *(int(round(max(-1, min(1, s)) * 32767)) for s in x))


def write_wav(path, x):
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(pcm(x))


def preview(tick, tock):
    half = int(SR * BLINK_HALF)
    out = [0.0] * (int(SR * 0.2) + 2 * BLINKS * half + int(SR * 0.2))
    for b in range(2 * BLINKS):
        s = int(SR * 0.2) + b * half
        for i, x in enumerate(tock if b % 2 else tick):
            out[s + i] += x
    return out


# --- measurement -----------------------------------------------------------
def fft(a):
    n = len(a)
    if n == 1:
        return a
    e, o = fft(a[0::2]), fft(a[1::2])
    t = [cmath.exp(-2j * math.pi * k / n) * o[k] for k in range(n // 2)]
    return [e[k] + t[k] for k in range(n // 2)] + [e[k] - t[k] for k in range(n // 2)]


def measure(x):
    """peak dBFS, spectral centroid Hz (power-weighted, magnitude-weighted), 10-90% attack ms, length ms"""
    pk = max(abs(s) for s in x)
    N = 8192
    X = fft([complex(s) for s in (list(x) + [0.0] * N)[:N]])
    p = [abs(X[k]) ** 2 for k in range(N // 2)]
    cen = sum(k * SR / N * p[k] for k in range(N // 2)) / sum(p)
    cm = sum(k * SR / N * abs(X[k]) for k in range(N // 2)) / sum(abs(X[k]) for k in range(N // 2))
    i10 = next(i for i, s in enumerate(x) if abs(s) >= 0.1 * pk)
    i90 = next(i for i, s in enumerate(x) if abs(s) >= 0.9 * pk)
    return 20 * math.log10(pk), cen, cm, (i90 - i10) * 1000 / SR, len(x) * 1000 / SR


def read_raw(path):
    b = open(path, "rb").read()
    return [s / 32768 for s in struct.unpack("<%dh" % (len(b) // 2), b)]


if __name__ == "__main__":
    all_prev = []
    print("%-12s %8s %11s %11s %9s %7s" % ("file", "peak dB", "cen(power)", "cen(mag)", "attack ms", "len ms"))
    for name, v in VARIANTS.items():
        tick, tock = synth(v), synth(v, TOCK_PITCH, TOCK_GAIN)
        for kind, x in (("tick", tick), ("tock", tock)):
            path = os.path.join(HERE, "%s_%s.raw" % (kind, name))
            open(path, "wb").write(pcm(x))
            pk, cen, cm, att, ln = measure(read_raw(path))          # measure what was written
            print("%-12s %8.1f %8.0f Hz %8.0f Hz %9.2f %7.0f" % ("%s_%s" % (kind, name), pk, cen, cm, att, ln))
            assert ln < 150 and pk <= -9 and cen < 3000, "out of spec: " + path
            assert os.path.getsize(path) == 2 * len(x) and x[-1] == 0
        p = preview(tick, tock)
        write_wav(os.path.join(HERE, "preview_%s.wav" % name), p)
        all_prev += p + [0.0] * SR
    write_wav(os.path.join(HERE, "preview_all.wav"), all_prev[:-SR])
    for old in ("tick.prev.raw", "tock.prev.raw"):               # reference: the beepy original
        op = os.path.join(HERE, "..", old)
        if os.path.exists(op):
            print("%-12s %8.1f %8.0f Hz %8.0f Hz %9.2f %7.0f   (old)" % ((old[:9],) + measure(read_raw(op))))
