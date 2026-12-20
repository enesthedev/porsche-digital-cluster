#!/usr/bin/env python3
"""OEM+ icon set for the cluster.

GLYPHS (bottom of file): the telltale / info set. PNG exactly 96 px HIGH and cropped to the ink (ink touches all
four edges), width following the glyph, transparent, pure WHITE glyph. QML gives each row ONE height and the width
follows the art (Icon.aspect). One stroke weight on screen for every glyph at the same displayed height (the stroke is
divided by the fit factor); SMALL lists the glyphs QML shows lower than their row, whose stroke is thickened to match.
Round caps and joins, ISO 2575 shapes. QML tints them with ColorOverlay. A contact sheet goes to
oem/icons/_contact.png (ISO colours, 96 / 56 / 44 px high).

Sources: every GLYPHS body is drawn here (own work, no licence restriction) after the ISO 2575 / ISO 7000 forms as
Porsche draws them on the current Cayenne / 911 clusters (filled P/! in a ring, solid oil-can, open beam lamps).
Checked and NOT used: Wikimedia Commons "Dashboard SVG icons" (e.g. A08 Parking lights.svg by Ehsnils) is
CC BY-SA 3.0 and drawn as fills; adopting it would put this file under share-alike for no visible gain.

ICONS: the older pre-coloured 48x40-grid set (144x120 PNG), kept only for names GLYPHS does not
cover (*_red, trip_*, check_* ...) because the QML still loads them.

    uv run --with resvg-py --with pillow python oem/gen_icons.py
"""
import os
import resvg_py

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "icons")
RED, AMBER, GREEN, BLUE, WHITE = "#ff3b30", "#ffb000", "#34d058", "#3d8bff", "#f4f5f7"

def mirror(s): return f'<g transform="translate(48,0) scale(-1,1)">{s}</g>'
def dot(x, y, r): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{{c}}" stroke="none"/>'

LAMP = '<path d="M27 8 Q24.5 20 27 32 Q44 32 44 20 Q44 8 27 8Z"/>'            # headlamp, lens to the left
WAVE = '<path d="M{x} 6 q-4 4.7 0 9.3 q4 4.7 0 9.3 q-4 4.7 0 9.3"/>'
ARCS = '<path d="M{a} {t} A{r} {r} 0 0 0 {a} {b}"/><path d="M{c} {t} A{r} {r} 0 0 1 {c} {b}"/>'
BRAKE = '<circle cx="24" cy="20" r="11"/>' + ARCS.format(a=13.4, c=34.6, t=7.4, b=32.6, r=16.5)
BANG = '<path d="M24 13.5 V21.5"/>' + dot(24, 26.2, 1.7)
ARROW = '<path d="M4 20 L22 5 V13 H44 V27 H22 V35Z" fill="{c}" stroke="none"/>'
OILCAN = ('<path d="M13 {y} H23 L26 {y3} H31 L41 {ys} L44.5 {ys2} L33 {yb} H13Z"/><path d="M13 {yh} H7.5 V{yh2} H10"/>'
          '<path d="M15.5 {yc} H21.5 M18.5 {yc} V{y}"/>')
OIL = (OILCAN.format(y=19, y3=22, ys=15, ys2=17, yb=30, yh=21.5, yh2=16.5, yc=14.5)
       + '<path d="M44.5 21.5 C46.4 24.3 46.4 26.8 44.5 26.8 C42.6 26.8 42.6 24.3 44.5 21.5Z" fill="{c}" stroke="none"/>')
PUMP = ('<rect x="10" y="7" width="17" height="27" rx="2"/><rect x="13.6" y="10.6" width="9.8" height="6.8" rx="0.8" fill="{c}" stroke="none"/>'
        '<path d="M7 34 H30"/><path d="M27 16 H30 Q33 16 33 19 V27.5 a2.6 2.6 0 0 0 5.2 0 V15.5 L34.5 10.5"/>')
