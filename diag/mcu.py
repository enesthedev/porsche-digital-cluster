#!/usr/bin/env python3
"""MCU -> Porsche UI serial frames (tapped by the sound shim into /dev/shm/ttyS2.bin).

Frame: 0x2E TYPE LEN payload[LEN] CHK.  Field map from the Fable RE of the UI binary (2026-12-21).
  python3 mcu.py summary            pull the capture, list frame types, which bytes vary, decoded fields
  python3 mcu.py watch              live: print every byte that changes (type, offset, old -> new) + decoded names
Uses adb with ANDROID_SERIAL (or the only connected device).
"""
import subprocess, sys, time

# (type, offset) -> name, decoder
FIELDS = {
    (0x03, 0x00): ("key_status / gear", lambda b: f"key={b & 15} gear={b >> 4}"),
    (0x03, 0x02): ("hand_brake b7 / foot_brake b6", lambda b: f"hb={b >> 7 & 1} fb={b >> 6 & 1} bits={b:08b}"),
    (0x03, 0x06): ("speed lo", None), (0x03, 0x07): ("speed hi", None),
    (0x03, 0x13): ("coolant (raw-60)", lambda b: f"{b - 60} C"),
    (0x03, 0x16): ("fuel counter lo", None), (0x03, 0x17): ("fuel counter hi", None),
    (0x03, 0x18): ("bat_vol", lambda b: f"{b / 10:.1f} V"),
    (0x03, 0x19): ("oil temp (raw, no offset)", lambda b: f"{b} (raw-40={b - 40}, raw-60={b - 60})"),
    (0x0A, 0x00): ("lamps: b0 engine_fault b1 airbag b6 coolant_low", lambda b: f"mil={b & 1} airbag={b >> 1 & 1} coolant_low={b >> 6 & 1} bits={b:08b}"),
    (0x0A, 0x01): ("brake_system ((b>>1)&3)", lambda b: f"{b >> 1 & 3} bits={b:08b}"),
    (0x0A, 0x03): ("b4 -> brake_system", lambda b: f"bits={b:08b}"),
    (0x0A, 0x05): ("engine_oil_low (&3)", lambda b: f"{b & 3} bits={b:08b}"),
}

def adb(cmd):
    # this adbd has no exec-out and the shell pty mangles bytes, so read hex through od
    out = subprocess.run(["adb", "shell", cmd + " | od -An -tx1 -v"], capture_output=True, text=True).stdout
    return bytes(int(x, 16) for x in out.split())

def frames(data):
    i, n = 0, len(data)
    while i + 3 < n:
        if data[i] != 0x2E: i += 1; continue
        t, ln = data[i + 1], data[i + 2]
        end = i + 3 + ln + 1
        if end > n: break
        if end < n and data[end] != 0x2E: i += 1; continue   # resync: next frame must start right after CHK
        yield t, data[i + 3:i + 3 + ln]
        i = end

def name(t, off, b):
    f = FIELDS.get((t, off))
    if not f: return ""
    return f"  [{f[0]}{': ' + f[1](b) if f[1] else ''}]"

def summary():
    data = adb("cat /dev/shm/ttyS2.bin")
    fr = list(frames(data))
    print(f"{len(data)} bytes, {len(fr)} frames")
    by = {}
    for t, p in fr: by.setdefault(t, []).append(p)
    for t in sorted(by):
        ps = by[t]; L = max(len(p) for p in ps)
        print(f"\n== type 0x{t:02X}: {len(ps)} frames, len {sorted(set(len(p) for p in ps))}")
        last = ps[-1]
        for off in range(L):
            vals = [p[off] for p in ps if len(p) > off]
            uniq = sorted(set(vals))
            mark = "VAR" if len(uniq) > 1 else "   "
            shown = " ".join(f"{v:02X}" for v in uniq[:12]) + (" ..." if len(uniq) > 12 else "")
            cur = last[off] if off < len(last) else None
            nm = name(t, off, cur) if cur is not None else ""
            print(f"  [{off:02X}] {mark} now={cur:02X} values: {shown}{nm}" if cur is not None else f"  [{off:02X}] {shown}")

def watch():
    state, t0 = {}, time.time()
    print("watching (Ctrl-C to stop); only changes are printed")
    while True:
        for t, p in frames(adb("tail -c 1500 /dev/shm/ttyS2.bin")):
            old = state.get(t)
            if old is not None and len(old) == len(p):
                for off, (a, b) in enumerate(zip(old, p)):
                    if a != b and (t, off) not in ((0x03, 0x16), (0x03, 0x17)):   # fuel counter spams while running
                        print(f"{time.time() - t0:7.1f}s  0x{t:02X}[{off:02X}] {a:02X} -> {b:02X}  {a:08b} -> {b:08b}{name(t, off, b)}", flush=True)
            state[t] = p
        time.sleep(0.4)

if __name__ == "__main__":
    {"summary": summary, "watch": watch}[sys.argv[1] if len(sys.argv) > 1 else "summary"]()
