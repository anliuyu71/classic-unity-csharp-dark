from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont


family = "Code Halfwidth Space"
glyph_order = [".notdef", "space", "middleDot"]
codepoints = {0x0020: "space", 0x00A0: "space", 0x00B7: "middleDot", 0x2E31: "middleDot"}
blank = TTGlyphPen(None).glyph()
dot = TTGlyphPen(None)
dot.moveTo((215, 295))
dot.lineTo((285, 295))
dot.lineTo((285, 365))
dot.lineTo((215, 365))
dot.closePath()

font = FontBuilder(1000, isTTF=True)
font.setupGlyphOrder(glyph_order)
font.setupCharacterMap(codepoints)
font.setupGlyf({".notdef": blank, "space": blank, "middleDot": dot.glyph()})
font.setupHorizontalMetrics({".notdef": (500, 0), "space": (500, 0), "middleDot": (500, 215)})
font.setupHorizontalHeader(ascent=880, descent=-120)
font.setupNameTable({
    "familyName": family,
    "styleName": "Regular",
    "uniqueFontIdentifier": "Code Halfwidth Space Regular 1.0",
    "fullName": family,
    "psName": "CodeHalfwidthSpace",
    "version": "Version 1.000",
})
font.setupOS2(sTypoAscender=880, sTypoDescender=-120, usWinAscent=880, usWinDescent=120)
font.setupPost(isFixedPitch=1)

output = ROOT / "assets" / "Code-Halfwidth-Space.ttf"
output.parent.mkdir(exist_ok=True)
font.save(output)
with TTFont(output) as check:
    assert check.getBestCmap() == codepoints
    assert all(check["hmtx"][glyph][0] == 500 for glyph in codepoints.values())
    assert check["head"].unitsPerEm == 1000
print(output)
