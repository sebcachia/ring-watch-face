"""Render Nunito Medium into Connect IQ bitmap fonts (.fnt + .png) and the launcher icon.
Run: python3 tools/make_fonts.py"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
TTF = ROOT / "tools/font/Nunito.ttf"
OUT = ROOT / "resources/fonts"
LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyzÄÖÜäöüßàáâçèéêìíñòóôùúû"
DIGITS = "0123456789"
TEXT = " .,-/%" + DIGITS + LETTERS
# name: (pixel size, characters)
FONTS = {
    "time": (76, DIGITS + ":"),
    "top": (22, TEXT),
    "middle": (24, TEXT),
    "ring": (26, DIGITS + ",-%"),
}

# Phosphor icons by DataType number in source/Settings.mc. The number is the character.
ICON_SIZE = 24
ICONS = {
    "1": 0xEA88,  # steps: footprints
    "2": 0xE2DE,  # body battery: lightning
    "3": 0xE2A8,  # heart rate: heart
    "4": 0xE0C2,  # watch battery: battery-high
    "5": 0xE242,  # calories: fire
    "6": 0xE316,  # distance: map-pin
    "7": 0xECBE,  # floors: steps (a staircase)
    "8": 0xE74E,  # stress: brain
}

def build_icons(name, ttf):
    """Each icon is trimmed to its width and centered in a line ICON_SIZE high."""
    font = ImageFont.truetype(str(ROOT / "tools/font/phosphor" / ttf), ICON_SIZE)
    img = Image.new("L", (256, ICON_SIZE + 2), 0)
    x, rows = 1, []
    for char, code in ICONS.items():
        # Trim to the visible pixels; the font's own box includes side margins.
        cell = Image.new("L", (ICON_SIZE * 2, ICON_SIZE * 2), 0)
        ImageDraw.Draw(cell).text((ICON_SIZE // 2, ICON_SIZE * 3 // 2), chr(code), font=font, fill=255, anchor="ls")
        ink = cell.crop(cell.point(lambda v: 255 if v > 40 else 0).getbbox())
        w, h = ink.size
        img.paste(ink, (x, 1))
        rows.append(f"char id={ord(char)} x={x} y=1 width={w} height={h} xoffset=0 "
                    f"yoffset={(ICON_SIZE - h) // 2} xadvance={w} page=0 chnl=15")
        x += w + 2
    write(name, "Phosphor", ICON_SIZE, img, ICON_SIZE, ICON_SIZE, rows)

def build(name, size, chars):
    font = ImageFont.truetype(str(TTF), size)
    font.set_variation_by_axes([500])
    boxes = {c: font.getbbox(c, anchor="ls") for c in chars}
    base = -min(b[1] for b in boxes.values())
    height = base + max(0, max(b[3] for b in boxes.values()))
    width, x, y, rowh, place = 256, 1, 1, 0, []
    for c, (l, t, r, b) in boxes.items():
        w, h = max(1, r - l), max(1, b - t)
        if x + w + 1 > width:
            x, y, rowh = 1, y + rowh + 1, 0
        place.append((c, x, y, w, h, l, t))
        x, rowh = x + w + 1, max(rowh, h)
    img = Image.new("L", (width, y + rowh + 1), 0)
    draw = ImageDraw.Draw(img)
    rows = []
    for c, px, py, w, h, l, t in place:
        draw.text((px - l, py - t), c, font=font, fill=255, anchor="ls")
        rows.append(f"char id={ord(c)} x={px} y={py} width={w} height={h} xoffset={l} "
                    f"yoffset={base + t} xadvance={round(font.getlength(c))} page=0 chnl=15")
    write(name, "Nunito", size, img, base, height, rows)

def write(name, face, size, img, base, height, rows):
    img.save(OUT / f"{name}.png")
    (OUT / f"{name}.fnt").write_text("\n".join([
        f'info face="{face}" size={size} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=1,1 outline=0',
        f"common lineHeight={height} base={base} scaleW={img.width} scaleH={img.height} pages=1 packed=0 alphaChnl=0 redChnl=0 greenChnl=0 blueChnl=0",
        f'page id=0 file="{name}.png"', f"chars count={len(rows)}", *rows]) + "\n")
    print(name, "base", base, "height", height)

for n, (s, c) in FONTS.items():
    build(n, s, c)
build_icons("icons_outline", "Phosphor-Bold.ttf")
build_icons("icons_solid", "Phosphor-Fill.ttf")

big = Image.new("RGB", (320, 320), "black")
d = ImageDraw.Draw(big)
d.arc((24, 24, 296, 296), 120, 420, fill="#555555", width=28)
d.arc((24, 24, 296, 296), 120, 324, fill="#55AAFF", width=28)
big.resize((40, 40), Image.LANCZOS).save(ROOT / "resources/drawables/launcher_icon.png")