BATT = ('<rect x="7" y="12" width="34" height="20" rx="2"/><path d="M12.5 12 V8.5 H18.5 V12 M29.5 12 V8.5 H35.5 V12"/>'
        '<path d="M12.5 21.5 H18.5 M29.5 21.5 H35.5 M32.5 18.5 V24.5" stroke-width="2.2"/>')
CRUISE = ('<path d="M12.7 30.5 A13 13 0 1 1 35.3 30.5"/><path d="M24 24 L30.5 15.5"/>' + dot(24, 24, 2.4)
          + '<path d="M5 4 L11 10"/><path d="M13.6 12.6 L7.2 11.4 L12.4 6.2Z" fill="{c}"/>')
TRIANGLE = '<path d="M24 5.5 L42.5 34.5 H5.5Z"/><path d="M24 15.5 V24.5"/>' + dot(24, 29.3, 1.7)
WRENCH = ('<path d="M33.5 6.5 a8 8 0 1 0 6 9.8 l-5.4 1.5 l-4 -4 l1.5 -5.4"/><path d="M26.5 17.5 L9 33.5" stroke-width="5.4"/>')
TPMS = ('<path d="M12.5 6 Q5 20 12.5 31 H35.5 Q43 20 35.5 6"/><path d="M9.5 35.5 H38.5" stroke-dasharray="0.1 5.7"/>'
        '<path d="M24 10.5 V20.5"/>' + dot(24, 25.5, 1.7))

