"""Render the bitmap fonts, icons and launcher icon for every supported screen size.
Run: python3 tools/make_fonts.py

Sizes are given for the 260 pixel screen of the Forerunner 255 and scaled to the others.
The 260 set is in resources/, the others in resources-round-WxH/, which Garmin's compiler
picks by screen size."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
NUNITO = ROOT / "tools/font/Nunito.ttf"
PHOSPHOR = ROOT / "tools/font/phosphor"
# Screen width: launcher icon width
SCREENS = {260: 40, 218: 40, 240: 40, 280: 40, 360: 61, 390: 70, 416: 70, 454: 70, 466: 65}

LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyzÄÖÜäöüßàáâçèéêìíñòóôùúû"
DIGITS = "0123456789"
TEXT = " .,-/%" + DIGITS + LETTERS
# id: (file, pixel size at 260, weight, characters)
FONTS = {
    "TimeFont": ("time", 76, 500, DIGITS + ":"),
    "TopFont": ("top", 22, 500, TEXT),
    "MiddleFont": ("middle", 24, 500, TEXT),
    "RingFont": ("ring", 26, 500, DIGITS + ",-%"),
    "AlwaysOnFont": ("always_on", 76, 300, DIGITS + ":"),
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
ICON_FONTS = {"IconsOutline": ("icons_outline", "Phosphor-Bold.ttf"),
              "IconsSolid": ("icons_solid", "Phosphor-Fill.ttf")}


def write(out, name, face, size, img, base, height, rows):
    img.save(out / f"{name}.png")
    (out / f"{name}.fnt").write_text("\n".join([
        f'info face="{face}" size={size} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=1,1 outline=0',
        f"common lineHeight={height} base={base} scaleW={img.width} scaleH={img.height} pages=1 packed=0 alphaChnl=0 redChnl=0 greenChnl=0 blueChnl=0",
        f'page id=0 file="{name}.png"', f"chars count={len(rows)}", *rows]) + "\n")


def build_text(out, name, size, weight, chars):
    """Returns the distance from the top of the font to its baseline."""
    font = ImageFont.truetype(str(NUNITO), size)
    font.set_variation_by_axes([weight])
    boxes = {c: font.getbbox(c, anchor="ls") for c in chars}
    base = -min(b[1] for b in boxes.values())
    height = base + max(0, max(b[3] for b in boxes.values()))
    width, x, y, row_height, place = 256 if size < 80 else 512, 1, 1, 0, []
    for c, (l, t, r, b) in boxes.items():
        w, h = max(1, r - l), max(1, b - t)
        if x + w + 1 > width:
            x, y, row_height = 1, y + row_height + 1, 0
        place.append((c, x, y, w, h, l, t))
        x, row_height = x + w + 1, max(row_height, h)
    img = Image.new("L", (width, y + row_height + 1), 0)
    draw = ImageDraw.Draw(img)
    rows = []
    for c, px, py, w, h, l, t in place:
        draw.text((px - l, py - t), c, font=font, fill=255, anchor="ls")
        rows.append(f"char id={ord(c)} x={px} y={py} width={w} height={h} xoffset={l} "
                    f"yoffset={base + t} xadvance={round(font.getlength(c))} page=0 chnl=15")
    write(out, name, "Nunito", size, img, base, height, rows)
    return base


def build_icons(out, name, ttf, size):
    """Each icon is trimmed to its width and centered in a line as high as the size."""
    font = ImageFont.truetype(str(PHOSPHOR / ttf), size)
    img = Image.new("L", (256 if size < 28 else 512, size + 3), 0)
    x, rows = 1, []
    for char, code in ICONS.items():
        # Trim to the visible pixels; the font's own box includes side margins.
        cell = Image.new("L", (size * 2, size * 2), 0)
        ImageDraw.Draw(cell).text((size // 2, size * 3 // 2), chr(code), font=font, fill=255, anchor="ls")
        ink = cell.crop(cell.point(lambda v: 255 if v > 40 else 0).getbbox())
        w, h = ink.size
        img.paste(ink, (x, 1))
        rows.append(f"char id={ord(char)} x={x} y=1 width={w} height={h} xoffset=0 "
                    f"yoffset={(size - h) // 2} xadvance={w} page=0 chnl=15")
        x += w + 2
    write(out, name, "Phosphor", size, img, size, size, rows)


def build_launcher(out, size):
    big = Image.new("RGB", (size * 8, size * 8), "black")
    draw, inset, pen = ImageDraw.Draw(big), size * 0.6, round(size * 0.7)
    box = (inset, inset, size * 8 - inset, size * 8 - inset)
    draw.arc(box, 120, 420, fill="#555555", width=pen)
    draw.arc(box, 120, 324, fill="#55AAFF", width=pen)
    big.resize((size, size), Image.LANCZOS).save(out / "launcher_icon.png")


for screen, launcher in SCREENS.items():
    root = ROOT / ("resources" if screen == 260 else f"resources-round-{screen}x{screen}")
    fonts, drawables = root / "fonts", root / "drawables"
    fonts.mkdir(parents=True, exist_ok=True)
    drawables.mkdir(exist_ok=True)
    scaled = lambda size: round(size * screen / 260)

    bases = [build_text(fonts, name, scaled(size), weight, chars) for name, size, weight, chars in FONTS.values()]
    for name, ttf in ICON_FONTS.values():
        build_icons(fonts, name, ttf, scaled(ICON_SIZE))
    files = {**{i: f[0] for i, f in FONTS.items()}, **{i: f[0] for i, f in ICON_FONTS.items()}}
    (fonts / "fonts.xml").write_text("<!-- Made by tools/make_fonts.py -->\n<resources>\n    <fonts>\n" + "".join(
        f'        <font id="{i}" filename="{f}.fnt" antialias="true"/>\n' for i, f in files.items()) +
        f'    </fonts>\n    <jsonData id="FontMetrics">{bases + [scaled(ICON_SIZE)]}</jsonData>\n</resources>\n')
    build_launcher(drawables, launcher)
    (drawables / "drawables.xml").write_text(
        '<drawables>\n    <bitmap id="LauncherIcon" filename="launcher_icon.png"/>\n</drawables>\n')
    print(screen, bases)
