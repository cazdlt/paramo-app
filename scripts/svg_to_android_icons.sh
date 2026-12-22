#!/bin/bash

set -euo pipefail

DEFAULT_INPUT="store_assets/logo_master.png"
DEFAULT_RES_DIR="android/app/src/main/res"
DEFAULT_STORE_DIR="store_assets"
DEFAULT_LOGO_OUT="logo.png"

INPUT_FILE="$DEFAULT_INPUT"
RES_DIR="$DEFAULT_RES_DIR"
STORE_DIR="$DEFAULT_STORE_DIR"
LOGO_OUT="$DEFAULT_LOGO_OUT"
STORE_ONLY=false
POSITIONAL_INPUT_SET=false

usage() {
    cat <<'EOF'
Usage: ./scripts/svg_to_android_icons.sh [input_image] [options]

Generates Play Store and Android launcher icons from a square raster master
(PNG/JPG, default: store_assets/logo_master.png) or SVG (rendered via macOS
Quick Look). Produces circular mipmaps, a 72dp/108dp safe-zone adaptive
foreground with seamless parallax bleed, and a full-bleed 512x512 Play Store
icon.

Options:
  --res-dir <dir>    Android res output directory (default: android/app/src/main/res)
  --store-dir <dir>  Play Store asset output directory (default: store_assets)
  --logo-out <path>  Root preview logo path (default: logo.png)
  --store-only       Only generate <store-dir>/icon_512.png
  -h, --help         Show this help message

Outputs:
  - <store-dir>/icon_512.png (512x512, full-bleed square, 8-bit/channel RGBA)
  - <logo-out> (512x512 circular PNG)
  - <res-dir>/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png (circular)
  - <res-dir>/drawable/ic_launcher_{background,foreground}.png (432x432 adaptive)
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --res-dir)
            [[ $# -ge 2 ]] || { echo "Error: --res-dir requires a path."; exit 1; }
            RES_DIR="$2"
            shift 2
            ;;
        --store-dir)
            [[ $# -ge 2 ]] || { echo "Error: --store-dir requires a path."; exit 1; }
            STORE_DIR="$2"
            shift 2
            ;;
        --logo-out)
            [[ $# -ge 2 ]] || { echo "Error: --logo-out requires a path."; exit 1; }
            LOGO_OUT="$2"
            shift 2
            ;;
        --store-only)
            STORE_ONLY=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        -*)
            echo "Unknown option: $1"
            usage
            exit 1
            ;;
        *)
            if [[ "$POSITIONAL_INPUT_SET" = true ]]; then
                echo "Error: Unexpected extra argument '$1'."
                usage
                exit 1
            fi
            INPUT_FILE="$1"
            POSITIONAL_INPUT_SET=true
            shift
            ;;
    esac
done

if [[ ! -f "$INPUT_FILE" ]]; then
    echo "Error: Input file '$INPUT_FILE' not found."
    exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
    echo "Error: 'python3' with Pillow (PIL) is required."
    exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

MASTER_PNG="$INPUT_FILE"
LOWER_INPUT="$(printf '%s' "$INPUT_FILE" | tr '[:upper:]' '[:lower:]')"

if [[ "$LOWER_INPUT" == *.svg ]]; then
    if ! command -v qlmanage >/dev/null 2>&1; then
        echo "Error: 'qlmanage' is required to render SVG inputs on macOS."
        exit 1
    fi
    cp "$INPUT_FILE" "$TMP_DIR/square.svg"
    python3 - "$TMP_DIR/square.svg" <<'PY'
import re, sys

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    svg = f.read()

def strip_rect_radius(match):
    tag = match.group(0)
    tag = re.sub(r'\s+rx="[^"]*"', '', tag)
    tag = re.sub(r'\s+ry="[^"]*"', '', tag)
    return tag

square_svg, _ = re.subn(r'<rect\b[^>]*>', strip_rect_radius, svg, count=1)
with open(path, "w", encoding="utf-8") as f:
    f.write(square_svg)
PY
    qlmanage -t -s 1024 -o "$TMP_DIR" "$TMP_DIR/square.svg" >/dev/null 2>&1
    MASTER_PNG="$TMP_DIR/square.svg.png"
    if [[ ! -f "$MASTER_PNG" ]]; then
        echo "Error: qlmanage failed to render '$INPUT_FILE'."
        exit 1
    fi
fi

python3 - "$MASTER_PNG" "$RES_DIR" "$STORE_DIR" "$LOGO_OUT" "$STORE_ONLY" <<'PY'
import os
import sys
from PIL import Image, ImageDraw, ImageFilter

src_path, res_dir, store_dir, logo_out, store_only_str = sys.argv[1:6]
store_only = store_only_str == "true"

img = Image.open(src_path).convert("RGBA")
if img.width != img.height:
    side = min(img.width, img.height)
    left = (img.width - side) // 2
    top = (img.height - side) // 2
    img = img.crop((left, top, left + side, top + side))

os.makedirs(store_dir, exist_ok=True)
store_512_path = os.path.join(store_dir, "icon_512.png")
img.resize((512, 512), Image.Resampling.LANCZOS).save(store_512_path, "PNG")
print(f"Generated Play Store icon: {store_512_path} (512x512)")

if store_only:
    sys.exit(0)

def make_circle_icon(source: Image.Image, size: int) -> Image.Image:
    ss = size * 4
    resized = source.resize((ss, ss), Image.Resampling.LANCZOS)
    mask = Image.new("L", (ss, ss), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, ss - 1, ss - 1), fill=255)
    out = Image.new("RGBA", (ss, ss), (0, 0, 0, 0))
    out.paste(resized, (0, 0), mask)
    return out.resize((size, size), Image.Resampling.LANCZOS)