ICONS = {
    # ---- telltales -------------------------------------------------------------------------
    "lamp_side":   (GREEN, (lambda h: h + mirror(h))(
        '<path d="M15 11 V29 Q23.5 29 23.5 20 Q23.5 11 15 11Z"/><path d="M11 14 L4.5 11.5 M11 20 H4 M11 26 L4.5 28.5"/>')),
    "lamp_low":    (GREEN, LAMP + '<path d="M20 8.5 L5 13 M20 15.5 L5 20 M20 22.5 L5 27 M20 29.5 L5 34"/>'),
    "lamp_high":   (BLUE,  LAMP + '<path d="M20 9 H5 M20 14.5 H5 M20 20 H5 M20 25.5 H5 M20 31 H5"/>'),
    "brake_park":  (RED,   BRAKE + '<path d="M20.5 26.5 V13.5 H25 a3.75 3.75 0 0 1 0 7.5 H20.5"/>'),
    "brake_sys":   (RED,   BRAKE + BANG),
    "brake_pad":   (AMBER, '<circle cx="24" cy="20" r="11"/>'
                           + ARCS.format(a=13.4, c=34.6, t=7.4, b=32.6, r=16.5).replace('/>', ' stroke-dasharray="3.2 4.6"/>')),
    "oil_red":     (RED,   OIL),
    "psm_off":     (AMBER, '<g stroke-width="2.2"><path d="M8 17 V6 H12 a3 3 0 0 1 0 6 H8"/>'
                           '<path d="M26.6 7.8 Q25.4 6 23.4 6 Q20.4 6 20.4 8.7 Q20.4 10.9 23.6 11.5 Q26.9 12.1 26.9 14.4 Q26.9 17 23.6 17 Q21.3 17 20 15.2"/>'
                           '<path d="M31.5 17 V6 L36 12.5 L40.5 6 V17"/>'
                           '<ellipse cx="11.5" cy="28.5" rx="3.6" ry="5.5"/><path d="M20.5 34 V23 H27 M20.5 28.3 H25.5 M32.5 34 V23 H39 M32.5 28.3 H37.5"/></g>'),
    "cruise_standby": (WHITE, CRUISE),
    # ---- warning-card extras ---------------------------------------------------------------
    "warning_red":   (RED,   TRIANGLE),
    "warning_amber": (AMBER, TRIANGLE),
    "washer":      (AMBER, '<path d="M5 31 Q24 19 43 31 L39.5 13 Q24 5.5 8.5 13Z"/><path d="M24 30 V20" stroke-dasharray="0.1 4.6"/>'
                           '<path d="M24 19 Q18 14 14.5 15.5 M24 19 Q30 14 33.500 15.5" stroke-dasharray="0.1 4.6"/>'),
    "tpms":        (AMBER, TPMS),
    "key":         (WHITE, '<circle cx="13" cy="20" r="7.5"/><path d="M20.5 20 H43 M36 20 V26 M41.5 20 V25"/>' + dot(11, 20, 1.6)),
    "child_lock":  (WHITE, '<rect x="10" y="18" width="28" height="18" rx="2.5"/><path d="M16 18 V13 a8 8 0 0 1 16 0 V18"/>' + dot(24, 26, 2.2) + '<path d="M24 27 V31"/>'),
    "child_unlock": (WHITE, '<rect x="10" y="18" width="28" height="18" rx="2.5"/><path d="M16 18 V13 a8 8 0 0 1 15.4 -3"/>' + dot(24, 26, 2.2) + '<path d="M24 27 V31"/>'),
    # ---- gauge / info icons (white, red when hot) -------------------------------------------
    "fuel_white":      (WHITE, PUMP),
    "battery_white":   (WHITE, BATT),
    "frost":           (WHITE, ''.join(f'<g transform="rotate({a} 24 20)"><path d="M24 5 V35 M24 10.5 L20 6.8 M24 10.5 L28 6.8 M24 29.5 L20 33.2 M24 29.5 L28 33.2"/></g>'
                                       for a in (0, 60, 120))),
    "chassis":         (WHITE, '<path d="M24 4 V10 M24 30 V36"/><rect x="17" y="10" width="14" height="9" rx="1.5"/>'
                               '<path d="M19 19 V22 L29 24.5 L19 27 L29 29.500 V30" stroke-width="2.2"/>'),
    "trip_clock":      (WHITE, '<circle cx="24" cy="20" r="14"/><path d="M24 11.500 V20 L30 24"/>'),
    "trip_road":       (WHITE, '<path d="M15 5 L7 35 M33 5 L41 35"/><path d="M24 6 V12 M24 17 V23 M24 28 V34"/>'),
    "trip_speed":      (WHITE, '<path d="M9.900 30 A16 16 0 1 1 38.100 30"/><path d="M24 23 L32 13.500"/>' + dot(24, 23, 2.6)
                               + '<path d="M11.500 22 H14 M24 10.500 V13 M34 22 H36.500" stroke-width="2.2"/>'),
    "check_on":        (WHITE, '<rect x="10" y="6" width="28" height="28" rx="3"/><path d="M16.500 20.500 L22 26 L32 14.500" stroke-width="3"/>'),
    "check_off":       ("#8b8e96", '<rect x="10" y="6" width="28" height="28" rx="3"/>'),
}

os.makedirs(OUT, exist_ok=True)
for name, (colour, body) in ICONS.items():
    box = ('width="120" height="120" viewBox="4 0 40 40"' if name.startswith("check_")
           else 'width="144" height="120" viewBox="0 0 48 40"')
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" {box}>'
           f'<g fill="none" stroke="{colour}" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round">'
           f'{body.replace("{c}", colour)}</g></svg>')
    with open(os.path.join(OUT, name + ".png"), "wb") as f:
        f.write(bytes(resvg_py.svg_to_bytes(svg_string=svg)))
print(len(ICONS), "icons ->", OUT)


# ============================ 96x96 white glyph set ==========================================
def fdot(x, y, r): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="#fff" stroke="none"/>'
def flip(s): return f'<g transform="translate(96,0) scale(-1,1)">{s}</g>'

