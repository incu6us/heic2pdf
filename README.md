# heic2pdf

[![Platform](https://img.shields.io/badge/platform-macOS-blue)](https://github.com/incu6us/heic2pdf)
[![Shell](https://img.shields.io/badge/shell-bash-green)](https://github.com/incu6us/heic2pdf)
[![Python](https://img.shields.io/badge/python-3.x-yellow)](https://www.python.org/)
[![License](https://img.shields.io/github/license/incu6us/heic2pdf)](https://github.com/incu6us/heic2pdf/blob/master/LICENSE)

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
| `-d DPI` | Resolution — lower means smaller file (use `0` for original) | `150` |
| `-p SIZE` | Page size: `a4`, `letter` | `a4` |
| `-s MODE` | Sort order: `name`, `date`, `none` | `name` |
| `-r MODE` | Rotation: `auto`, `none`, `90`, `180`, `270` | `auto` |
| `-h` | Show help | |

### Rotation modes

- `auto` — landscape images are rotated to portrait; portrait images are left as-is
- `none` — no rotation applied
- `90` / `180` / `270` — force rotate all images by the specified angle

### Size control

The `-d` (DPI) and `-q` (quality) flags control output file size:

| Settings | ~Size for 24 pages |
|---|---|
| `-d 150 -q 85` (default) | 4-6 MB |
| `-d 150 -q 70` | 3-4 MB |
| `-d 200 -q 85` | 7-10 MB |
| `-d 0 -q 85` (original resolution) | ~49 MB |

## Examples

```bash
# Convert all HEIC files to output.pdf
./heic2pdf.sh *.heic

# Custom output name and high quality
./heic2pdf.sh -o vacation.pdf -q 95 *.heic

# Small file size — lower DPI and quality
./heic2pdf.sh -d 120 -q 65 -o compact.pdf *.heic

# Full resolution, no downscaling
./heic2pdf.sh -d 0 -o fullres.pdf *.heic

# Letter page size
./heic2pdf.sh -p letter -o us-doc.pdf *.heic

# Sort by file date, no rotation
./heic2pdf.sh -s date -r none -o album.pdf *.heic

# Specific files with forced 270° rotation
./heic2pdf.sh -r 270 -o scans.pdf IMG_001.heic IMG_002.heic
```

## How it works

1. `sips` converts each HEIC file to a temporary JPEG
2. Python/Pillow downscales images to fit the target page size at the specified DPI (unless `-d 0`)
3. Pillow assembles the images into a multi-page PDF
4. Temporary files are cleaned up automatically
