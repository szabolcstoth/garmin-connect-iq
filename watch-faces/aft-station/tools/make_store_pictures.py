"""Draw the store pictures of Aft Station into docs/.

Usage, from the watch face folder: python3 tools/make_store_pictures.py
Needs the packages in tools/requirements-dev.txt.
Run again after a change to the look, the readings or the list of watches. The
counts in the pictures come from the code and the manifest.

The pictures of the watch face itself are screenshots from the simulator, on the
fr965, cut to the round screen and converted to sRGB:
- tools/pictures/face.png: the normal screen
- tools/pictures/face-all-parts.png: with a heart rate, move strikes, notifications, a
  low battery and no phone, so that the guide can point at every part
Replace them when the look changes.
"""

import math
import re
import xml.etree.ElementTree as ET
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

FACE = Path(__file__).resolve().parent.parent
TTF = FACE / "tools" / "fonts"
SCREENSHOTS = FACE / "tools" / "pictures"
DOCS = FACE / "docs"

BLUE = "#0055AA"
ZONE_BLUE = "#0055FF"
SKY = "#55AAFF"
NAVY = "#000055"
CYAN = "#55AAAA"
GREEN = "#00AA00"
BRIGHT = "#00FF00"
DARK = "#005500"

SCALE = 3  # everything is drawn larger and then reduced, for smooth edges
ICON_SCALE = 8


class Canvas:
    """A picture with sizes given in the pixels of the finished file."""

    def __init__(self, width, height, background="black", scale=SCALE):
        self.size = (width, height)
        self.scale = scale
        self.image = Image.new("RGB", (width * scale, height * scale), background)
        self.draw = ImageDraw.Draw(self.image)

    def px(self, *values):
        return [value * self.scale for value in values]

    def frame(self, x, y, width, height, radius, line=5):
        self.draw.rounded_rectangle(
            self.px(x, y, x + width, y + height),
            radius * self.scale,
            outline=BLUE,
            width=line * self.scale,
        )

    def block(self, x, y, width, height, radius, colour):
        self.draw.rounded_rectangle(
            self.px(x, y, x + width, y + height), radius * self.scale, fill=colour
        )

    def circle(self, x, y, radius, colour, outline=None, line=0):
        self.draw.ellipse(
            self.px(x - radius, y - radius, x + radius, y + radius),
            fill=colour,
            outline=outline,
            width=line * self.scale,
        )

    def line(self, points, colour, width):
        self.draw.line(
            [tuple(self.px(*point)) for point in points],
            fill=colour,
            width=width * self.scale,
            joint="curve",
        )

    def text(self, x, y, text, size, colour, title=False):
        """Centre a text on x and y. Titles use the lettering of the time."""
        name = "Michroma.ttf" if title else "Roboto.ttf"
        font = ImageFont.truetype(str(TTF / name), size * self.scale)
        if not title:
            font.set_variation_by_axes([700, 100])  # weight, width
        self.draw.text(
            self.px(x, y),
            text,
            font=font,
            fill=colour,
            anchor="mm",
            stroke_width=round(size * self.scale * 0.03) if title else 0,
            stroke_fill=colour,
        )

    def screenshot(self, name, x, y, size):
        face = Image.open(SCREENSHOTS / name).convert("RGBA")
        face = face.resize((size * self.scale,) * 2, Image.LANCZOS)
        self.image.paste(face, tuple(self.px(x, y)), face)

    def finish(self, resample=Image.LANCZOS):
        return self.image.resize(self.size, resample)


def count_readings():
    code = (FACE / "source" / "Readings.mc").read_text()
    return len(re.findall(r"\bFIELD_\w+\s*=", code))


def count_ring_readings():
    code = (FACE / "source" / "Readings.mc").read_text()
    listed = re.search(r"const RING_FIELDS = \[(.*?)\]", code, re.DOTALL)[1]
    return len(re.findall(r"FIELD_\w+", listed))


def count_watches():
    return len(ET.parse(FACE / "manifest.xml").findall(".//{*}product"))


def save(image, name):
    path = DOCS / name
    image.save(path, optimize=True)
    print(f"docs/{name}: {path.stat().st_size / 1000:.0f} KB")


def make_cover():
    cover = Canvas(500, 500, background=NAVY)
    cover.circle(250, 250, 228, "black", outline=BLUE, line=5)
    cover.screenshot("face.png", 34, 34, 432)
    save(cover.finish(), "store-cover.png")


def make_hero_image():
    hero = Canvas(1440, 720)
    for i in range(16):
        y = 640 - i * 38
        hero.block(38, y, 26, 28, 4, GREEN if i < 11 else DARK)
        hero.block(1376, y, 26, 28, 4, SKY if i < 13 else NAVY)

    hero.frame(210, 70, 380, 66, 33)
    hero.text(400, 104, "DIGITAL WATCH FACE", 27, BRIGHT)
    hero.frame(100, 160, 600, 270, 56, 6)
    hero.text(400, 245, "AFT", 82, BRIGHT, title=True)
    hero.text(400, 350, "STATION", 82, BRIGHT, title=True)

    panels = (
        ("PANELS", 3, BRIGHT),
        ("READINGS", count_readings(), BRIGHT),
        ("WATCHES", count_watches(), SKY),
    )
    for i, (label, value, colour) in enumerate(panels):
        x = 100 + i * 205
        hero.frame(x, 454, 190, 132, 24)
        hero.text(x + 95, 454 + 132 * 0.27, label, 25, CYAN)
        hero.text(x + 95, 454 + 132 * 0.66, str(value), 54, colour)

    for i, colour in enumerate((ZONE_BLUE, GREEN, ZONE_BLUE, NAVY, NAVY)):
        hero.block(210 + i * 78, 612, 68, 24, 8, colour)

    hero.circle(748 + 290, 79 + 290, 299, "black", outline=BLUE, line=4)
    hero.screenshot("face.png", 748, 79, 580)
    save(hero.finish(), "store-hero-image.png")


