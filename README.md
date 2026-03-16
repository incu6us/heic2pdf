# heic2pdf

Batch convert HEIC photos into a single PDF file. Built for macOS.

## Requirements

- **macOS** (uses built-in `sips` for HEIC decoding)
- **Python 3** with [Pillow](https://pypi.org/project/Pillow/)

```bash
pip install Pillow
```

## Installation

```bash
chmod +x heic2pdf.sh
# optionally copy to PATH:
cp heic2pdf.sh /usr/local/bin/heic2pdf
```

## Usage

```bash
./heic2pdf.sh [options] file1.heic file2.heic ...
./heic2pdf.sh [options] *.heic
```

### Options

| Flag | Description | Default |
|------|-------------|---------|
| `-o FILE` | Output PDF filename | `output.pdf` |
| `-q 1-100` | JPEG quality | `85` |
| `-s MODE` | Sort order: `name`, `date`, `none` | `name` |
| `-r MODE` | Rotation: `auto`, `none`, `90`, `180`, `270` | `auto` |
| `-h` | Show help | |

### Rotation modes

- `auto` — landscape images are rotated to portrait; portrait images are left as-is
- `none` — no rotation applied
- `90` / `180` / `270` — force rotate all images by the specified angle

## Examples

```bash
# Convert all HEIC files to output.pdf
./heic2pdf.sh *.heic

# Custom output name and high quality
./heic2pdf.sh -o vacation.pdf -q 95 *.heic

# Sort by file date, no rotation
./heic2pdf.sh -s date -r none -o album.pdf *.heic

# Specific files with forced 270° rotation
./heic2pdf.sh -r 270 -o scans.pdf IMG_001.heic IMG_002.heic
```

## How it works

1. `sips` converts each HEIC file to a temporary JPEG
2. Python/Pillow assembles the JPEGs into a multi-page PDF
3. Temporary files are cleaned up automatically