G_LAMP = '<path d="M52 24 Q48 48 52 72 Q84 72 84 48 Q84 24 52 24Z"/>'      # headlamp, lens to the left
WAVE = '<path d="M27 24 q-6 8 0 16 q6 8 0 16 q-6 8 0 16"/>'   # fog wave, exactly as tall as the lens (24..72)
G_RING = ('<circle cx="48" cy="48" r="26"/>'                                # brake drum + shoes
          '<path d="M22.2 22.2 A36.5 36.5 0 0 0 22.2 73.8"/><path d="M73.8 22.2 A36.5 36.5 0 0 1 73.8 73.8"/>')
G_THERMO = '<path d="M48 13 V56 M48 22 H60 M48 34 H60"/>' + fdot(48, 59, 8)
def car(body):   # SUV side view, nose to the left; the mask keeps the wheels clear of the sill
    return ('<mask id="w"><rect width="96" height="96" fill="white" stroke="none"/><circle cx="30" cy="71" r="12.500" fill="black" stroke="none"/>'
            '<circle cx="64" cy="71" r="12.500" fill="black" stroke="none"/></mask>'
            f'<path d="{body}" mask="url(#w)"/>' + fdot(30, 71, 8.5) + fdot(64, 71, 8.5))

GLYPHS = {   # name: (contact-sheet colour, svg body on a 96x96 grid)
    # ISO 2575 seat belt as on current Porsche clusters: seated figure seen from the front (filled head and torso),
    # the shoulder belt running across the chest from the right shoulder to the left hip, the lap belt as a bar
    # across the hips, then the two legs. The mask opens a gap either side of the strap so it reads small.
    "belt":      (RED, '<mask id="bm"><rect width="96" height="96" fill="white" stroke="none"/>'
                       '<path d="M71 19 L23 67" stroke="black" stroke-width="13"/></mask>'
                       + fdot(48, 15, 9.5) + '<path d="M38 30 Q48 26 58 30 L65 58 H31 Z" fill="#fff" mask="url(#bm)"/>'
                       '<path d="M71 19 L25 65" stroke-width="5"/>'
                       '<path d="M21 73 L27 68 H69 L75 73"/><path d="M38 70 L36 86 M58 70 L60 86"/>'),
    "handbrake": (RED, G_RING + '<path d="M42 61 V35 H50 a7.5 7.5 0 0 1 0 15 H42"/>'),
    "brake":     (RED, G_RING + '<path d="M48 34 V50"/>' + fdot(48, 60.5, 3.9)),
    # oil pressure, traced from the Porsche telltale (991/992/E3 clusters): a long low can, the handle as an open
    # parallelogram swept up to the left, a T lid, a notch in the top line where the thin double-line spout starts,
    # the spout climbing to the right to a hooked tip, and one drop under the tip. ~2.6:1 like the original.
    "oil":       (RED, '<path d="M24 41 L7 34.500 V42.500 L24 48.500"/><path d="M24 41 V66 H60 L77.500 45.500 L90.500 41"/>'
                       '<path d="M24 43.500 H51.500 L54.500 48.500 L88.500 36.500 L90.500 41"/><path d="M31.500 34.500 H46.500 M39 34.500 V43.500"/>'
                       '<path d="M91 47 C94.600 52.500 95.200 57 91 57 C86.800 57 87.400 52.500 91 47 Z" fill="#fff" stroke="none"/>'),
    # oil temperature: the same can as "oil", the thermometer standing in it in place of the lid
    "oil_temp":  (WHITE, '<path d="M24 41 L7 34.500 V42.500 L24 48.500"/><path d="M24 41 V66 H60 L77.500 45.500 L90.500 41"/>'
                         '<path d="M24 43.500 H29 M53 46 L54.500 48.500 L88.500 36.500 L90.500 41"/>'
                         '<path d="M41 6 V50 M41 14 H52 M41 26 H52"/>' + fdot(41, 53, 8)
                         + '<path d="M91 47 C94.600 52.500 95.200 57 91 57 C86.800 57 87.400 52.500 91 47 Z" fill="#fff" stroke="none"/>'),
    "battery":   (RED, '<rect x="14" y="32" width="68" height="38" rx="4"/>'
                       '<path d="M24 32 V25 H36 V32 M60 32 V25 H72 V32"/>'
                       '<path d="M24 51 H36 M60 51 H72 M66 45 V57" stroke-width="5"/>'),
    # position lamps as Porsche draws them: two almond lenses (flat-ish outer face, full inner bulge) with a clear gap,
    # three long rays fanning out of each outer face
    "park":      (GREEN, (lambda h: h + flip(h))(
        '<path d="M38.500 35.800 Q35.700 48 38.500 60.200 Q46 57.400 46 48 Q46 38.600 38.500 35.800Z"/>'
        '<path d="M33.300 40.500 L27.600 37.900 M32.900 48 H26.800 M33.300 55.500 L27.600 58.100"/>')),
    # beam rays stay inside the lens height, so all four lamps share one lens size at one row height
    "lowbeam":   (GREEN, G_LAMP + '<path d="M40 27 L13 35 M40 39 L13 47 M40 51 L13 59 M40 63 L13 71"/>'),
    "highbeam":  (BLUE,  G_LAMP + '<path d="M40 26 H13 M40 37 H13 M40 48 H13 M40 59 H13 M40 70 H13"/>'),
    # fog lamps on the beam lens (one lens for all four lamps): front rays slope down (ISO), rear rays level, wave as
    # tall as the lens
    "fog_front": (GREEN, G_LAMP + '<path d="M40 29 L13 37 M40 44 L13 52 M40 59 L13 67"/>' + WAVE),
    "fog_rear":  (AMBER, flip(G_LAMP + '<path d="M40 32 H13 M40 48 H13 M40 64 H13"/>' + WAVE)),
    # turn signal as on the 957/958/991 clusters: solid arrow, ~90 deg head as tall as the glyph, a thick shaft
    # (~40 % of the head) about as long as the head, corners just softened by a thin round-joined outline
    "turn_left": (GREEN, '<path d="M14 48 L48 16 V35 H90 V61 H48 V80Z" fill="#fff" stroke-width="4"/>'),
    "turn_right": (GREEN, flip('<path d="M14 48 L48 16 V35 H90 V61 H48 V80Z" fill="#fff" stroke-width="4"/>')),
    "abs":       (AMBER, G_RING + '<g stroke-width="4.4" stroke-linecap="butt" stroke-linejoin="miter">'
                         '<path d="M30 57 L34 39 L38 57 M31.500 51 H36.500"/>'
                         '<path d="M43.500 57 V39 H48 Q51.500 39 51.500 43.500 Q51.500 48 48 48 H43.500 M48 48 Q52 48 52 52.500 Q52 57 48 57 H43.500"/>'
                         '<path d="M65 42 Q64 39 61 39 Q57.500 39 57.500 43 Q57.500 47 61 48 Q65 49 65 53 Q65 57 61 57 Q58 57 57 54"/></g>'),
    # airbag, OEM filled figure: big head, thick torso, thigh, belt line, small bag with the column dash
    "airbag":    (RED, fdot(40, 26, 14.500) + fdot(76, 20, 11) + '<path d="M89 37 L96 33"/>'
                       '<path d="M70 44 L56 66" stroke-width="11"/><path d="M47 54 L58 84" stroke-width="5"/>'
                       '<path d="M38 60 L22 82" stroke-width="9"/>'),
    "engine":    (AMBER, '<path d="M30 22 H54 M42 22 V34"/><path d="M12 38 V58 M12 48 H26"/>'
                         '<path d="M26 34 H62 L70 42 H74 V36 H84 V68 H74 V62 H70 L62 70 H38 L30 62 H26Z"/>'),
    # telltale: waves 84 wide, ticks 15, bulb r 9 so it is not the lightest glyph in the footer
    "coolant":   (RED, '<path d="M48 13 V56 M48 22 H63 M48 34 H63"/>' + fdot(48, 59, 9)
                       + '<path d="M6 62 q8 6 16 0 M74 62 q8 6 16 0"/>'
                       '<path d="M6 78 q7 6 14 0 t14 0 t14 0 t14 0 t14 0 t14 0"/>'),
    # the gauge twins (coolant_temp*) keep the narrower pre-round-2 art; coolant_gauge.png itself is unused
    "coolant_gauge": (WHITE, G_THERMO + '<path d="M12 62 q7 6 14 0 M70 62 q7 6 14 0"/>'
                             '<path d="M12 78 q6 6 12 0 t12 0 t12 0 t12 0 t12 0 t12 0"/>'),
    "fuel":      (AMBER, '<rect x="22" y="13" width="34" height="70" rx="4"/><path d="M15 83 H63"/>'
                         '<rect x="30" y="22" width="18" height="16" rx="2" fill="#fff" stroke="none"/>'
                         '<path d="M56 40 H61 Q67 40 67 46 V66 a6 6 0 0 0 12 0 V36 L70 24"/>'),
    # PSM: ISO stability-control symbol, the car from behind as a solid silhouette (rear window cut out, two tyres)
    # over two S-shaped skid tracks. No "OFF" text: it would be ~9 px high in a 38 px icon.
    "psm":       (AMBER, '<mask id="pw"><rect x="-20" y="-20" width="140" height="140" fill="white" stroke="none"/>'
                         '<path d="M35 22 H61 L64 30 H32 Z" fill="black" stroke="black" stroke-width="2"/></mask>'
                         '<path d="M33 14 H63 Q67.500 14 69 18.500 L73 30 H80 Q86 30 86 36 V50 Q86 54 82 54 H14 Q10 54 10 50 V36 Q10 30 16 30 H23 L27 18.500 Q28.500 14 33 14 Z" '
                         'fill="#fff" stroke="none" mask="url(#pw)"/>'
                         '<rect x="14" y="50" width="16" height="13" rx="3" fill="#fff" stroke="none"/><rect x="66" y="50" width="16" height="13" rx="3" fill="#fff" stroke="none"/>'
                         '<path d="M22 70 C5 75 39 81 22 86 M74 70 C57 75 91 81 74 86"/>'),
    "cruise":    (GREEN, '<g transform="translate(3,1)"><path d="M33.200 74 A24 24 0 1 1 74.800 74"/><path d="M54 62 L65 47"/>'
                         + fdot(54, 62, 5.5) + '<path d="M11.500 19.500 L21 29"/>'
                         '<path d="M31 39 L27.400 22.600 L14.600 35.400Z" fill="#fff" stroke-width="3"/></g>'),
    # service: solid open-end spanner at 45 deg, head up-right, square-bottomed jaw cut along the handle axis, round
    # handle end. userSpaceOnUse keeps the mask region from clipping the handle end.
    "service":   (AMBER, '<mask id="sp" maskUnits="userSpaceOnUse" x="-20" y="-20" width="140" height="140"><rect x="-20" y="-20" width="140" height="140" fill="white" stroke="none"/>'
                         '<rect x="0" y="-6.5" width="40" height="13" rx="1.5" transform="translate(62 34) rotate(-45)" fill="black" stroke="none"/></mask>'
                         '<g mask="url(#sp)"><circle cx="62" cy="34" r="20" fill="#fff" stroke="none"/>'
                         '<path d="M22 74 L54 42" stroke-width="14"/></g>'),
    # door open, as the Porsche door display draws it: the car from above, nose up, glass outlined, the driver's door
    # swung out from its front hinge with a gap left in the body side
    "door":      (AMBER, '<mask id="dm"><rect width="96" height="96" fill="white" stroke="none"/>'
                         '<rect x="18" y="40" width="14" height="19" fill="black" stroke="none"/></mask>'
                         '<path d="M38 12 Q50 9.5 62 12 Q72 14 72 24 V76 Q72 85 62 86 H38 Q28 85 28 76 V24 Q28 14 38 12Z" mask="url(#dm)"/>'
                         '<path d="M35.5 35 Q50 29.5 64.5 35 M37.5 70 Q50 73 62.5 70" stroke-width="5"/>'
                         '<path d="M28 38 L11 55"/><path d="M21.5 20 V30 M78.5 20 V30 M21.5 68 V78 M78.5 68 V78"/>'),
    "hood":      (AMBER, car('M13 56 V69 H82 V53 Q82 50 80 49 L70 29 H38 L28 48 L13 33')),
    "tailgate":  (AMBER, car('M82 57 V69 H12 V52 L28 48 L38 29 H70 L84.500 17.500')),
    "temp_out":  (WHITE, '<path d="M34 52 V20 a8 8 0 0 1 16 0 V52 a14 14 0 1 1 -16 0Z"/>' + fdot(42, 63.5, 6.5)
                         + '<path d="M42 40 V60" stroke-width="4.5"/><path d="M62 20 H72 M62 32 H72 M62 44 H72"/>'),
    # power steering (EPS) as Porsche draws it: thick rim, filled hub pad with a centre hole, filled wedge "!" as tall
    # as the wheel. No second slot under the hub: hole + slot reads as a face at 42 px.
    "steering":  (AMBER, '<mask id="sw"><rect x="-20" y="-20" width="160" height="140" fill="black" stroke="none"/>'
                         '<circle cx="44" cy="48" r="34" fill="white" stroke="none"/>'
                         '<circle cx="44" cy="51" r="4.500" fill="black" stroke="none"/></mask>'
                         '<path d="M8 49 Q44 29 80 49 L78 60 Q61 58 55 69 L53 84 H35 L33 69 Q27 58 10 60Z" fill="#fff" stroke="none" mask="url(#sw)"/>'
                         '<circle cx="44" cy="48" r="36.500" stroke-width="8"/>'
                         '<path d="M94 9 H106 L103 63 H97Z" fill="#fff" stroke-width="2"/>' + fdot(100, 79, 7.5)),
    # tyre pressure: tyre section with the tread under it, "!" inside
    "tpms":      (AMBER, '<path d="M26 14 Q10 42 26 68 H70 Q86 42 70 14"/><path d="M20 80 H76" stroke-dasharray="0.1 11.2"/>'
                         '<path d="M48 26 V47"/>' + fdot(48, 57.5, 4)),
}

