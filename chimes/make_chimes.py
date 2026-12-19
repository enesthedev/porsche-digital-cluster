#!/usr/bin/env python3
"""Synthesize original, warm instrument-cluster chimes (stdlib only).

Run: python3 -I make_chimes.py   -> writes NS01..NS07.wav and turn.wav next to this file.
Everything tweakable lives in the PARAMETERS block.
"""
import array, math, os, random, wave

# ============================ PARAMETERS ============================
SR = 44100
PEAK_DBFS = -1.0          # final peak level
DRIVE = 1.6               # tanh soft-clip drive for chimes (higher = louder RMS, more density)
TICK_DRIVE = 1.6          # same for ticks / turn signal
FADE_S = 0.005            # fade in/out

# Bell voice: (frequency ratio, relative amplitude, decay-time multiplier).
# Slightly inharmonic upper partials give the "shimmer"; higher partials die faster.
BELL_PARTIALS = [
    (1.000, 1.00, 1.00),
    (2.004, 0.42, 0.55),
    (3.011, 0.20, 0.35),
    (4.170, 0.08, 0.22),
]
DETUNE_HZ = 1.2           # second voice detune -> slow, gentle beating (chorus)
ATTACK_S = 0.006          # soft mallet attack
FM_INDEX = 0.35           # tiny FM on the fundamental for a rounder, glassy bell
FM_RATIO = 1.0

# Each sound: duration (s) and notes = (start s, freq Hz, decay tau s, gain)
SOUNDS = {
    # Critical: descending warm 3-note bell (E6 - C#6 - A5), last note rings out
    "NS01": dict(dur=2.06, notes=[(0.00, 1318.5, 0.32, 1.0),
                                  (0.30, 1108.7, 0.34, 1.0),
                                  (0.60, 880.0, 0.55, 1.0)]),
    # Info gong: rising fourth-ish two-tone (A5 -> E6)
    "NS02": dict(dur=0.83, notes=[(0.00, 880.0, 0.16, 1.0),
                                  (0.18, 1318.5, 0.22, 1.0)]),
    # Warning gong: falling two-tone (G6 -> D6), a touch brighter
    "NS03": dict(dur=0.88, notes=[(0.00, 1568.0, 0.16, 1.0),
                                  (0.19, 1174.7, 0.24, 1.0)]),
    # Attention: double ping on the same pitch (D6, D6)
    "NS04": dict(dur=1.09, notes=[(0.00, 1174.7, 0.10, 0.9),
                                  (0.16, 1174.7, 0.30, 1.0)]),
    # Attention: quick ascending arpeggio (B5 - D#6 - F#6)
    "NS05": dict(dur=1.07, notes=[(0.00, 987.8, 0.12, 0.9),
                                  (0.11, 1244.5, 0.12, 0.9),
                                  (0.22, 1480.0, 0.28, 1.0)]),
}

# Soft ticks: (duration s, [(freq Hz, amp)], decay tau s, noise amount)
TICKS = {
    "NS06": dict(dur=0.14, at=0.004, partials=[(2100, 1.0), (3350, 0.35)], tau=0.018, noise=0.10),
    "NS07": dict(dur=0.13, at=0.004, partials=[(1650, 1.0), (2700, 0.35)], tau=0.016, noise=0.10),
}

# Turn signal (stereo): woody relay "tick" then lower "tock"; timing follows the original file
TURN = dict(dur=1.08,
            tick=dict(at=0.090, partials=[(1900, 1.0), (3150, 0.45), (4700, 0.12)], tau=0.011, noise=0.18),
            tock=dict(at=0.455, partials=[(1350, 1.0), (2250, 0.45), (3600, 0.12)], tau=0.013, noise=0.15),
            width=0.08)   # small L/R difference so it is not dead-mono
# ====================================================================


def silence(dur):
    return [0.0] * int(round(dur * SR))


