#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/sbvis-previews.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT

command -v ffmpeg >/dev/null || { echo "ffmpeg is required" >&2; exit 1; }
command -v magick >/dev/null || { echo "ImageMagick (magick) is required" >&2; exit 1; }

FONT_ARGS=()
for candidate in \
  /System/Library/Fonts/Menlo.ttc \
  /usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf \
  /usr/share/fonts/truetype/liberation2/LiberationMono-Regular.ttf; do
  if [[ -f "$candidate" ]]; then
    FONT_ARGS=(-font "$candidate")
    break
  fi
done

for theme in light dark; do
  if [[ "$theme" == "light" ]]; then
    bg="#f3eee6"
  else
    bg="#11161b"
  fi

  mkdir -p "$ROOT/assets/previews/$theme"
  for project in evolution spatial multimodal simian; do
    overlay="$ROOT/assets/overlays/$theme/$project.svg"
    video="$ROOT/assets/videos/$project.webm"
    frame="$TMP_DIR/$theme-$project.png"
    output="$ROOT/assets/previews/$theme/$project.gif"

    magick -background none "${FONT_ARGS[@]}" "$overlay" "$frame"
    ffmpeg -y -loglevel error -ss 3 -t 5 -i "$video" -i "$frame" \
      -filter_complex "[0:v]fps=6,scale=496:256:flags=lanczos,pad=520:340:12:50:color=$bg[base];[base][1:v]overlay=0:0,split[s0][s1];[s0]palettegen=max_colors=80[p];[s1][p]paletteuse=dither=bayer:bayer_scale=3" \
      -loop 0 "$output"
    echo "Built $output"
  done
done
