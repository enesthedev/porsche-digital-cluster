# /// script
# dependencies = ["pillow"]
# ///
"""Cayenne 955 side view, white line art, for the air-suspension "raising / lowering" message.

Run:  uv run make_cayenne_chassis.py      (or any python3 with Pillow)
Writes ../cayenne_chassis.png (754x270 RGBA) and cayenne_chassis_preview.png (259x120).
All coordinates are in final-canvas pixels; drawing is supersampled SS times.
"""
import math
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw

W, H, SS = 754, 270, 4
WHITE = (255, 255, 255, 255)
MAIN, FINE = 7, 4                                 # the two stroke weights
GROUND = 259
FRONT_AXLE, REAR_AXLE, AXLE_Y = 172, 582, 202    # ~0.145 px/mm, 2855 mm wheelbase
TYRE_R, RIM_R, ARCH_R = 52, 31, 66               # centre-line radii
SILL_Y = 222
ARROW_X = 377


def cubic(p0, p1, p2, p3, n=40):
    return [tuple(
        (1 - t) ** 3 * a + 3 * (1 - t) ** 2 * t * b + 3 * (1 - t) * t * t * c + t ** 3 * d
        for a, b, c, d in zip(p0, p1, p2, p3)) for t in (i / n for i in range(1, n + 1))]


def arch(cx):
    """Wheel-arch arc from the rear base, over the top, to the front base."""
    a0 = math.asin((SILL_Y - AXLE_Y) / ARCH_R)
    n = 60
    return [(cx + ARCH_R * math.cos(a), AXLE_Y + ARCH_R * math.sin(a))
            for a in (a0 - (math.pi + 2 * a0) * i / n for i in range(n + 1))]


def body():
    p = [(104, SILL_Y), (74, SILL_Y)]
    p += cubic(p[-1], (58, 222), (50, 215), (48, 203))        # chin, approach angle
    p += cubic(p[-1], (45, 190), (45, 168), (49, 152))        # bumper face
    p += cubic(p[-1], (54, 132), (70, 116), (98, 107))        # rounded nose over the headlight
    p += cubic(p[-1], (130, 97), (170, 90), (200, 88))        # wing crest, peaking over the wheel
    p += cubic(p[-1], (214, 87), (224, 87), (234, 85))        # flattens into the cowl
    p += cubic(p[-1], (258, 68), (292, 41), (310, 28))        # windscreen
    p += cubic(p[-1], (320, 21), (334, 16), (354, 14))        # header
    p += cubic(p[-1], (440, 6), (560, 10), (646, 29))         # long roof with a coupe-like fall
    p += cubic(p[-1], (658, 31), (668, 33), (677, 35))        # spoiler lip
    p += [(672, 43)]
    p += cubic(p[-1], (688, 62), (698, 80), (704, 98))        # hatch glass
    p += cubic(p[-1], (709, 110), (711, 132), (711, 150))     # tailgate
    p += cubic(p[-1], (711, 156), (714, 158), (717, 160))     # bumper ledge
    p += cubic(p[-1], (719, 174), (719, 188), (717, 200))     # rear bumper
    p += cubic(p[-1], (715, 214), (706, 222), (690, SILL_Y))  # departure angle
    p += arch(REAR_AXLE) + arch(FRONT_AXLE)                   # rocker is the line between them
    return p


def glass():
    p = [(266, 90)]
    p += cubic(p[-1], (288, 73), (314, 51), (330, 40))        # A-pillar
    p += cubic(p[-1], (338, 34), (348, 31), (360, 30))
    p += cubic(p[-1], (440, 23), (540, 27), (602, 42))        # roof rail
    p += cubic(p[-1], (610, 44), (616, 47), (620, 53))
    p += [(641, 78)]                                          # thick D-pillar, glass tapers to a point
    p += cubic(p[-1], (645, 84), (641, 85), (633, 85))
    return p                                                  # closing edge = rising belt line


def render():
    img = Image.new("RGBA", (W * SS, H * SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    s = lambda pts: [(x * SS, y * SS) for x, y in pts]

    def stroke(pts, width, closed=False):                     # round joins and caps
        q = s(pts + pts[:1] if closed else pts)
        r = width * SS / 2
        d.line(q, fill=WHITE, width=round(width * SS))
        for x, y in q:
            d.ellipse([x - r, y - r, x + r, y + r], fill=WHITE)

    def ring(cx, r, width):
        o = r + width / 2
        d.ellipse(s([(cx - o, AXLE_Y - o), (cx + o, AXLE_Y + o)]), outline=WHITE, width=round(width * SS))

    stroke(body(), MAIN, closed=True)
    stroke(glass(), FINE, closed=True)
    stroke([(416, 26), (416, 88)], FINE)                      # B-pillar
    stroke([(528, 28), (531, 86)], FINE)                      # C-pillar
    # shoulder line: front wing, through the door handles, to the tail lamp
    stroke([(238, 118)] + cubic((238, 118), (360, 113), (560, 108), (684, 112)), FINE)
    stroke([(62, 143)] + cubic((62, 143), (70, 125), (92, 116), (112, 116))
           + cubic((112, 116), (102, 131), (82, 141), (62, 143)), FINE)           # headlight
    stroke([(706, 104), (696, 104)] + cubic((696, 104), (686, 106), (684, 134), (694, 140))
           + [(711, 140)], FINE)                                                  # tail lamp
    for cx in (FRONT_AXLE, REAR_AXLE):
        ring(cx, TYRE_R, MAIN)
        ring(cx, RIM_R, FINE)
        ring(cx, 7, FINE)
        for k in range(5):                                    # five-spoke hint
            a = -math.pi / 2 + k * 2 * math.pi / 5
            stroke([(cx + 9 * math.cos(a), AXLE_Y + 9 * math.sin(a)),
                    (cx + RIM_R * math.cos(a), AXLE_Y + RIM_R * math.sin(a))], FINE)
    for tip, sign in ((127, 1), (205, -1)):                   # up / down arrows
        stroke([(ARROW_X, tip + sign * 32), (ARROW_X, tip)], MAIN)
        stroke([(ARROW_X - 18, tip + sign * 18), (ARROW_X, tip), (ARROW_X + 18, tip + sign * 18)], MAIN)

    ground = Image.new("RGBA", img.size, (0, 0, 0, 0))        # one thin line, fading at both ends
    ImageDraw.Draw(ground).line(s([(14, GROUND + 4), (740, GROUND + 4)]), fill=WHITE, width=FINE * SS)
    ramp = Image.new("L", (W, 1))
    ramp.putdata([round(255 * min(1, (x - 14) / 90, (740 - x) / 90)) if 14 <= x <= 740 else 0 for x in range(W)])
    ground.putalpha(ImageChops.multiply(ground.getchannel("A"), ramp.resize(img.size)))
    img.alpha_composite(ground)
    return img.resize((W, H), Image.LANCZOS)


if __name__ == "__main__":
    here = Path(__file__).resolve().parent
    icon = render()
    assert icon.size == (754, 270) and icon.mode == "RGBA"
    assert icon.getpixel((0, 0))[3] == 0, "corner must stay transparent"
    assert icon.getpixel((300, 170))[3] == 0, "body side must stay unfilled"
    icon.save(here.parent / "cayenne_chassis.png")
    preview = Image.new("RGBA", (259, 120), (0x0B, 0x0D, 0x10, 255))
    small = icon.resize((259, round(259 * H / W)), Image.LANCZOS)
    preview.alpha_composite(small, (0, (120 - small.height) // 2))
    preview.save(here / "cayenne_chassis_preview.png")
