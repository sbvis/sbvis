#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/sbvis-name.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT

command -v magick >/dev/null || { echo "ImageMagick (magick) is required" >&2; exit 1; }
FONT="/System/Library/Fonts/Supplemental/Arial Bold.ttf"
light_colors=("#302a26" "#504038" "#725040" "#965943" "#b96347" "#c96d4d" "#c96d4d" "#b96347" "#965943" "#725040" "#504038" "#302a26" "#302a26")
dark_colors=("#f3eee6" "#ebebe4" "#ddede8" "#c6e0d7" "#aed3c8" "#9ec7bc" "#9ec7bc" "#aed3c8" "#c6e0d7" "#ddede8" "#ebebe4" "#f3eee6" "#f3eee6")
dot_positions=(210 267 324 381 438 495 550 495 438 381 324 267 210)

for theme in light dark; do
  if [[ "$theme" == "light" ]]; then
    accent="#c96d4d"
    colors=("${light_colors[@]}")
  else
    accent="#9ec7bc"
    colors=("${dark_colors[@]}")
  fi

  mkdir -p "$TMP_DIR/$theme"
  for i in "${!colors[@]}"; do
    dot_x="${dot_positions[$i]}"
    magick -size 760x104 xc:none \
      -font "$FONT" -pointsize 50 -fill "${colors[$i]}" -gravity center \
      -annotate +0-6 "Soumyadeep Basu" \
      -stroke "$accent" -strokewidth 2 -draw 'line 210,84 550,84' \
      -fill "$accent" -stroke none -draw "circle $dot_x,84 $((dot_x + 4)),84" \
      "$TMP_DIR/$theme/frame-$i.png"
  done

  magick -delay 18 "$TMP_DIR/$theme"/frame-*.png -loop 0 "$ROOT/assets/profile-art/name-$theme.gif"
done