def bell(buf, start, freq, tau, gain):
    i0 = int(start * SR)
    n = min(len(buf) - i0, int(tau * 9 * SR))
    for k, ratio_amp in enumerate(BELL_PARTIALS):
        ratio, amp, tmul = ratio_amp
        t_tau = tau * tmul
        for voice, df in ((0, 0.0), (1, DETUNE_HZ)):
            f = freq * ratio + df * ratio
            w = 2 * math.pi * f / SR
            wm = 2 * math.pi * freq * FM_RATIO / SR
            idx = FM_INDEX if k == 0 else 0.0
            a = gain * amp * 0.5
            for i in range(n):
                t = i / SR
                env = math.exp(-t / t_tau)
                if t < ATTACK_S:
                    env *= 0.5 - 0.5 * math.cos(math.pi * t / ATTACK_S)
                buf[i0 + i] += a * env * math.sin(w * i + idx * env * math.sin(wm * i))


def tick(buf, at, partials, tau, noise, seed=1):
    rnd = random.Random(seed)
    i0 = int(at * SR)
    n = min(len(buf) - i0, int(tau * 10 * SR))
    lp = 0.0
    prev = 0.0
    for i in range(n):
        t = i / SR
        env = math.exp(-t / tau) * (1 - math.exp(-t / 0.0006))  # ~0.6 ms soft onset, no hard click
        s = sum(a * math.sin(2 * math.pi * f * t) for f, a in partials)
        # band-limited noise "wood" transient: one-pole LP then HP (difference)
        lp += 0.35 * (rnd.uniform(-1, 1) - lp)
        hp = lp - prev
        prev = lp
        s += noise * 6 * hp * math.exp(-t / (tau * 0.4))
        buf[i0 + i] += env * s


def highpass(x, fc=300.0):
    a = math.exp(-2 * math.pi * fc / SR)
    y, px, py = [], 0.0, 0.0
    for v in x:
        py = a * (py + v - px)
        px = v
        y.append(py)
    return y


def finish(chans, drive):
    """High-pass, soft-clip, 5 ms fades, peak-normalize. Channels share one gain (keeps stereo balance)."""
    chans = [highpass(c) for c in chans]
    pk = max(abs(v) for c in chans for v in c) or 1.0
    chans = [[math.tanh(drive * v / pk) for v in c] for c in chans]  # gentle soft-clip -> louder RMS
    nf = int(FADE_S * SR)
    for c in chans:
        for i in range(nf):
            g = i / nf
            c[i] *= g
            c[-1 - i] *= g
    pk = max(abs(v) for c in chans for v in c) or 1.0
    g = 10 ** (PEAK_DBFS / 20) / pk
    return [[v * g for v in c] for c in chans]


def write(path, chans):
    data = array.array("h")
    for frame in zip(*chans):
        data.extend(int(round(v * 32767)) for v in frame)
    with wave.open(path, "wb") as w:
        w.setnchannels(len(chans))
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())


def stats(chans):
    flat = [v for c in chans for v in c]
    pk = max(abs(v) for v in flat)
    rms = math.sqrt(sum(v * v for v in flat) / len(flat))
    return 20 * math.log10(pk), 20 * math.log10(rms)


def main():
    out = os.path.dirname(os.path.abspath(__file__))
    results = {}
    for name, s in SOUNDS.items():
        buf = silence(s["dur"])
        for start, f, tau, g in s["notes"]:
            bell(buf, start, f, tau, g)
        results[name] = finish([buf], DRIVE)
    for name, s in TICKS.items():
        buf = silence(s["dur"])
        tick(buf, s["at"], s["partials"], s["tau"], s["noise"])
        results[name] = finish([buf], TICK_DRIVE)
    L, R = silence(TURN["dur"]), silence(TURN["dur"])
    for side, buf, seed in (("L", L, 1), ("R", R, 2)):
        for ev, pan in (("tick", 1 + TURN["width"]), ("tock", 1 - TURN["width"])):
            e = TURN[ev]
            p = pan if side == "L" else 2 - pan
            tmp = silence(TURN["dur"])
            tick(tmp, e["at"], e["partials"], e["tau"], e["noise"], seed)
            for i, v in enumerate(tmp):
                buf[i] += p * v
    results["turn"] = finish([L, R], TICK_DRIVE)
    for name, chans in results.items():
        write(os.path.join(out, name + ".wav"), chans)
        pk, rms = stats(chans)
        print(f"{name}.wav  ch={len(chans)}  dur={len(chans[0]) / SR:.3f}s  peak={pk:.1f} dBFS  rms={rms:.1f} dBFS")
        assert pk <= PEAK_DBFS + 0.05, name


if __name__ == "__main__":
    main()
