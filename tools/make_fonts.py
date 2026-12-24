"""Convert the Saira TTFs into Connect IQ bitmap fonts (.fnt + .png).

Usage: python3 tools/make_fonts.py      (needs Pillow)
Run again after changing a size or character set, or to add a screen size.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
TTF = ROOT / "tools" / "fonts"
CAPS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

# name: (source, size on a 260 px screen, characters)
FONTS = {
    "console_time": ("SairaSemiCondensed-Bold.ttf", 68, "0123456789:"),
    "console_date": ("SairaSemiCondensed-SemiBold.ttf", 19, " 0123456789" + CAPS),
    "console_value": ("SairaSemiCondensed-Bold.ttf", 21, "%-.0123456789"),
    "console_label": ("SairaSemiCondensed-SemiBold.ttf", 13, " " + CAPS),
}
SCREENS = {"resources": 260, "resources-round-454x454": 454}
SHEET_WIDTH = 512


def convert(name, source, size, chars, out):
    font = ImageFont.truetype(str(TTF / source), size)
    # Line height is the capital height plus 1 px each side for overshoot,
    # so TEXT_JUSTIFY_VCENTER centres on the visible glyphs.
    _, cap_top, _, cap_bottom = font.getbbox("H", anchor="ls")
    height = cap_bottom - cap_top + 2
    x = y = row = 0
    glyphs = []
    for char in chars:
        left, top, right, bottom = font.getbbox(char, anchor="ls")
        width, tall = max(right - left, 1), max(bottom - top, 1)
        if x + width > SHEET_WIDTH:
            x, y, row = 0, y + row + 1, 0
        glyphs.append((char, x, y, width, tall, left, top, round(font.getlength(char))))
        x += width + 1
        row = max(row, tall)
    sheet_height = y + row
    sheet = Image.new("L", (SHEET_WIDTH, sheet_height), 0)
    draw = ImageDraw.Draw(sheet)
    lines = [
        f'info face="{name}" size=-{size} bold=0 italic=0 charset="" unicode=1 stretchH=100 '
        "smooth=1 aa=1 padding=0,0,0,0 spacing=1,1 outline=0",
        f"common lineHeight={height} base={height - 1} scaleW={SHEET_WIDTH} scaleH={sheet_height} "
        "pages=1 packed=0 alphaChnl=1 redChnl=0 greenChnl=0 blueChnl=0",
        f'page id=0 file="{name}.png"',
        f"chars count={len(glyphs)}",
    ]
    for char, gx, gy, width, tall, left, top, advance in glyphs:
        draw.text((gx - left, gy - top), char, font=font, fill=255, anchor="ls")
        lines.append(
            f"char id={ord(char)} x={gx} y={gy} width={width} height={tall} "
            f"xoffset={left} yoffset={top - cap_top + 1} xadvance={advance} page=0 chnl=15"
        )
    out.mkdir(parents=True, exist_ok=True)
    sheet.save(out / f"{name}.png")
    (out / f"{name}.fnt").write_text("\n".join(lines) + "\n")
    print(f"{out.relative_to(ROOT)}/{name}: {size}px, line height {height}")


for folder, screen in SCREENS.items():
    for name, (source, size, chars) in FONTS.items():
        convert(name, source, round(size * screen / 260), chars, ROOT / folder / "fonts")
