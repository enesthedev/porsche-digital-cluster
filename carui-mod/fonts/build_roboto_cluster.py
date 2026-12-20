"""Roboto Cluster: Roboto Flex (OFL, github.com/googlefonts/roboto-flex), the closest free lookalike to Porsche Next,
pinned to static instances at width 85 / opsz 24 and made cluster-ready the same way as Saira Cluster: one family
name per weight at weight class 400 (Qt 5.12 picks a file by family name, never by font.weight), and vertical
metrics that keep the cap-height centre and line box exactly where Saira Cluster (= Barlow Cluster metrics) put them,
so no layout offset moves. Roboto's digits are already tabular; GPOS kern stays (Qt 5.12's HarfBuzz applies it right).

    uv run -q --with fonttools python fonts/build_roboto_cluster.py "<path>/RobotoFlex[GRAD,opsz,slnt,wdth,wght].ttf"
"""
import os, sys
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

SRC = sys.argv[1]
HERE = os.path.dirname(os.path.abspath(__file__))
REF = TTFont(os.path.join(HERE, "BarlowClusterMedium.ttf"))     # Saira Cluster carries these same metrics
RU = REF["head"].unitsPerEm
SAIRA_CAP = 688 / 1000                                            # Saira Semi Condensed cap height / em
for weight, wght in (("Medium", 500), ("SemiBold", 600), ("Bold", 700)):
    src = TTFont(SRC)
    loc = {a.axisTag: a.defaultValue for a in src["fvar"].axes}   # pin every parametric axis too: a fully static font
    loc.update(wght=wght, wdth=85, opsz=24)
    f = instantiateVariableFont(src, loc, updateFontNames=False)
    upm, os2 = f["head"].unitsPerEm, f["OS/2"]
    # same line box as Saira, shifted so the cap centre lands where Saira's did (Roboto caps are ~3% taller)
    shift = round((os2.sCapHeight / upm - SAIRA_CAP) / 2 * upm)
    asc = round(REF["hhea"].ascent / RU * upm) + shift
    box = round((REF["hhea"].ascent - REF["hhea"].descent) / RU * upm)
    win = (round(REF["OS/2"].usWinAscent / RU * upm) + shift, round(REF["OS/2"].usWinDescent / RU * upm) - shift)
    f["hhea"].ascent, f["hhea"].descent, f["hhea"].lineGap = asc, asc - box, 0
    os2.sTypoAscender, os2.sTypoDescender, os2.sTypoLineGap = asc, asc - box, 0
    os2.usWinAscent, os2.usWinDescent = win
    os2.usWeightClass = 400
    os2.fsSelection = (os2.fsSelection & ~0b100001) | 0b1000000                       # REGULAR, not BOLD/ITALIC
    f["head"].macStyle = 0
    fam = f"Roboto Cluster {weight}"
    name = f["name"]
    for rec in list(name.names):
        if rec.nameID in (16, 17, 21, 22, 25) or rec.nameID > 255: name.removeNames(nameID=rec.nameID)
    for nid, val in ((1, fam), (2, "Regular"), (3, fam.replace(" ", "") + "-Regular"), (4, fam), (6, fam.replace(" ", "") + "-Regular")):
        name.setName(val, nid, 3, 1, 0x409); name.setName(val, nid, 1, 0, 0)
    if "STAT" in f: del f["STAT"]
    cm, hm = f.getBestCmap(), f["hmtx"]
    assert all(ord(c) in cm for c in "çğıİöşüÇĞÖŞÜ°"), "Turkish / degree glyph missing"
    assert len({hm[cm[ord(c)]][0] for c in "0123456789"}) == 1, "digits not tabular"
    assert "fvar" not in f and "gvar" not in f
    f.save(os.path.join(HERE, f"RobotoCluster{weight}.ttf"))
    print(fam, "asc", asc, "desc", asc - box, "cap", os2.sCapHeight, "digit", hm[cm[ord("0")]][0], "/", upm)
