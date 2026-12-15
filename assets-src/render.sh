#!/usr/bin/env bash
# README görsellerini cards.html'den üretir: her kart için dark ve light, 2x, WebP.
# Kullanım: ./assets-src/render.sh   (macOS, Google Chrome ve cwebp gerekir)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/assets-src/cards.html"
OUT="$ROOT/assets"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# kart-id genişlik yükseklik
CARDS=(
  "hero 840 272"
  "taxilos 840 456"
  "bergaz-ops 840 436"
  "bergaz-gida 840 456"
  "inner-hunt 840 456"
)

mkdir -p "$OUT"
for entry in "${CARDS[@]}"; do
  read -r id w h <<<"$entry"
  for theme in dark light; do
    png="$TMP/$id-$theme.png"
    "$CHROME" --headless=new --disable-gpu --hide-scrollbars \
      --default-background-color=00000000 \
      --force-device-scale-factor=2 --window-size="$w,$h" \
      --virtual-time-budget=6000 \
      --screenshot="$png" "file://$SRC?card=$id&theme=$theme" >/dev/null 2>&1
    cwebp -quiet -q 90 -alpha_q 100 "$png" -o "$OUT/$id-$theme.webp"
    echo "$OUT/$id-$theme.webp"
  done
done
