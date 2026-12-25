#!/usr/bin/env python3
"""Draw this app's Play phone frames from the repo's own captures and copy.

Input: test/goldens/<capture>_<locale>.png, written by
test/screenshots_test.dart through the Generate store screenshots workflow.
Output: fastlane/metadata/android/<locale>/images/phoneScreenshots/N.png.
Copy: store/frames_copy.json, one block per locale, transcribed from the frames
this app shipped, so a translator can edit it without touching a renderer.

Run: python3 tools/store_frames.py
"""
import json
import os

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CAPTURES = os.path.join(ROOT, "test", "goldens")
# The copy is read from store/sheet_config.py, the same file the copy gates read.
CONFIG_PATH = os.path.join(ROOT, "store", "sheet_config.py")
OUT = os.path.join(ROOT, "fastlane", "metadata", "android")

W, H = 1080, 1920
BG_TOP = (59, 39, 119)
BG_BOTTOM = (50, 37, 91)
PILL = (255, 200, 60)
INK = (42, 27, 78)
WHITE = (255, 255, 255)
SUB = (195, 189, 219)
BEZEL = (24, 17, 46)

LATIN = os.path.join(ROOT, "assets", "fonts", "readex", "ReadexPro-%s.ttf")
ARABIC = os.path.join(ROOT, "assets", "fonts", "cairo", "Cairo-%s.ttf")
URDU = os.path.join(ROOT, "assets", "fonts", "almarai", "Almarai-%s.ttf")
RTL = {"ar", "ur"}
# The store directory names a locale by its full tag; the capture writes the
# short code the app's own Strings table uses.
CAPTURE_CODE = {"en-US": "en", "fr-FR": "fr", "ar": "ar", "id": "id",
                "tr-TR": "tr", "ur": "ur"}
# Cairo's files are variable faces whose default is 400, so a face called -Bold
# draws regular unless the axis is set. Same trap as the Nunito kit files.
WEIGHTS = {"Regular": 400, "Medium": 500, "SemiBold": 600, "Bold": 700}


def face(locale, weight, size):
    # Urdu draws in Almarai, not Cairo: Cairo renders ہ followed by ی as two
    # pieces, so سالگرہیں reads as if a space had been typed into it. ReadexPro
    # is not an option for Urdu at all - it has no ہ or ں and draws boxes.
    if locale == "ur":
        path = URDU % weight
    elif locale == "ar":
        path = ARABIC % weight
    else:
        path = LATIN % weight
    font = ImageFont.truetype(path, size)
    try:
        font.set_variation_by_axes([WEIGHTS[weight]])
    except Exception:
        pass
    return font


def rtl(locale):
    return dict(direction="rtl", language="ar") if locale in RTL else {}


def gradient(size):
    top, bottom = BG_TOP, BG_BOTTOM
    img = Image.new("RGB", size, top)
    draw = ImageDraw.Draw(img)
    for y in range(size[1]):
        t = y / max(1, size[1] - 1)
        draw.line([(0, y), (size[0], y)],
                  fill=tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)))
    return img


def wrap(text, font, width, locale):
    words, lines, line = text.split(), [], ""
    for word in words:
        candidate = (line + " " + word).strip()
        if font.getlength(candidate) <= width or not line:
            line = candidate
        else:
            lines.append(line)
            line = word
    if line:
        lines.append(line)
    return lines


def draw_pill(draw, label, locale):
    font = face(locale, "Bold", 34)
    width = int(font.getlength(label)) + 76
    height = 92
    x = (W - width) // 2
    y = 70
    draw.rounded_rectangle([x, y, x + width, y + height], radius=height // 2, fill=PILL)
    draw.text((W // 2, y + height // 2 - 4), label, font=font, fill=INK,
              anchor="mm", **rtl(locale))


def draw_copy(img, frame, locale):
    draw = ImageDraw.Draw(img)
    draw_pill(draw, frame["label"], locale)
    y = 200
    head_font = face(locale, "Bold", 74)
    # Advance by the face's own line box, not a guessed number: Cairo's ascender
    # and descender overflow an 84px step at 74px and the sub lands on top of
    # the headline's descenders in Arabic.
    head_ascent, head_descent = head_font.getmetrics()
    for line in wrap(frame["headline"], head_font, 950, locale):
        draw.text((W // 2, y), line, font=head_font, fill=WHITE, anchor="ma", **rtl(locale))
        y += head_ascent + head_descent + 6
    y += 6
    sub_font = face(locale, "Regular", 38)
    sub_ascent, sub_descent = sub_font.getmetrics()
    for line in wrap(frame["sub"], sub_font, 900, locale):
        draw.text((W // 2, y), line, font=sub_font, fill=SUB, anchor="ma", **rtl(locale))
        y += sub_ascent + sub_descent + 2
    return y


def draw_phone(img, capture_path, top):
    """The capture inside a rounded phone body that runs off the bottom edge."""
    shot = Image.open(capture_path).convert("RGB")
    width = 900
    height = H - top
    scale = width / shot.width
    shot = shot.resize((width, int(shot.height * scale)), Image.LANCZOS)
    if shot.height < height:
        height = shot.height
    shot = shot.crop((0, 0, width, min(height, shot.height)))

    body = Image.new("RGB", (width + 28, shot.height + 28), BEZEL)
    body.paste(shot, (14, 14))
    mask = Image.new("L", body.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, body.size[0] - 1, body.size[1] - 1],
                                          radius=64, fill=255)
    img.paste(body, ((W - body.size[0]) // 2, top), mask)


def load_config():
    """CONFIG from store/sheet_config.py, loaded by path so no package is needed."""
    import importlib.util
    spec = importlib.util.spec_from_file_location("sheet_config", CONFIG_PATH)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.CONFIG


def as_frame(f):
    """A config frame in the shape draw_copy() reads: one plain headline line."""
    lines = f["lines"]
    assert len(lines) == 1 and len(lines[0]) == 1, "draw_copy() draws one plain headline line"
    return {"capture": f["capture"], "label": f["pill"], "headline": lines[0][0][0], "sub": f["sub"]}


def main():
    frames = {loc: [as_frame(f) for f in block] for loc, block in load_config()["frames"].items()}
    written = 0
    for locale, block in frames.items():
        if locale.startswith("_"):
            continue
        out_dir = os.path.join(OUT, locale, "images", "phoneScreenshots")
        os.makedirs(out_dir, exist_ok=True)
        for index, frame in enumerate(block, 1):
            capture = os.path.join(CAPTURES, "%s_%s.png"
                                   % (frame["capture"], CAPTURE_CODE.get(locale, locale)))
            if not os.path.exists(capture):
                raise SystemExit("missing capture: %s" % capture)
            img = gradient((W, H))
            text_bottom = draw_copy(img, frame, locale)
            draw_phone(img, capture, max(390, text_bottom + 40))
            img.save(os.path.join(out_dir, "%d.png" % index), optimize=True)
            written += 1
        print("%s: %d frames" % (locale, len(block)))
    print("store frames: %d" % written)


if __name__ == "__main__":
    main()
