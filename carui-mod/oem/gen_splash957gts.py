#!/usr/bin/env python3
"""Boot splash: side profile of a Cayenne GTS (957, 2008-2010), rim-lit on black.

Run:  uv run --with resvg-py python oem/gen_splash957gts.py
Writes (next to this file):
  splash-957gts.svg / .png   1495x609, transparent (idle.qml paints the black)
  logo-957gts.png            1152x720 on pure black (early boot logo, same art)

Car coordinates are millimetres: x = 0 front bumper, x = 4798 rear bumper,
z = height above ground (real car: 4798 long, ~1650 high, wheelbase 2855).
The car faces left, like the stock splash.
"""
import math
import os

import resvg_py

HERE = os.path.dirname(os.path.abspath(__file__))
W, H = 1495, 609
S, X0, Y0 = 0.2584, 128.0, 478.0  # px per mm, px of x=0, px of the ground
FAX, RAX = 935, 3790  # axle x
TYRE, RIM, ARCH = 372, 272, 404  # radii, mm (295/35 R21)


def P(x, z):
    return (X0 + x * S, Y0 - z * S)


def cr(points):
    """Catmull-Rom spline through mm points -> SVG cubic commands (no leading M)."""
    pts = [P(*p) for p in points]
    g = lambda i: pts[max(0, min(len(pts) - 1, i))]
    d = ""
    for i in range(len(pts) - 1):
        p0, p1, p2, p3 = g(i - 1), g(i), g(i + 1), g(i + 2)
        d += "C%.1f,%.1f %.1f,%.1f %.1f,%.1f" % (
            p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6,
            p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6, p2[0], p2[1])
    return d


def path(*pieces, close=False):
    """Pieces are splines; they meet in sharp corners."""
    d = "M%.1f,%.1f" % P(*pieces[0][0])
    for pc in pieces:
        d += "L%.1f,%.1f" % P(*pc[0]) + cr(pc)
    return d + ("Z" if close else "")


# --- profile -----------------------------------------------------------------
NOSE = [(130, 205), (45, 250), (12, 380), (0, 540), (8, 740), (40, 900), (140, 975)]
HOOD = [(140, 975), (520, 1035), (900, 1072), (1250, 1102), (1450, 1116)]
ROOF = [(1450, 1116), (1720, 1350), (1980, 1535), (2250, 1625), (2700, 1652),
        (3300, 1640), (3850, 1602), (4290, 1558)]
SPOILER = [(4290, 1558), (4296, 1536), (4225, 1522)]
GLASS = [(4225, 1522), (4400, 1320), (4550, 1150), (4640, 1090)]
TAIL = [(4640, 1090), (4735, 1010), (4785, 860), (4798, 700), (4788, 520)]
BUMPER = [(4788, 520), (4770, 370), (4715, 275), (4610, 235)]
SILL = [(4610, 235), (130, 205)]
BODY = path(NOSE, HOOD, ROOF, SPOILER, GLASS, TAIL, BUMPER, SILL, close=True)
TOPLINE = path(NOSE[2:], HOOD, ROOF, SPOILER, GLASS, TAIL, BUMPER[:3])

# side glass (one piece, pillars drawn over it); the thick D-pillar with the
# kicked-up quarter window is what makes it read as a first-generation Cayenne
DLO = path([(1600, 1150), (1850, 1365), (2090, 1510), (2320, 1568)],
           [(2320, 1568), (2900, 1588), (3500, 1572), (3880, 1532)],
           [(3880, 1532), (4040, 1440), (4120, 1330), (4060, 1230), (3950, 1205)],
           [(3950, 1205), (3000, 1180), (2200, 1160), (1600, 1150)], close=True)
SHOULDER = path([(620, 1015), (1300, 1065), (2400, 1085), (3600, 1100), (4560, 1095)])
SKIRT = path([(FAX + ARCH + 30, 262), (2400, 250), (RAX - ARCH - 30, 268)])
HEADLAMP = path([(85, 915), (200, 990), (350, 1022), (500, 1035), (620, 1028)],
                [(620, 1028), (470, 965), (300, 920), (85, 915)], close=True)
TAILLAMP = path([(4560, 1095), (4660, 1080), (4745, 985), (4778, 900)],
                [(4778, 900), (4700, 930), (4620, 990), (4560, 1095)], close=True)
