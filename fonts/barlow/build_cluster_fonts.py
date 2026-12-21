#!/usr/bin/env python3
"""Derive the cluster fonts from stock Barlow (OFL 1.1, no Reserved Font Name).

Usage: python build_cluster_fonts.py <src dir with Barlow-*.ttf> <out dir>   (needs fonttools)

Why patch instead of shipping stock files (Qt 5.12 QML has no OpenType-feature API):
  1. digits -> tabular glyphs (tnum baked into cmap) so speed/odo don't jitter
  2. vertical metrics = DejaVu Sans (the font the layouts were tuned for), so every
     baseline stays exactly where it was
  3. one family name per weight, so selection never depends on Qt's weight matching
  4. adds U+2103/U+2109 (the QML uses a literal degree-Celsius sign)
"""
import sys, os
from fontTools.ttLib import TTFont
from fontTools.ttLib.tables._g_l_y_f import Glyph, GlyphComponent

ASC, DESC = 928, -236  # DejaVu Sans hhea 1901/-483 @2048 -> 1000 upm
WEIGHTS = {"Light": "Barlow Cluster Light", "Regular": "Barlow Cluster",
           "Medium": "Barlow Cluster Medium", "SemiBold": "Barlow Cluster SemiBold"}
DIGITS = "zero one two three four five six seven eight nine".split()

def composite(font, name, parts):
    hmtx, x, g = font["hmtx"], 0, Glyph()
    g.numberOfContours, g.components = -1, []
    for p in parts:
        c = GlyphComponent(); c.glyphName, c.x, c.y, c.flags = p, x, 0, 0x4
        g.components.append(c); x += hmtx[p][0]
    font["glyf"][name] = g          # also appends to the glyph order
    hmtx[name] = (x, hmtx[parts[0]][1])

src, out = sys.argv[1], sys.argv[2]
for w, family in WEIGHTS.items():
    f = TTFont(os.path.join(src, "Barlow-%s.ttf" % w))
    composite(f, "uni2103", ["degree", "C"]); composite(f, "uni2109", ["degree", "F"])
    for t in f["cmap"].tables:
        for i, d in enumerate(DIGITS):
            t.cmap[0x30 + i] = d + ".tf"
        t.cmap[0x2103], t.cmap[0x2109] = "uni2103", "uni2109"
    hh, o = f["hhea"], f["OS/2"]
    hh.ascent, hh.descent, hh.lineGap = ASC, DESC, 0
    o.sTypoAscender, o.sTypoDescender, o.sTypoLineGap = ASC, DESC, 0
    o.usWinAscent, o.usWinDescent = max(o.usWinAscent, ASC), max(o.usWinDescent, -DESC)
    o.usWeightClass, o.fsSelection, f["head"].macStyle = 400, 0x40, 0
    nm = f["name"]
    nm.names = [r for r in nm.names if r.nameID not in (16, 17, 21, 22, 25)]
    ps = family.replace(" ", "")
    for r in nm.names:
        new = {1: family, 2: "Regular", 3: ps + "-patched", 4: family, 6: ps}.get(r.nameID)
        if new: r.string = new
    f.save(os.path.join(out, ps + ".ttf"))
    print("wrote", ps + ".ttf")