H, SS = 96, 4          # PNG height (= ink height), supersample
W = 7.25               # stroke on the 96-high tight PNG: 2.87 px in a 38 px row, 2.57 px in a 34 px row
SMALL = {"oil": 28 / 38, "park": 30 / 34}   # glyphs QML shows lower than their row (QML height / row height); stroke thickened to compensate

# park lamp: Porsche Design System "sidelights" (24-grid fill, oem/pds/) instead of our art; a same-colour outline
# of PDS_E px (on the 96-high PNG) gives its 1-px PDS lines about our weight. @E@ is filled in per render.
import re
PDS_E = 2.2
GLYPHS["park"] = (GLYPHS["park"][0], '<g transform="scale(4)" fill="#fff" stroke="#fff" stroke-width="@E@">' +
                  re.search(r"<svg[^>]*>(.*)</svg>", open(os.path.join(HERE, "pds", "sidelights.svg")).read(), re.S).group(1) + '</g>')
SMALL.pop("park", None)

_bbox = {}
def _ink(name):
    # ink box of the raw art on the 96 grid (k = 1); measured in a wider box so art past 0..96 (steering) isn't clipped
    if name not in _bbox:
        from PIL import Image
        import io
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="640" height="480" viewBox="-20 -12 160 120">'
               f'<g fill="none" stroke="#fff" stroke-width="0.5" stroke-linecap="round" stroke-linejoin="round">'
               f'{GLYPHS[name][1]}</g></svg>').replace("@E@", "0.125")
        a = Image.open(io.BytesIO(bytes(resvg_py.svg_to_bytes(svg_string=svg)))).getchannel("A")
        l, t, r, b = a.point(lambda v: 255 if v > 40 else 0).getbbox()      # 4x render, quarter-px bbox
        _bbox[name] = (l / 4 - 20, t / 4 - 12, r / 4 - 20, b / 4 - 12)
    return _bbox[name]