INTAKE = path([(30, 640), (70, 670), (190, 675), (270, 640)],
              [(270, 640), (275, 520), (220, 440), (70, 430)],
              [(70, 430), (28, 520), (30, 640)], close=True)
MIRROR = path([(1530, 1160), (1500, 1235), (1590, 1262), (1670, 1228), (1670, 1165)], close=True)


def wheel(ax):
    cx, cy = P(ax, TYRE)
    rt, rr = TYRE * S, RIM * S
    o = ['<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#000"/>' % (cx, cy, ARCH * S),
         '<circle cx="%.1f" cy="%.1f" r="%.1f" fill="url(#tyre)"/>' % (cx, cy, rt),
         '<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#050607"/>' % (cx, cy, rr),
         # brake disc + red GTS caliper behind the spokes
         '<circle cx="%.1f" cy="%.1f" r="%.1f" fill="none" stroke="#3a4046" stroke-width="13" opacity=".45"/>'
         % (cx, cy, rr * 0.62),
         '<path d="M%.1f,%.1f A%.1f,%.1f 0 0 1 %.1f,%.1f" fill="none" stroke="#d1121b" stroke-width="15" '
         'stroke-linecap="round" opacity=".9"/>'
         % (cx - rr * 0.60, cy + rr * 0.22, rr * 0.64, rr * 0.64, cx - rr * 0.36, cy - rr * 0.53)]
    # RS Spyder design: five double spokes
    for k in range(5):
        a = math.radians(-90 + 72 * k + (9 if ax == FAX else -14))
        for da in (-0.13, 0.13):
            x1, y1 = cx + 9 * math.cos(a + da * 2.2), cy + 9 * math.sin(a + da * 2.2)
            x2, y2 = cx + (rr - 3) * math.cos(a + da), cy + (rr - 3) * math.sin(a + da)
            o.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="url(#spoke)" stroke-width="5.2" '
                     'stroke-linecap="round"/>' % (x1, y1, x2, y2))
    o += ['<circle cx="%.1f" cy="%.1f" r="%.1f" fill="none" stroke="url(#rimlip)" stroke-width="3.2"/>' % (cx, cy, rr),
          '<circle cx="%.1f" cy="%.1f" r="%.1f" fill="none" stroke="#7d8790" stroke-width="1" opacity=".35"/>'
          % (cx, cy, rr - 6),
          '<circle cx="%.1f" cy="%.1f" r="11" fill="#0b0d0f" stroke="#8a949c" stroke-width="1.4" opacity=".9"/>' % (cx, cy),
          # light catching the arch lip and the tyre shoulder
          '<path d="M%.1f,%.1f A%.1f,%.1f 0 0 1 %.1f,%.1f" fill="none" stroke="url(#arch)" stroke-width="2.2"/>'
          % (cx - ARCH * S * 0.985, cy - ARCH * S * 0.17, ARCH * S, ARCH * S, cx + ARCH * S * 0.985, cy - ARCH * S * 0.17)]
    return "\n".join(o)