def make_guide():
    guide = Canvas(1440, 720)
    size = 620
    left, top = 720 - size // 2, 360 - size // 2
    guide.circle(720, 360, size // 2 + 9, "black", outline=BLUE, line=4)
    guide.screenshot("face-all-parts.png", left, top, size)

    # The points are on the 260 px screen that the watch face is written for. The last
    # number moves a box up, to make room for the one below it.
    others = count_ring_readings() - 1
    notes = (
        ("left", 69, 50, "DATE", "day and month", 0),
        ("left", 27, 108, "TIME", "12 or 24 hours", 0),
        ("left", 12, 155, "LEFT RING", f"step goal or {others} others", 0),
        ("left", 70, 216.5, "HEART RATE ZONE", "zones 1 to 5", 34),
        ("left", 106.5, 245.5, "LOW BATTERY", "if not shown elsewhere", 0),
        ("right", 143, 25, "NOTIFICATIONS", "hidden if there are none", 0),
        ("right", 248, 95, "RIGHT RING", f"battery or {others} others", 0),
        (
            "right",
            224,
            175,
            "3 PANELS",
            f"{count_readings()} readings, or turned off",
            38,
        ),
        ("right", 180, 229.5, "MOVE REMINDER", "after sitting too long", 64),
        ("right", 153, 245.5, "NO PHONE", "while it is not connected", 0),
    )
    width, height = 330, 88
    for side, x, y, title, description, up in notes:
        x, y = left + x * size / 260, top + y * size / 260
        box = 24 if side == "left" else 1440 - 24 - width
        edge = box + width if side == "left" else box
        bend = x - 2.5 * up if side == "left" else x + 2.5 * up
        points = [(edge, y - up), (bend, y - up), (x, y)]
        guide.line(points, "black", 11)
        guide.line(points, CYAN, 4)
        guide.circle(x, y, 9, "black")
        guide.circle(x, y, 6, CYAN)
        y -= up
        guide.block(box, y - height / 2, width, height, 24, "black")
        guide.frame(box, y - height / 2, width, height, 24)
        guide.text(box + width / 2, y - 15, title, 31, BRIGHT)
        guide.text(box + width / 2, y + 20, description, 23, SKY)

    # Fewer colours, to stay under the store's limit of 150 KB.
    save(
        guide.finish().point(lambda v: round(round(v / 255 * 15) * 255 / 15)),
        "store-guide.png",
    )


def make_icons():
    """Draw the icon for the store on the watch, simpler than the cover."""
    icon = Canvas(128, 128, background=NAVY, scale=ICON_SCALE)
    icon.circle(64, 64, 54, BLUE)
    icon.circle(64, 64, 52.5, "black")

    def segment(start, end, colour):
        angles = [math.radians(start + (end - start) * i / 12) for i in range(13)]
        points = [(50, angle) for angle in angles]
        points += [(42, angle) for angle in reversed(angles)]
        icon.draw.polygon(
            [
                tuple(icon.px(64 + r * math.cos(a), 64 + r * math.sin(a)))
                for r, a in points
            ],
            fill=colour,
        )

    for i in range(9):
        start = 108 + i * 16
        segment(start + 1.5, start + 14.5, GREEN if i < 6 else DARK)
        start = 72 - (i + 1) * 16
        segment(start + 1.5, start + 14.5, SKY if i < 8 else NAVY)

    icon.block(27, 44, 74, 33, 8, BLUE)
    icon.block(29, 46, 70, 29, 6, "black")
    stroke = round(0.55 * ICON_SCALE)
    size, width = 10, 0
    while width <= 62 * ICON_SCALE:
        font = ImageFont.truetype(str(TTF / "Michroma.ttf"), size)
        x0, y0, x1, y1 = icon.draw.textbbox(
            (0, 0), "10:08", font=font, stroke_width=stroke
        )
        width = x1 - x0
        size += 2
    icon.draw.text(
        (64 * ICON_SCALE - (x0 + x1) / 2, 60.5 * ICON_SCALE - (y0 + y1) / 2),
        "10:08",
        font=font,
        fill=BRIGHT,
        stroke_width=stroke,
        stroke_fill=BRIGHT,
    )
    for i, colour in enumerate((ZONE_BLUE, GREEN, NAVY)):
        icon.block(37 + i * 19, 84, 16, 6, 2, colour)

    full = icon.finish(Image.BOX)
    save(full, "store-icon-24-bit.png")
    # MIP screens show 64 colours: each channel is 0, 85, 170 or 255.
    mip = full.point(lambda v: round(v / 85) * 85)
    save(mip.quantize(64, dither=Image.Dither.NONE), "store-icon-64-colours.png")


if __name__ == "__main__":
    make_cover()
    make_hero_image()
    make_guide()
    make_icons()
