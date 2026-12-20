#!/usr/bin/env python3
"""Top-view Porsche Cayenne 955 (2003-2007) art for the cluster.

Run:  uv run --with resvg-py python oem/gen_cayenne955.py
Writes (next to this file):
  cayenne955-top.svg / .png   327x327, TPMS view (car 280 px long, centred)
  door/door_*.png             door view: body + one full-canvas overlay per opening
  preview-right.png           mock of the whole right dial

Car coordinates are centimetres: x = 0 on the centre line, y = 0 front bumper,
y = 478 rear bumper (real car: 4782 x 1928 mm, wheelbase 2855 mm).
"""
import base64
import math
import os

import resvg_py

HERE = os.path.dirname(os.path.abspath(__file__))


def cr(points, closed=True):
    """Catmull-Rom spline through points -> SVG cubic path."""
    n = len(points)
    get = (lambda i: points[i % n]) if closed else (lambda i: points[max(0, min(n - 1, i))])
    d = "M%.2f,%.2f" % points[0]
    for i in range(n if closed else n - 1):
        p0, p1, p2, p3 = get(i - 1), get(i), get(i + 1), get(i + 2)
        c1 = (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        d += "C%.2f,%.2f %.2f,%.2f %.2f,%.2f" % (c1 + c2 + p2)
    return d + ("Z" if closed else "")


def sym(half):
    """Right half (front centre -> rear centre, x >= 0) -> closed symmetric path."""
    left = [(-x, y) for x, y in reversed(half) if x > 0]
    return cr(half + left)


def poly(pts):
    return "M" + "L".join("%.2f,%.2f" % p for p in pts) + "Z"


# ---- geometry -------------------------------------------------------------
BODY = [(0, 0), (30, 1.5), (56, 6.5), (76, 17), (88, 33), (93.5, 54), (95.8, 76),
        (96.5, 95), (94.5, 124), (92.2, 158), (91.5, 220), (92, 290), (94.5, 338),
        (96.5, 378), (95.8, 408), (93, 436), (86, 458), (68, 471.5), (36, 477), (0, 478)]
TOP = [(0, 7), (28, 8.5), (52, 13.5), (69, 24), (80, 40), (85, 62), (87, 95),
       (85, 126), (83, 160), (82.5, 220), (83, 290), (85, 340), (86.5, 378),
       (85, 410), (81, 436), (72, 455), (56, 464), (28, 468), (0, 469)]
GLASS = [(0, 133), (36, 135.5), (62, 142), (77, 152), (81.5, 172), (82, 250),
         (81.5, 330), (80, 392), (75, 424), (62, 444), (34, 450), (0, 451)]
ROOF = [(0, 193), (34, 195), (56, 200), (66.5, 209), (70, 228), (70.5, 290),
        (69.5, 360), (67, 402), (61, 417), (32, 421), (0, 421.5)]
HOOD = [(0, 13.5), (26, 15), (46, 20.5), (57, 31), (64, 50), (69, 84), (72.5, 118),
        (71, 138), (52, 132), (26, 128.5), (0, 127.5)]
LAMP = [(55, 12), (70, 16.5), (82, 26), (88.5, 40), (89, 55), (84, 63), (76, 57),
        (67, 42), (59, 27), (53, 17)]
MIRROR = [(84, 153), (96, 150), (107, 153), (112, 159), (111.5, 166), (105, 170), (93, 167), (84, 162)]
SPOILER = [(0, 411), (32, 410.5), (57, 408.5), (66, 406), (67.5, 414), (62, 423), (36, 426.5), (0, 427)]
TAILGATE = [(0, 409), (40, 408), (62, 405), (70, 420), (78, 440), (82, 456), (64, 468), (30, 472), (0, 472.5)]
TAILLAMP = [(72, 449), (84, 443), (95, 440), (96, 452), (88, 462), (76, 468), (70, 460)]

DEFS = """
<linearGradient id="gBody" x1="0" x2="1" y1="0" y2="0">
  <stop offset="0" stop-color="#5d636b"/><stop offset=".05" stop-color="#8e949c"/>
  <stop offset=".13" stop-color="#bfc4ca"/><stop offset=".5" stop-color="#d6dadf"/>
  <stop offset=".87" stop-color="#bfc4ca"/><stop offset=".95" stop-color="#8e949c"/>
  <stop offset="1" stop-color="#5d636b"/>
</linearGradient>
<linearGradient id="gTop" x1="0" x2="1" y1="0" y2="0">
  <stop offset="0" stop-color="#e3e6ea"/><stop offset=".3" stop-color="#fbfcfd"/>
  <stop offset=".5" stop-color="#ffffff"/><stop offset=".7" stop-color="#fbfcfd"/>
  <stop offset="1" stop-color="#e3e6ea"/>
</linearGradient>
<linearGradient id="gLong" x1="0" x2="0" y1="0" y2="1">
  <stop offset="0" stop-color="#000" stop-opacity=".10"/><stop offset=".12" stop-color="#000" stop-opacity="0"/>
  <stop offset=".8" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".16"/>
</linearGradient>
<linearGradient id="gGlass" x1="0" x2="0" y1="0" y2="1">
  <stop offset="0" stop-color="#39424d"/><stop offset=".2" stop-color="#1a1f25"/>
  <stop offset=".85" stop-color="#0d1013"/><stop offset="1" stop-color="#2a313a"/>
</linearGradient>
<linearGradient id="gShine" x1="0" x2="1" y1="0" y2="1">
  <stop offset=".25" stop-color="#fff" stop-opacity="0"/><stop offset=".42" stop-color="#fff" stop-opacity=".22"/>
  <stop offset=".5" stop-color="#fff" stop-opacity=".05"/><stop offset=".6" stop-color="#fff" stop-opacity=".14"/>
  <stop offset=".75" stop-color="#fff" stop-opacity="0"/>
</linearGradient>
<linearGradient id="gRoof" x1="0" x2="1" y1="0" y2="0">
  <stop offset="0" stop-color="#b9bec5"/><stop offset=".1" stop-color="#eceef1"/>
  <stop offset=".5" stop-color="#ffffff"/><stop offset=".9" stop-color="#eceef1"/>
  <stop offset="1" stop-color="#b9bec5"/>
</linearGradient>
<linearGradient id="gDome" x1="0" x2="1" y1="0" y2="0">
  <stop offset="0" stop-color="#7d838b" stop-opacity=".8"/><stop offset=".16" stop-color="#fff" stop-opacity=".0"/>
  <stop offset=".5" stop-color="#fff" stop-opacity=".9"/><stop offset=".84" stop-color="#fff" stop-opacity="0"/>
  <stop offset="1" stop-color="#7d838b" stop-opacity=".8"/>
</linearGradient>
<linearGradient id="gLamp" x1="0" x2="1" y1="0" y2="1">
  <stop offset="0" stop-color="#f4f7fa"/><stop offset=".45" stop-color="#aab3bd"/><stop offset="1" stop-color="#4b535d"/>
</linearGradient>
<radialGradient id="gProj"><stop offset="0" stop-color="#ffffff"/><stop offset=".45" stop-color="#cfd8e2"/><stop offset="1" stop-color="#3a424c"/></radialGradient>
<linearGradient id="gTail" x1="0" x2="0" y1="0" y2="1"><stop offset="0" stop-color="#ff5a4a"/><stop offset="1" stop-color="#8e0f0b"/></linearGradient>
<linearGradient id="gSun" x1="0" x2="1" y1="0" y2="1"><stop offset="0" stop-color="#3b444f"/><stop offset=".5" stop-color="#12161a"/><stop offset="1" stop-color="#262d35"/></linearGradient>
<linearGradient id="gRed" x1="0" x2="1" y1="0" y2="0"><stop offset="0" stop-color="#ff6a5c"/><stop offset="1" stop-color="#d8201a"/></linearGradient>
<linearGradient id="gRedV" x1="0" x2="0" y1="0" y2="1"><stop offset="0" stop-color="#ff6a5c"/><stop offset="1" stop-color="#d8201a"/></linearGradient>
<filter id="b1" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="1.2"/></filter>
<filter id="b3" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="3"/></filter>
<filter id="b6" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="6"/></filter>
"""
DEFS += "".join('<clipPath id="%s"><path d="%s"/></clipPath>\n' % (i, sym(p))
                for i, p in (("cBody", BODY), ("cGlass", GLASS), ("cHood", HOOD)))


def car():
    """The closed car, in car coordinates."""
    right = f"""
  <!-- mirror -->
  <path d="{cr(MIRROR)}" fill="#c9cdd3" stroke="#4d535b" stroke-width=".9"/>
  <path d="{cr([(88, 155), (97, 152.5), (106, 155.5), (109, 160.5), (100, 160.5), (89, 159)])}" fill="#fff" opacity=".85"/>
"""
    right_top = f"""
  <!-- fender crown highlight + valley towards the bonnet -->
  <path d="{cr([(80, 66), (82.5, 95), (81, 128), (78, 148)], False)}" fill="none" stroke="#fff" stroke-width="7" stroke-linecap="round" filter="url(#b3)"/>
  <path d="{cr([(60, 36), (66, 62), (70.5, 96), (73, 124), (72, 140)], False)}" fill="none" stroke="#7f858d" stroke-width="3.2" opacity=".55" filter="url(#b1)"/>
  <!-- headlamp: big 955 teardrop running up the wing -->
  <path d="{cr(LAMP)}" fill="url(#gLamp)" stroke="#3f464e" stroke-width="1"/>
  <path d="{cr([(58, 15), (69, 19), (79, 28), (84, 40)], False)}" fill="none" stroke="#fff" stroke-width="1.6" stroke-linecap="round" opacity=".9"/>
  <circle cx="76" cy="36" r="7.2" fill="url(#gProj)" stroke="#2c3138" stroke-width=".9"/>
  <circle cx="64.5" cy="23" r="5" fill="url(#gProj)" stroke="#2c3138" stroke-width=".9"/>
  <circle cx="83" cy="52" r="3.2" fill="#e9a23a" stroke="#2c3138" stroke-width=".7"/>
  <!-- door shut lines on the shoulder, handles -->
  <path d="M82.8,166 L92.4,167 M82,258 L92.6,258 M82.5,344 C88,347 92,356 93.5,366" fill="none" stroke="#6b7179" stroke-width=".9"/>
  <path d="M88,243 v9 M88,330 v9" stroke="#7d838b" stroke-width="2" stroke-linecap="round"/>
  <!-- tail lamp -->
  <path d="{cr(TAILLAMP)}" fill="url(#gTail)" stroke="#5a0a08" stroke-width=".8" clip-path="url(#cBody)"/>
"""
    right_roof = f"""
  <!-- A pillar and D pillar in body colour -->
  <path d="{poly([(59.5, 200), (68, 212.5), (82.8, 166), (77.5, 152)])}" fill="#e9ecef" stroke="#8a9098" stroke-width=".7" stroke-linejoin="round"/>
  <path d="{poly([(66, 396), (83, 390), (80, 420), (72, 438), (61, 448.5), (58, 424), (63, 414)])}" fill="#e4e7eb" stroke="#8a9098" stroke-width=".7" stroke-linejoin="round"/>
  <!-- black B / C pillars -->
  <path d="M70,258 L82,258 M69.5,346 L81.5,349" stroke="#000" stroke-width="3.4"/>
  <path d="M70,258 L82,258 M69.5,346 L81.5,349" stroke="#48505a" stroke-width=".7"/>
"""
    right_rails = """
  <!-- roof rail -->
  <path d="M63.5,216 C64.6,270 64.4,350 61.5,406" fill="none" stroke="#565c64" stroke-width="3.6" stroke-linecap="round"/>
  <path d="M63.1,218 C64.2,270 64,350 61.2,404" fill="none" stroke="#dfe3e7" stroke-width="1.1" stroke-linecap="round"/>
  <path d="M50,276 C50.8,320 50.4,370 48.5,406" fill="none" stroke="#9aa0a8" stroke-width="1" opacity=".55"/>
"""
    mir = lambda s: f'<g>{s}</g><g transform="scale(-1,1)">{s}</g>'
    return f"""
<g>
  {mir(right)}
  <!-- body: darker flanks, bright upper surface -->
  <path d="{sym(BODY)}" fill="url(#gBody)"/>
  <g clip-path="url(#cBody)">
    <path d="{sym(TOP)}" fill="url(#gTop)" filter="url(#b3)"/>
    <path d="{sym(BODY)}" fill="url(#gLong)"/>
  </g>
  <path d="{sym(BODY)}" fill="none" stroke="#474d55" stroke-width="1.1"/>

  <!-- bonnet: shut line, centre power dome, crest -->
  <g clip-path="url(#cHood)">
    <path d="{sym([(0, 15), (17, 16), (25, 28), (30, 70), (35, 110), (37, 131), (0, 129)])}" fill="url(#gDome)" filter="url(#b1)"/>
  </g>
  <path d="{sym(HOOD)}" fill="none" stroke="#7b818a" stroke-width=".9"/>
  <path d="M-2.6,19.5 h5.2 v3.4 l-2.6,2.8 l-2.6,-2.8Z" fill="#c9a24a" stroke="#5d4a1c" stroke-width=".5"/>
  <!-- front bumper intake hint -->
  <path d="{cr([(-34, 6.5), (0, 4.2), (34, 6.5)], False)}" fill="none" stroke="#6b7179" stroke-width="1.2" stroke-linecap="round"/>
  {mir(right_top)}

  <!-- greenhouse -->
  <path d="{sym(GLASS)}" fill="url(#gGlass)" stroke="#30363d" stroke-width="1"/>
  <g clip-path="url(#cGlass)">
    <rect x="-90" y="128" width="180" height="80" fill="url(#gShine)"/>
    <rect x="-90" y="415" width="180" height="40" fill="url(#gShine)" opacity=".7"/>
    <!-- wipers -->
    <path d="M-52,143 L-6,137.5 M-2,138.5 L44,140" stroke="#000" stroke-width="1.8" stroke-linecap="round"/>
  </g>
  {mir(right_roof)}
  <path d="{sym(ROOF)}" fill="url(#gRoof)" stroke="#7b818a" stroke-width=".8"/>
  <!-- sunroof -->
  <rect x="-41" y="211" width="82" height="52" rx="7" fill="url(#gSun)" stroke="#8a9098" stroke-width="1"/>
  <path d="M-34,219 L-10,215 L-24,259 L-37,255Z" fill="#fff" opacity=".10"/>
  {mir(right_rails)}
  <!-- roof spoiler with third brake light -->
  <path d="{sym(SPOILER)}" fill="#f1f3f5" stroke="#727880" stroke-width=".9"/>
  <path d="M-16,423.3 H16" stroke="#c4231c" stroke-width="1.8" stroke-linecap="round"/>
  <!-- rear bumper step -->
  <path d="{cr([(-74, 461), (-40, 466.5), (0, 468), (40, 466.5), (74, 461)], False)}" fill="none" stroke="#7b818a" stroke-width="1"/>
</g>"""


# ---- door view overlays ---------------------------------------------------
def door(hinge_y, length, angle, latch_y, front=False):
    """Right-hand door swung open about its front hinge, plus the dark opening."""
    leaf = f"""<g transform="translate(92.5,{hinge_y}) rotate({-angle})">
      <rect x="-9" y="0" width="18" height="{length}" rx="7" fill="#ff2d20" opacity=".45" filter="url(#b6)"/>
      <rect x="-6.5" y="0" width="13" height="{length}" rx="5" fill="url(#gRed)" stroke="#7a0d09" stroke-width="1"/>
      <rect x="-4.5" y="{length * .12:.1f}" width="4" height="{length * .7:.1f}" rx="2" fill="#2a0706"/>
    </g>"""
    gap = f"""<path d="{poly([(83, hinge_y + 3), (94, hinge_y), (94, latch_y), (71, latch_y)] + ([(71, 214)] if front else [(71, hinge_y + 3)]))}" fill="#0b0d10" stroke="#ff3b30" stroke-width="1.4" stroke-linejoin="round" clip-path="url(#cBody)"/>"""
    return gap + leaf


OVERLAYS = {
    "door_right_front": door(163, 98, 62, 257, front=True),
    "door_right_rear": door(259, 90, 58, 346),
    "door_hood": f'<path d="{sym(HOOD)}" fill="#ff2d20" opacity=".5" filter="url(#b6)"/>'
                 f'<path d="{sym(HOOD)}" fill="url(#gRedV)" stroke="#7a0d09" stroke-width="1.2" opacity=".93"/>'
                 f'<path d="{sym([(0, 15), (17, 16), (25, 28), (30, 70), (35, 110), (37, 131), (0, 129)])}" fill="#fff" opacity=".16"/>',
    "door_tail": f'<path d="{sym(TAILGATE)}" fill="#ff2d20" opacity=".5" filter="url(#b6)"/>'
                 f'<path d="{sym(TAILGATE)}" fill="url(#gRedV)" stroke="#7a0d09" stroke-width="1.2" opacity=".93"/>'
                 f'<path d="{sym([(0, 428), (40, 427), (60, 423), (70, 441), (40, 448), (0, 449)])}" fill="#2a0706" opacity=".75"/>',
}
OVERLAYS["door_left_front"] = f'<g transform="scale(-1,1)">{OVERLAYS["door_right_front"]}</g>'
OVERLAYS["door_left_rear"] = f'<g transform="scale(-1,1)">{OVERLAYS["door_right_rear"]}</g>'


def svg(w, h, body, extra_defs=""):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" '
            f'width="{w}" height="{h}" viewBox="0 0 {w} {h}">\n<defs>{DEFS}{extra_defs}</defs>\n{body}\n</svg>\n')