def art():
    gx, gy = P(0, 0)
    ex, ey = P(4720, 295)
    return f"""<defs>
<linearGradient id="body" x1="0" y1="0" x2="0" y2="1">
 <stop offset="0" stop-color="#15181c"/><stop offset=".33" stop-color="#07080a"/>
 <stop offset=".62" stop-color="#0c0e11"/><stop offset="1" stop-color="#000"/></linearGradient>
<linearGradient id="rim" gradientUnits="userSpaceOnUse" x1="{X0}" y1="0" x2="{X0 + 4798 * S}" y2="0">
 <stop offset="0" stop-color="#9fe9ff" stop-opacity=".55"/><stop offset=".12" stop-color="#e9fbff"/>
 <stop offset=".45" stop-color="#ffffff"/><stop offset=".8" stop-color="#d9f6ff"/>
 <stop offset="1" stop-color="#9fe9ff" stop-opacity=".35"/></linearGradient>
<linearGradient id="glass" x1="0" y1="0" x2="1" y2="1">
 <stop offset="0" stop-color="#1b2630"/><stop offset=".5" stop-color="#090c10"/><stop offset="1" stop-color="#020203"/></linearGradient>
<linearGradient id="line" gradientUnits="userSpaceOnUse" x1="{X0}" y1="0" x2="{X0 + 4798 * S}" y2="0">
 <stop offset="0" stop-color="#cfefff" stop-opacity="0"/><stop offset=".2" stop-color="#cfefff" stop-opacity=".75"/>
 <stop offset=".75" stop-color="#cfefff" stop-opacity=".45"/><stop offset="1" stop-color="#cfefff" stop-opacity="0"/></linearGradient>
<linearGradient id="spoke" x1="0" y1="0" x2="0" y2="1">
 <stop offset="0" stop-color="#c3ccd3" stop-opacity=".85"/><stop offset="1" stop-color="#59626a" stop-opacity=".45"/></linearGradient>
<linearGradient id="rimlip" x1="0" y1="0" x2="0" y2="1">
 <stop offset="0" stop-color="#eef8ff" stop-opacity=".95"/><stop offset="1" stop-color="#5d666e" stop-opacity=".35"/></linearGradient>
<linearGradient id="arch" x1="0" y1="0" x2="0" y2="1">
 <stop offset="0" stop-color="#d9f6ff" stop-opacity=".8"/><stop offset="1" stop-color="#d9f6ff" stop-opacity="0"/></linearGradient>
<radialGradient id="tyre"><stop offset=".8" stop-color="#030303"/><stop offset=".95" stop-color="#101214"/>
 <stop offset="1" stop-color="#1c2024"/></radialGradient>
<linearGradient id="floor" gradientUnits="userSpaceOnUse" x1="{X0 - 90}" y1="0" x2="{X0 + 4798 * S + 90}" y2="0">
 <stop offset="0" stop-color="#bfeaff" stop-opacity="0"/><stop offset=".5" stop-color="#bfeaff" stop-opacity=".55"/>
 <stop offset="1" stop-color="#bfeaff" stop-opacity="0"/></linearGradient>
<filter id="glow" x="-10%" y="-30%" width="120%" height="160%"><feGaussianBlur stdDeviation="9"/></filter>
<filter id="soft" x="-10%" y="-30%" width="120%" height="160%"><feGaussianBlur stdDeviation="2.2"/></filter>
<filter id="lamp" x="-60%" y="-120%" width="220%" height="340%"><feGaussianBlur stdDeviation="7"/></filter>
<clipPath id="bodyclip"><path d="{BODY}"/></clipPath>
</defs>
<!-- halo behind the silhouette -->
<path d="{TOPLINE}" fill="none" stroke="#7fdcff" stroke-width="10" opacity=".42" filter="url(#glow)"/>
<path d="{BODY}" fill="url(#body)"/>
<g clip-path="url(#bodyclip)">
 <path d="{DLO}" fill="url(#glass)" stroke="#aee6ff" stroke-opacity=".5" stroke-width="1.5"/>
 <!-- B and C pillars -->
 <path d="M{P(2800, 1600)[0]:.1f},{P(2800, 1600)[1]:.1f} L{P(2840, 1165)[0]:.1f},{P(2840, 1165)[1]:.1f}" stroke="#050607" stroke-width="15"/>
 <path d="M{P(3660, 1590)[0]:.1f},{P(3660, 1590)[1]:.1f} L{P(3720, 1190)[0]:.1f},{P(3720, 1190)[1]:.1f}" stroke="#050607" stroke-width="17"/>
 <path d="{INTAKE}" fill="#000" stroke="#8fd9f5" stroke-opacity=".4" stroke-width="1.3"/>
 <path d="{path([(50, 520), (150, 530), (262, 520)])}" fill="none" stroke="#8fd9f5" stroke-opacity=".3" stroke-width="1.2"/>
 <path d="{SHOULDER}" fill="none" stroke="url(#line)" stroke-width="1.6"/>
 <path d="{SHOULDER}" fill="none" stroke="url(#line)" stroke-width="7" opacity=".35" filter="url(#soft)"/>
 <path d="{SKIRT}" fill="none" stroke="url(#line)" stroke-width="2"/>
 <!-- door shut lines and handles -->
 <path d="{path([(1800, 1155), (1740, 800), (1770, 420), (1810, 290)])}" fill="none" stroke="#8fd9f5" stroke-opacity=".16" stroke-width="1.1"/>
 <path d="{path([(2840, 1165), (2850, 700), (2860, 270)])}" fill="none" stroke="#8fd9f5" stroke-opacity=".16" stroke-width="1.1"/>
 <path d="{path([(3720, 1190), (3690, 900), (3560, 700), (3440, 560)])}" fill="none" stroke="#8fd9f5" stroke-opacity=".16" stroke-width="1.1"/>
 <path d="{path([(2580, 1030), (2760, 1035)])}" stroke="#cfefff" stroke-opacity=".5" stroke-width="2.4" stroke-linecap="round"/>
 <path d="{path([(3460, 1045), (3640, 1050)])}" stroke="#cfefff" stroke-opacity=".5" stroke-width="2.4" stroke-linecap="round"/>
 <path d="{MIRROR}" fill="#020203" stroke="#bfeaff" stroke-opacity=".6" stroke-width="1.3"/>
</g>
<!-- rim light -->
<path d="{TOPLINE}" fill="none" stroke="url(#rim)" stroke-width="5" opacity=".6" filter="url(#soft)"/>
<path d="{TOPLINE}" fill="none" stroke="url(#rim)" stroke-width="1.8" stroke-linejoin="round"/>
{wheel(FAX)}
{wheel(RAX)}
<!-- lamps -->
<path d="{HEADLAMP}" fill="#bfefff" opacity=".7" filter="url(#lamp)"/>
<path d="{HEADLAMP}" fill="#0c1216" stroke="#e9fbff" stroke-width="1.6"/>
<circle cx="{P(300, 965)[0]:.1f}" cy="{P(300, 965)[1]:.1f}" r="7.5" fill="#f4fdff"/>
<circle cx="{P(440, 1000)[0]:.1f}" cy="{P(440, 1000)[1]:.1f}" r="5" fill="#d7f5ff" opacity=".9"/>
<path d="{path([(55, 610), (140, 622), (235, 608)])}" fill="none" stroke="#f4fdff" stroke-width="3.2" stroke-linecap="round"/>
<path d="{path([(55, 610), (140, 622), (235, 608)])}" fill="none" stroke="#9fe9ff" stroke-width="9" opacity=".7" filter="url(#lamp)"/>
<path d="{TAILLAMP}" fill="#ff1c1c" opacity=".9" filter="url(#lamp)"/>
<path d="{TAILLAMP}" fill="#e3161c"/>
<path d="{path([(4585, 1070), (4670, 1040), (4740, 960)])}" fill="none" stroke="#ff8a7a" stroke-width="2" stroke-linecap="round"/>
<!-- tailpipe (near-side pair overlaps in profile) -->
<rect x="{ex:.1f}" y="{ey - 7:.1f}" width="34" height="14" rx="5" fill="#0a0c0e" stroke="#dfeaf0" stroke-width="1.5"/>
<!-- floor -->
<rect x="{X0 - 90}" y="{gy + 1:.1f}" width="{4798 * S + 180:.1f}" height="1.4" fill="url(#floor)"/>
<ellipse cx="{X0 + 2399 * S:.1f}" cy="{gy + 7:.1f}" rx="{2500 * S:.1f}" ry="5" fill="#7fdcff" opacity=".16" filter="url(#glow)"/>
<!-- wordmark -->
<text x="{W / 2 - 6}" y="572" text-anchor="end" font-family="Avenir Next, Helvetica Neue, Helvetica, Arial, sans-serif"
 font-size="27" font-weight="400" letter-spacing="15" fill="#eefaff">CAYENNE</text>
<text x="{W / 2 + 22}" y="572" font-family="Avenir Next, Helvetica Neue, Helvetica, Arial, sans-serif"
 font-size="27" font-weight="600" letter-spacing="15" fill="#e3161c">GTS</text>
"""


def png(svg_text, name):
    with open(os.path.join(HERE, name), "wb") as f:
        f.write(bytes(resvg_py.svg_to_bytes(svg_string=svg_text)))


splash = f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">\n{art()}</svg>\n'
with open(os.path.join(HERE, "splash-957gts.svg"), "w") as f:
    f.write(splash)
png(splash, "splash-957gts.png")

# early boot logo: same art, fitted to 1152x720 on pure black
k = 1100 / W
logo = (f'<svg xmlns="http://www.w3.org/2000/svg" width="1152" height="720" viewBox="0 0 1152 720">'
        f'<rect width="1152" height="720" fill="#000"/>'
        f'<g transform="translate({(1152 - W * k) / 2:.1f},{(720 - H * k) / 2:.1f}) scale({k:.4f})">{art()}</g></svg>')
png(logo, "logo-957gts.png")

if __name__ == "__main__":
    for n in ("splash-957gts.png", "logo-957gts.png"):
        assert os.path.getsize(os.path.join(HERE, n)) > 20000, n
    print("ok")
