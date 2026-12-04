#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
temp_dir="$(mktemp -d "${TMPDIR:-/tmp}/profile-previews.XXXXXX")"
trap 'rm -rf "$temp_dir"' EXIT

make_preview() {
  local name="$1"
  local font_args=()
  local system_font="/System/Library/Fonts/Menlo.ttc"
  if [[ -f "$system_font" ]]; then
    font_args=(-font "$system_font")
  fi

  magick -background none "${font_args[@]}" \
    "$repo_root/assets/overlays/$name.svg" "$temp_dir/$name.png"

  ffmpeg -y -loglevel error \
    -ss 3 -t 5 -i "$repo_root/assets/videos/$name.webm" \
    -i "$temp_dir/$name.png" \
    -filter_complex "[0:v]fps=6,scale=496:256:flags=lanczos,pad=520:340:12:50:color=0x11161b[frame];[frame][1:v]overlay=0:0,split[s0][s1];[s0]palettegen=max_colors=80[p];[s1][p]paletteuse=dither=bayer:bayer_scale=3" \
    "$repo_root/assets/previews/$name.gif"
}

mkdir -p "$repo_root/assets/previews"
make_preview evolution
make_preview spatial
make_preview multimodal
make_preview simian