def glyph_png(name, px=H, colour="#ffffff", rel=None):      # px = output HEIGHT = ink height
    # render at SS x with a margin, trim to the alpha box, scale to px high: the PNG is the ink box, no padding
    from PIL import Image
    import io
    l, t, r, b = _ink(name)
    w = (PDS_E if "@E@" in GLYPHS[name][1] else W) / (rel or SMALL.get(name, 1.0))   # stroke in PNG px at H
    k = (H - w) / max(1, b - t)
    m = 12                                                   # margin so nothing is clipped before the trim
    cw, ch = (r - l) * k + w + 2 * m, H + 2 * m
    s = SS * px / H
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{round(cw * s)}" height="{round(ch * s)}" viewBox="0 0 {cw:.3f} {ch}">'
           f'<g transform="translate({cw / 2:.3f} {ch / 2}) scale({k:.4f}) translate({-(l + r) / 2} {-(t + b) / 2})">'
           f'<g fill="none" stroke="#fff" stroke-width="{w / k:.3f}" stroke-linecap="round" stroke-linejoin="round">'
           f'{GLYPHS[name][1]}</g></g></svg>').replace("@E@", f"{w / k / 4:.4f}").replace("#fff", colour)
    im = Image.open(io.BytesIO(bytes(resvg_py.svg_to_bytes(svg_string=svg)))).convert("RGBA")
    im = im.crop(im.getchannel("A").point(lambda a: 255 if a >= 128 else 0).getbbox())      # trim at the half-covered edge
    im = im.resize((max(1, round(im.width * px / im.height)), px), Image.LANCZOS)
    out = io.BytesIO(); im.save(out, "PNG"); return out.getvalue()

