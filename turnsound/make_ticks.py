# Turn-signal tick/tock: a muffled flasher relay heard from behind the dashboard (late-90s style), not a beep.
# Mono S16LE 44.1 kHz raw for libporscheturn.so (tick = relay pulls in, tock = it drops out, softer and lower).
# Each sound = a tiny filtered noise snap + a few fast-damped body resonances + a faint low thump, then
# low-passed so nothing is shrill. Variants differ in body pitch and brightness; previews blink at 1.5 Hz.
#   python3 make_ticks.py            -> tick_<v>.raw / tock_<v>.raw + preview_<v>.wav for every variant
#   python3 make_ticks.py B          -> also writes tick.raw / tock.raw (what deploy.sh pushes) from variant B
import math, random, struct, sys, wave

R = 44100
# name: (body resonances Hz, low-pass Hz, level)
VARIANTS = {
    # name: (resonances, low-pass, level, length s, body decay s, same click on both edges)
    "D": ((1100, 2400, 4200), 5000, 0.36, 0.018, 0.0025, True),   # dry, short, clear "tık"
    "E": ((850, 1900, 3600), 4000, 0.36, 0.022, 0.0035, True),    # a touch rounder
    "F": ((1400, 3000, 5200), 6500, 0.32, 0.014, 0.0018, True),   # crispest, smallest

    "A": ((480, 1050, 2300), 2400, 0.34, 0.060, 0.009, False),   # warm, deepest, most "inside the dash"
    "B": ((620, 1350, 2900), 3200, 0.36, 0.060, 0.009, False),   # classic relay
    "C": ((560, 1200, 2600), 1800, 0.30, 0.060, 0.009, False),   # softest, very muffled
}

def click(res, lp_hz, level, pitch=1.0, seed=7, length=0.060, decay=0.009):
    n = int(R * length)
    rnd = random.Random(seed)
    f1, f2, f3 = (f * pitch for f in res)
    out, y = [], 0.0
    a = 1 - math.exp(-2 * math.pi * lp_hz / R)          # one-pole low-pass
    for i in range(n):
        t = i / R
        snap = (rnd.random() * 2 - 1) * math.exp(-t / 0.0007)            # contact snap, ~1 ms
        body = (0.55 * math.sin(2 * math.pi * f1 * t) * math.exp(-t / decay)
                + 0.30 * math.sin(2 * math.pi * f2 * t) * math.exp(-t / (decay * 0.55))
                + 0.12 * math.sin(2 * math.pi * f3 * t) * math.exp(-t / (decay * 0.22)))
        thump = 0.25 * math.sin(2 * math.pi * 140 * t) * math.exp(-t / 0.012)
        attack = min(1.0, t / 0.0004)                                     # no hard edge
        y += a * ((0.6 * snap + body + thump) * attack - y)
        out.append(y)
    peak = max(abs(v) for v in out)
    return [v / peak * level for v in out]

def pcm(samples):
    return struct.pack('<%dh' % len(samples), *(int(max(-1, min(1, v)) * 32767) for v in samples))

def preview(tick, tock, path, blinks=6, half_s=0.333):
    half = int(R * half_s)
    buf = [0.0] * (half * 2 * blinks + R // 2)
    for b in range(blinks):
        for snd, at in ((tick, b * 2 * half), (tock, b * 2 * half + half)):
            for i, v in enumerate(snd):
                buf[at + i] += v
    with wave.open(path, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes(pcm(buf))

for name, (res, lp, level, length, decay, same) in VARIANTS.items():
    tick = click(res, lp, level, length=length, decay=decay)
    if same:   # identical click on both edges, 3 % lower so the pair breathes a little
        tock = click(res, lp, level * 0.92, pitch=0.97, seed=11, length=length, decay=decay)
    else:
        tock = click(res, lp * 0.8, level * 0.7, pitch=0.85, seed=11, length=length, decay=decay)
    open(f'tick_{name}.raw', 'wb').write(pcm(tick))
    open(f'tock_{name}.raw', 'wb').write(pcm(tock))
    preview(tick, tock, f'preview_{name}.wav')

if len(sys.argv) > 1:
    v = sys.argv[1]
    open('tick.raw', 'wb').write(open(f'tick_{v}.raw', 'rb').read())
    open('tock.raw', 'wb').write(open(f'tock_{v}.raw', 'rb').read())
    print('tick.raw / tock.raw <- variant', v)
