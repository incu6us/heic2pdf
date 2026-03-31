#!/bin/bash
set -euo pipefail

usage() {
    echo "Usage: heic2pdf [-o output.pdf] [-q quality] [-d dpi] [-p page] [-s sort] file1.heic file2.heic ..."
    echo "       heic2pdf [-o output.pdf] [-q quality] [-d dpi] [-p page] [-s sort] *.heic"
    echo ""
    echo "Options:"
    echo "  -o FILE    Output PDF filename (default: output.pdf)"
    echo "  -q 1-100   JPEG quality (default: 85)"
    echo "  -d DPI     Resolution in DPI — lower means smaller file (default: 150, use 0 for original)"
    echo "  -p SIZE    Page size: a4 (default), letter"
    echo "  -s MODE    Sort order: name (default), date, none"
    echo "  -r MODE    Rotation: auto (default, landscape→portrait), none, 90, 180, 270"
    echo "  -h         Show this help"
    exit 1
}

OUTPUT="output.pdf"
QUALITY=85
DPI=150
PAGESIZE="a4"
SORT="name"
ROTATE="auto"

while getopts "o:q:d:p:s:r:h" opt; do
    case $opt in
        o) OUTPUT="$OPTARG" ;;
        q) QUALITY="$OPTARG" ;;
        d) DPI="$OPTARG" ;;
        p) PAGESIZE="$OPTARG" ;;
        s) SORT="$OPTARG" ;;
        r) ROTATE="$OPTARG" ;;
        h) usage ;;
        *) usage ;;
    esac
done
shift $((OPTIND - 1))

if [ $# -eq 0 ]; then
    echo "Error: No HEIC files specified."
    usage
fi

# Collect and sort input files
FILES=()
for f in "$@"; do
    if [ ! -f "$f" ]; then
        echo "Warning: '$f' not found, skipping."
        continue
    fi
    FILES+=("$f")
done

if [ ${#FILES[@]} -eq 0 ]; then
    echo "Error: No valid files found."
    exit 1
fi

case "$SORT" in
    name) IFS=$'\n' FILES=($(printf '%s\n' "${FILES[@]}" | sort)); unset IFS ;;
    date) IFS=$'\n' FILES=($(printf '%s\n' "${FILES[@]}" | while read f; do echo "$(stat -f '%m' "$f") $f"; done | sort -n | cut -d' ' -f2-)); unset IFS ;;
    none) ;; # keep original order
    *) echo "Error: Unknown sort mode '$SORT'"; exit 1 ;;
esac

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

echo "Converting ${#FILES[@]} HEIC file(s) to PDF..."

# Convert HEIC → JPEG using macOS sips
JPEGS=()
for i in "${!FILES[@]}"; do
    src="${FILES[$i]}"
    dst="$TMPDIR/$(printf '%04d' $i).jpg"
    sips -s format jpeg -s formatOptions "$QUALITY" "$src" --out "$dst" > /dev/null 2>&1
    JPEGS+=("$dst")
    printf "\r  Converted %d/%d" $((i + 1)) ${#FILES[@]}
done
echo ""

# Assemble JPEG → PDF using Pillow
python3 - "$OUTPUT" "$ROTATE" "$DPI" "$PAGESIZE" "$QUALITY" "${JPEGS[@]}" <<'PYEOF'
import sys
from PIL import Image
from io import BytesIO

output = sys.argv[1]
rotate = sys.argv[2]
dpi = int(sys.argv[3])
pagesize = sys.argv[4]
quality = int(sys.argv[5])
paths = sys.argv[6:]

# Page dimensions in inches
PAGE_SIZES = {
    "a4": (8.27, 11.69),
    "letter": (8.5, 11.0),
}

if pagesize not in PAGE_SIZES:
    print(f"Error: Unknown page size '{pagesize}'. Use: a4, letter")
    sys.exit(1)

page_w_in, page_h_in = PAGE_SIZES[pagesize]

ROTATIONS = {
    "90": Image.Transpose.ROTATE_90,
    "180": Image.Transpose.ROTATE_180,
    "270": Image.Transpose.ROTATE_270,
}

images = []
for p in paths:
    img = Image.open(p).convert("RGB")
    if rotate == "auto" and img.width > img.height:
        img = img.transpose(Image.Transpose.ROTATE_270)
    elif rotate in ROTATIONS:
        img = img.transpose(ROTATIONS[rotate])

    # Downscale to fit page at target DPI
    if dpi > 0:
        max_w = int(page_w_in * dpi)
        max_h = int(page_h_in * dpi)
        img.thumbnail((max_w, max_h), Image.Resampling.LANCZOS)

    # Re-compress at target JPEG quality so PDF embeds smaller data
    buf = BytesIO()
    img.save(buf, "JPEG", quality=quality)
    buf.seek(0)
    images.append(Image.open(buf).convert("RGB"))

if images:
    images[0].save(output, "PDF", save_all=True, append_images=images[1:])
    import os
    size_mb = os.path.getsize(output) / (1024 * 1024)
    print(f"  Saved: {output} ({len(images)} pages, {size_mb:.1f} MB)")
PYEOF

echo "Done!"
