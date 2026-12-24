#!/usr/bin/env python3
from pathlib import Path
import math
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
LOGO_PATH = ROOT / "store_assets" / "logo_master.png"
FONTS_DIR = ROOT / "assets" / "fonts"
OUT_DIR = ROOT / "store_assets"

CANVAS_W = 1024
CANVAS_H = 500

BG_COLOR = (242, 243, 238)
INK_PRIMARY = (29, 40, 35)
INK_SECONDARY = (81, 101, 91)
INK_TERTIARY = (114, 133, 123)
ACCENT = (44, 70, 59)

VARIANTS = {
    "en": {
        "output": OUT_DIR / "feature_graphic_en.png",
        "title": "Páramo",
        "subtitle_lines": [
            "Take a breath before",
            "opening your apps.",
        ],
        "meta": "100% offline  ·  No ads  ·  Private by design",
    },
    "es": {
        "output": OUT_DIR / "feature_graphic_es.png",
        "title": "Páramo",
        "subtitle_lines": [
            "Respira antes de",
            "abrir tus apps.",
        ],
        "meta": "100% local  ·  Sin anuncios  ·  Privado",
    },
    "pt": {
        "output": OUT_DIR / "feature_graphic_pt.png",
        "title": "Páramo",
        "subtitle_lines": [
            "Respire antes de",
            "abrir seus apps.",
        ],
        "meta": "100% local  ·  Sem anúncios  ·  Privado",
    },
}


def build_paper_background(logo: Image.Image) -> Image.Image:
    """Tile a clean watercolor paper swatch from the top-left of the master logo."""
    bg = Image.new("RGB", (CANVAS_W, CANVAS_H), BG_COLOR)
    patch = logo.crop((20, 20, 340, 180))
    pw, ph = patch.size

    tile = Image.new("RGB", (pw * 2, ph * 2))
    tile.paste(patch, (0, 0))
    tile.paste(patch.transpose(Image.Transpose.FLIP_LEFT_RIGHT), (pw, 0))
    tile.paste(patch.transpose(Image.Transpose.FLIP_TOP_BOTTOM), (0, ph))
    tile.paste(
        patch.transpose(Image.Transpose.FLIP_LEFT_RIGHT).transpose(
            Image.Transpose.FLIP_TOP_BOTTOM
        ),
        (pw, ph),
    )

    for y in range(0, CANVAS_H, tile.height):
        for x in range(0, CANVAS_W, tile.width):
            bg.paste(tile, (x, y))
    return bg


def smoothstep(t: float) -> float:
    t = max(0.0, min(1.0, t))
    return t * t * (3.0 - 2.0 * t)


def make_left_fade_mask(width: int, height: int, fade_px: int) -> Image.Image:
    """Create an alpha mask that softly fades the left edge of the artwork."""
    mask = Image.new("L", (width, height), 255)
    pixels = mask.load()
    for x in range(fade_px):
        alpha = round(255 * smoothstep(x / fade_px))
        for y in range(height):
            pixels[x, y] = alpha
    return mask


def render_variant(logo: Image.Image, variant: dict) -> None:
    canvas = build_paper_background(logo)

    # Frame the watercolor illustration slightly larger than height to fill the right cleanly.
    art_size = 560
    art = logo.resize((art_size, art_size), Image.Resampling.LANCZOS)
    art_y = -48
    art_x = CANVAS_W - art_size + 36
    mask = make_left_fade_mask(art_size, art_size, fade_px=170)
    canvas.paste(art, (art_x, art_y), mask)

    draw = ImageDraw.Draw(canvas)

    font_title = ImageFont.truetype(str(FONTS_DIR / "PlusJakartaSans-SemiBold.ttf"), 78)
    font_sub = ImageFont.truetype(str(FONTS_DIR / "PlusJakartaSans-Regular.ttf"), 30)
    font_meta = ImageFont.truetype(str(FONTS_DIR / "PlusJakartaSans-Medium.ttf"), 19)

    margin_x = 76
    title_y = 128

    draw.text((margin_x, title_y), variant["title"], font=font_title, fill=INK_PRIMARY)

    # Subtle mineral hairline divider matching MistPalette aesthetic.
    line_y = title_y + 108
    draw.line([(margin_x, line_y), (margin_x + 48, line_y)], fill=ACCENT, width=3)

    sub_y = line_y + 24
    line_height = 41
    for idx, line in enumerate(variant["subtitle_lines"]):
        draw.text((margin_x, sub_y + idx * line_height), line, font=font_sub, fill=INK_SECONDARY)

    meta_y = 382
    draw.text((margin_x, meta_y), variant["meta"], font=font_meta, fill=INK_TERTIARY)

    variant["output"].parent.mkdir(parents=True, exist_ok=True)
    canvas.convert("RGB").save(variant["output"], format="PNG", optimize=True)
    print(f"Saved {variant['output']} ({CANVAS_W}x{CANVAS_H} RGB)")


def main() -> None:
    logo = Image.open(LOGO_PATH).convert("RGB")
    for variant in VARIANTS.values():
        render_variant(logo, variant)


if __name__ == "__main__":
    main()