if os.path.dirname(logo_out):
    os.makedirs(os.path.dirname(logo_out), exist_ok=True)
make_circle_icon(img, 512).save(logo_out, "PNG")
print(f"Generated root preview logo: {logo_out} (512x512 circular)")

mipmaps = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}
for folder, px in mipmaps.items():
    out_path = os.path.join(res_dir, folder, "ic_launcher.png")
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    make_circle_icon(img, px).save(out_path, "PNG")
print(f"Generated circular legacy launcher icons in {res_dir}/mipmap-*/ic_launcher.png")

canvas_size = 432
inner_size = 312
pad = (canvas_size - inner_size) // 2

inner = img.resize((inner_size, inner_size), Image.Resampling.LANCZOS)
adaptive = Image.new("RGBA", (canvas_size, canvas_size))
adaptive.paste(inner, (pad, pad))

top_strip = inner.crop((0, 0, inner_size, pad)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
bot_strip = inner.crop((0, inner_size - pad, inner_size, inner_size)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
adaptive.paste(top_strip, (pad, 0))
adaptive.paste(bot_strip, (pad, pad + inner_size))

left_strip = adaptive.crop((pad, 0, pad * 2, canvas_size)).transpose(Image.Transpose.FLIP_LEFT_RIGHT)
right_strip = adaptive.crop((pad + inner_size - pad, 0, pad + inner_size, canvas_size)).transpose(Image.Transpose.FLIP_LEFT_RIGHT)
adaptive.paste(left_strip, (0, 0))
adaptive.paste(right_strip, (pad + inner_size, 0))

blurred = adaptive.filter(ImageFilter.GaussianBlur(radius=3))
sharp_mask = Image.new("L", (canvas_size, canvas_size), 0)
ImageDraw.Draw(sharp_mask).ellipse((pad - 4, pad - 4, pad + inner_size + 4, pad + inner_size + 4), fill=255)
sharp_mask = sharp_mask.filter(ImageFilter.GaussianBlur(radius=4))
adaptive_final = Image.composite(adaptive, blurred, sharp_mask)

drawable_dir = os.path.join(res_dir, "drawable")
os.makedirs(drawable_dir, exist_ok=True)
adaptive_final.save(os.path.join(drawable_dir, "ic_launcher_foreground.png"), "PNG")

bg_color = img.getpixel((img.width // 2, max(1, img.height // 32)))[:3] + (255,)
Image.new("RGBA", (canvas_size, canvas_size), bg_color).save(
    os.path.join(drawable_dir, "ic_launcher_background.png"), "PNG"
)
print(f"Generated adaptive icon drawables in {drawable_dir}/ic_launcher_{{background,foreground}}.png (432x432)")
PY