for name in GLYPHS:
    with open(os.path.join(OUT, name + ".png"), "wb") as f:
        f.write(glyph_png(name))
# outer-gauge icons: white and red twins of the standard glyphs (ArcGauge swaps the image, no overlay)
for out, g, c in (("oil_temp_red", "oil_temp", RED), ("coolant_temp", "coolant_gauge", WHITE), ("coolant_temp_red", "coolant_gauge", RED)):
    with open(os.path.join(OUT, out + ".png"), "wb") as f:
        f.write(glyph_png(g, colour=c))
print(len(GLYPHS), "glyphs ->", OUT)

try:    # contact sheet: ISO colour at 96 / 56 / 44 px high, labelled with the width at 56
    import io
    from PIL import Image, ImageDraw
    cols, cw, ch = 6, 420, 140
    names = list(GLYPHS)
    sheet = Image.new("RGB", (cols * cw, ((len(names) + cols - 1) // cols) * ch), (0, 0, 0))
    d = ImageDraw.Draw(sheet)
    for i, n in enumerate(names):
        x, y = (i % cols) * cw + 14, (i // cols) * ch + 10
        white = Image.open(os.path.join(OUT, n + ".png")).convert("RGBA")
        l, t, r, b = white.getchannel("A").point(lambda a: 255 if a > 40 else 0).getbbox()
        assert white.size[1] == H and l <= 1 and t <= 1 and white.size[0] - r <= 1 and H - b <= 1, (n, l, t, r, b)
        ox = 0
        for px in (96, 56, 44):
            a = Image.open(io.BytesIO(glyph_png(n, px, GLYPHS[n][0]))).convert("RGBA")
            sheet.paste(a, (x + ox, y + 96 - px), a)
            ox += a.size[0] + 10
        d.text((x, y + 104), f"{n}  {round(white.size[0] * 56 / H)}x56", fill=(170, 174, 184))
    sheet.save(os.path.join(OUT, "_contact.png"))
except ImportError:
    pass
