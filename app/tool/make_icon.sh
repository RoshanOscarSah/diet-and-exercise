#!/bin/sh
# Renders design/app-icon.svg into every iOS app-icon size.
# Needs rsvg-convert (brew install librsvg) and Python with Pillow.
set -e
cd "$(dirname "$0")/.."
dir=ios/Runner/Assets.xcassets/AppIcon.appiconset
for f in "$dir"/Icon-App-*.png; do
  name=$(basename "$f" .png)            # Icon-App-83.5x83.5@2x
  size=${name#Icon-App-}; size=${size%%x*}
  scale=${name##*@}; scale=${scale%x}
  px=$(python3 -c "print(round($size * $scale))")
  rsvg-convert -w "$px" -h "$px" design/app-icon.svg -o "$f"
  # App Store icons must not have an alpha channel.
  python3 -c "from PIL import Image; Image.open('$f').convert('RGB').save('$f')"
done
echo "Wrote $(ls "$dir"/Icon-App-*.png | wc -l | tr -d ' ') icons"
