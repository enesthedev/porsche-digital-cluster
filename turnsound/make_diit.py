# Repeating warning "diit" (parking brake / door / belt while moving), B5-cluster style: one clean, slightly
# buzzy electronic tone, 0.25 s, soft edges. warn.raw = 16-bit mono 44.1 kHz; the shim repeats it once a second.
import math, struct, wave
R, F, DUR, PEAK = 44100, 2000.0, 0.25, 10 ** (-3 / 20)
n = int(R * DUR)
def env(i):
    t = i / R
    return min(1.0, t / 0.004) * min(1.0, (DUR - t) / 0.025)
s = [env(i) * (math.sin(2 * math.pi * F * i / R) + 0.12 * math.sin(2 * math.pi * 3 * F * i / R)) for i in range(n)]
k = PEAK * 32767 / max(abs(x) for x in s)
pcm = struct.pack('<%dh' % n, *[int(round(x * k)) for x in s])
open('warn.raw', 'wb').write(pcm)
w = wave.open('preview_diit.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
gap = b'\0\0' * (R - n); w.writeframes((pcm + gap) * 3); w.close()
print(n, 'samples, peak', int(PEAK * 32767))
