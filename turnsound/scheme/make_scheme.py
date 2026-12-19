# Warning-sound scheme for the Porsche UI shim (turnmix.c). All sounds: raw s16le mono 44.1 kHz.
#   turn        tick/tock = vendor NS06/NS07 "pearl2c"            (unchanged, not generated here)
#   chime "1"   warn.raw  = B5 "diit", repeat 1/s                  (unchanged, ../make_diit.py)
#   chime "3"   door.raw  = two-tone 880->1320 Hz, repeat 1/s      (unchanged)
#   chime "2"   gong.raw  = soft descending gong, once             (unchanged, amber faults)
#   chime "4"   red.raw   = NEW: "bi-bi-bip" triple beep, BURSTS times, played once (red faults)
# Only red.raw is generated; the rest is read from .. for the previews.
import math, os, struct, wave
HERE = os.path.dirname(os.path.abspath(__file__)); UP = os.path.dirname(HERE)
R = 44100
PEAK = 10 ** (-3 / 20)      # same peak as the diit
F = 2500.0                  # a major third above the 2 kHz diit: same family, clearly "higher = more urgent"
PULSE, GAP = 0.10, 0.07     # 3 pulses, 170 ms onset spacing (fast pulse rate = high urgency, ISO/TR 12204)
BURSTS, BURST_PERIOD = 3, 1.0   # knobs: how often the triple repeats, and how far apart

def pulse():
    n = int(R * PULSE)
    env = lambda i: min(1.0, i / R / 0.004) * min(1.0, (PULSE - i / R) / 0.020)
    return [env(i) * (math.sin(2 * math.pi * F * i / R) + 0.12 * math.sin(2 * math.pi * 3 * F * i / R)) for i in range(n)]

def red():
    p, gap = pulse(), [0.0] * int(R * GAP)
    burst = p + gap + p + gap + p
    s = []
    for b in range(BURSTS):
        s += burst + ([0.0] * (int(R * BURST_PERIOD) - len(burst)) if b < BURSTS - 1 else [])
    k = PEAK * 32767 / max(abs(x) for x in s)
    return struct.pack('<%dh' % len(s), *[int(round(x * k)) for x in s])

def raw(name): return open(os.path.join(UP, name), 'rb').read()
def sil(sec): return b'\0\0' * int(R * sec)
def every(pcm, n, period=1.0):   # n plays, one per period, like the shim's repeat
    return b''.join(pcm + sil(max(0, period - len(pcm) / 2 / R)) for _ in range(n))
def save(name, pcm):
    w = wave.open(os.path.join(HERE, name), 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
    w.writeframes(pcm); w.close()
def wav(path):
    if not os.path.exists(path): return None
    w = wave.open(path); assert (w.getnchannels(), w.getsampwidth(), w.getframerate()) == (1, 2, R), path
    return w.readframes(w.getnframes())

red_pcm = red()
peak = max(abs(x) for x in struct.unpack('<%dh' % (len(red_pcm) // 2), red_pcm))
assert abs(peak - PEAK * 32767) < 2 and len(red_pcm) % 2 == 0
assert all(abs(x) < 100 for x in struct.unpack('<2h', red_pcm[:2] + red_pcm[-2:]))   # no click at either end
open(os.path.join(HERE, 'red.raw'), 'wb').write(red_pcm)

events = []
tick, tock = wav(os.path.join(UP, 'fable', 'NS06_pearl2c.wav')), wav(os.path.join(UP, 'fable', 'NS07_pearl2c.wav'))
if tick and tock:
    events.append(('turn', b''.join(x + sil(0.4 - len(x) / 2 / R) for x in (tick, tock) * 4)))
events += [('door', every(raw('door.raw'), 3)), ('diit', every(raw('warn.raw'), 3)),
           ('amber', raw('gong.raw')), ('red', red_pcm)]
for name, pcm in events: save('preview_%s.wav' % name, pcm)
save('preview_all.wav', sil(1).join(pcm for _, pcm in events))
print('red.raw %d bytes, %.2f s, peak %d;' % (len(red_pcm), len(red_pcm) / 2 / R, peak), 'previews:', ', '.join(n for n, _ in events))