def png(svg_text, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(bytes(resvg_py.svg_to_bytes(svg_string=svg_text)))


# TPMS art: 327x327 canvas like the stock car_model.png, car 280 px long.
TPMS_SCALE = 280 / 478
tpms = svg(327, 327, f'<g transform="translate(163.5,23.5) scale({TPMS_SCALE:.5f})">{car()}</g>')
with open(os.path.join(HERE, "cayenne955-top.svg"), "w") as f:
    f.write(tpms)
png(tpms, os.path.join(HERE, "cayenne955-top.png"))

# Door view: 400x520 cm window around the car, drawn 168x218 in DialDoor (item is
# scaled 1.5 there), so render at 252x327.
DW, DH, DS = 252, 327, 252 / 400
wrap = lambda inner: svg(DW, DH, f'<g transform="scale({DS}) translate(200,21)">{inner}</g>')
png(wrap(car()), os.path.join(HERE, "door", "door_body.png"))
for name, art in OVERLAYS.items():
    png(wrap(art), os.path.join(HERE, "door", name + ".png"))


# ---- preview of the right dial (mirrors RightDial.qml + DialTpms.qml) ------
def preview(theme="#d81b8c"):
    b64 = base64.b64encode(open(os.path.join(HERE, "cayenne955-top.png"), "rb").read()).decode()
    t = lambda x, y, s, anchor, size=30, fill="#f2f2f2": (
        f'<text x="{x}" y="{y}" font-family="Helvetica Neue, Helvetica, Arial" font-size="{size}" '
        f'fill="{fill}" text-anchor="{anchor}">{s}</text>')
    body = f"""
<rect width="491" height="490" fill="#000"/>
<circle cx="245.5" cy="245" r="232" fill="none" stroke="{theme}" stroke-width="14" opacity=".10"/>
<circle cx="245.5" cy="245" r="232" fill="none" stroke="{theme}" stroke-width="8" opacity=".22"/>
<circle cx="245.5" cy="245" r="232" fill="none" stroke="{theme}" stroke-width="3"/>
<image x="82" y="52" width="327" height="327" xlink:href="data:image/png;base64,{b64}"/>
{t(171, 140, "---", "end")}{t(320, 140, "---", "start")}
{t(171, 308, "---", "end")}{t(320, 308, "---", "start")}
{t(245.5, 412, "Measure &gt; 25km/h", "middle", 22, "#b8b8b8")}
{t(245.5, 438, "bar", "middle", 18, "#7a7a7a")}"""
    return svg(491, 490, body)


png(preview(), os.path.join(HERE, "preview-right.png"))

if __name__ == "__main__":
    # sanity: every asset rendered and the outline is symmetric
    assert all(os.path.getsize(os.path.join(HERE, "door", n + ".png")) > 300 for n in OVERLAYS)
    assert sym(BODY).count("C") == 2 * len(BODY) - 2
    print("ok")
