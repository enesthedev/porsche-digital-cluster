# Static mock of LeftDial/ChassisLevel.qml (same geometry constants) + message text, 490x490 on black.
import os, sys, math
from PIL import Image, ImageDraw, ImageFont
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../") + "/"
level, direction, text, out = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3], sys.argv[4]
K = 4
ACC, GREY, WHITE = (216, 27, 140), (58, 60, 66), (255, 255, 255)
im = Image.new("RGB", (490 * K, 490 * K), "black"); d = ImageDraw.Draw(im)
def line(x0, y0, x1, y1, w, c):
    d.line([(x0 * K, y0 * K), (x1 * K, y1 * K)], fill=c, width=int(w * K))
    for x, y in ((x0, y0), (x1, y1)):
        d.ellipse([(x - w / 2) * K, (y - w / 2) * K, (x + w / 2) * K, (y + w / 2) * K], fill=c)
cx, top, step = 245, 83, 26            # rung i (0 lowest) at y = top + (4 - i) * step
for i in range(5):
    y = top + (4 - i) * step
    if i == level:
        line(cx - 70, y, cx + 70, y, 5, WHITE)
    else:
        hw = 52 if i == 2 else 40   # normal level = longer reference rung
        line(cx - hw, y, cx + hw, y, 3, GREY)
if direction:
    phase = 0.45
    for side in (-1, 1):
        x = cx + side * 112
        for k in range(3):             # k = 0 is the tail, 2 the head, in travel direction
            y = 135 - direction * (k - 1) * 17 - direction * phase * 6
            a = [0.25, 0.55, 1.0][k]
            c = tuple(int(v * a) for v in ACC)
            line(x - 13, y + direction * 5, x, y - direction * 5, 4, c)
            line(x + 13, y + direction * 5, x, y - direction * 5, 4, c)
im = im.resize((490, 490), Image.LANCZOS); d = ImageDraw.Draw(im)
f = ImageFont.truetype(R + "fonts/RobotoClusterMedium.ttf", 33)
d.multiline_text((85 + 158, 224 + 90), text, font=f, fill=WHITE, anchor="mm", align="center", spacing=8)
im.save(out)
