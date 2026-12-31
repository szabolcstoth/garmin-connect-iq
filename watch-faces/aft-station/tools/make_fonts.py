"""Convert Michroma and Roboto into the bitmap fonts (.fnt + .png) of Aft Station.

Usage, from the watch face folder: python3 tools/make_fonts.py
Needs the packages in tools/requirements-dev.txt.
Run again after changing a font below, or to add a screen size.

Michroma stands in for Microgramma Bold Extended, the lettering of the film
consoles, which has no free version. Michroma has no bold, so it is thickened
here. Both fonts are under the SIL Open Font License, see tools/fonts.
"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

FACE = Path(__file__).resolve().parent.parent
TTF = FACE / "tools" / "fonts"
CAPS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
DIGITS = "0123456789"

# cap: height of a capital on a 260 px screen, stretch: horizontal scale,
# embolden: added stroke on each side as a part of the capital height.
FONTS = {
    "console_time": {
        "ttf": "Michroma.ttf",
        "cap": 36,
        "embolden": 0.045,
        "chars": DIGITS + ":",
    },
    "console_date": {
        "ttf": "Roboto.ttf",
        "weight": 600,
        "cap": 10,
        "stretch": 1.15,
        "chars": " +" + DIGITS + CAPS,
    },
    "console_value": {
        "ttf": "Roboto.ttf",
        "weight": 700,
        "cap": 15,
        "chars": "%-.°h:" + DIGITS,
    },
    "console_label": {
        "ttf": "Roboto.ttf",
        "weight": 700,
        "cap": 9,
        "chars": " " + CAPS,
    },
}
SCREENS = {"resources": 260} | {
    f"resources-round-{size}x{size}": size
    for size in (218, 240, 280, 360, 390, 416, 454, 466)
}
# Rounding to whole pixels makes these too wide for the tightest panels.
CAPS_OVERRIDE = {
    ("console_value", 218): 12,
    ("console_value", 360): 20,
    ("console_value", 466): 26,
}
SHEET_WIDTH = 512
OVERSAMPLE = 8
MARGIN = 4  # px around a glyph while drawing it


def load(ttf, size, weight):
    font = ImageFont.truetype(str(TTF / ttf), size)
    if weight:
        font.set_variation_by_axes([weight, 100])  # weight, width
    return font


def cap_height(font):
    _, top, _, bottom = font.getbbox("H", anchor="ls")
    return bottom - top


def convert(name, out, cap, ttf, chars, weight=None, stretch=1.0, embolden=0.0):
    stroke = round(cap * OVERSAMPLE * embolden)
    size = 200 * (cap * OVERSAMPLE - 2 * stroke) / cap_height(load(ttf, 200, weight))
    font = load(ttf, round(size), weight)
    spacing = stroke * 1.2

    glyphs = []
    for char in chars:
        advance = font.getlength(char) + spacing
        width = round(advance * stretch / OVERSAMPLE) + 2 * MARGIN
        large = Image.new(
            "L", (round(width * OVERSAMPLE / stretch), (cap + 2 * MARGIN) * OVERSAMPLE)
        )
        ImageDraw.Draw(large).text(
            (
                MARGIN * OVERSAMPLE / stretch + spacing / 2,
                (MARGIN + cap) * OVERSAMPLE - stroke,
            ),
            char,
            font=font,
            fill=255,
            anchor="ls",
            stroke_width=stroke,
            stroke_fill=255,
        )
        glyph = large.resize((width, cap + 2 * MARGIN), Image.BOX)
        box = glyph.getbbox() or (MARGIN, MARGIN, MARGIN + 1, MARGIN + 1)
        glyphs.append(
            (
                char,
                glyph.crop(box),
                box[0] - MARGIN,
                box[1] - MARGIN,
                round(advance * stretch / OVERSAMPLE),
            )
        )

    # Line height is the capital height plus 1 px each side for overshoot,
    # so TEXT_JUSTIFY_VCENTER centres on the visible glyphs.
    x = y = row = 0
    placed = []
    for char, glyph, left, top, advance in glyphs:
        if x + glyph.width > SHEET_WIDTH:
            x, y, row = 0, y + row + 1, 0
        placed.append((char, glyph, x, y, left, top, advance))
        x += glyph.width + 1
        row = max(row, glyph.height)
    sheet = Image.new("L", (SHEET_WIDTH, y + row))
    lines = [
        (
            f'info face="{name}" size=-{round(size / OVERSAMPLE)} bold=0 italic=0 charset="" unicode=1 '
            "stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=1,1 outline=0"
        ),
        (
            f"common lineHeight={cap + 2} base={cap + 1} scaleW={SHEET_WIDTH} scaleH={sheet.height} "
            "pages=1 packed=0 alphaChnl=1 redChnl=0 greenChnl=0 blueChnl=0"
        ),
        f'page id=0 file="{name}.png"',
        f"chars count={len(placed)}",
    ]
    for char, glyph, gx, gy, left, top, advance in placed:
        sheet.paste(glyph, (gx, gy))
        lines.append(
            f"char id={ord(char)} x={gx} y={gy} width={glyph.width} height={glyph.height} "
            f"xoffset={left} yoffset={top + 1} xadvance={advance} page=0 chnl=15"
        )
    out.mkdir(parents=True, exist_ok=True)
    sheet.save(out / f"{name}.png")
    (out / f"{name}.fnt").write_text("\n".join(lines) + "\n")
    print(f"{out.relative_to(FACE)}/{name}: capitals {cap}px")


for folder, screen in SCREENS.items():
    for name, spec in FONTS.items():
        cap = CAPS_OVERRIDE.get((name, screen), round(spec["cap"] * screen / 260))
        spec = dict(spec, cap=cap)
        convert(name, FACE / folder / "fonts", **spec)
