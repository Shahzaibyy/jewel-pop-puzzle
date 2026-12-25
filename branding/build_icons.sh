#!/usr/bin/env bash
# Renders the launcher icons and the Play icon from the SVGs here.
set -e
cd "$(dirname "$0")"
R=../android/app/src/main/res
rsvg-convert -w 512 jewelwise_icon.svg -o store/play_icon_512.png
for d in mdpi:48:108 hdpi:72:162 xhdpi:96:216 xxhdpi:144:324 xxxhdpi:192:432; do
  IFS=: read -r n s a <<< "$d"
  rsvg-convert -w "$s" jewelwise_icon.svg -o "$R/mipmap-$n/ic_launcher.png"
  rsvg-convert -w "$a" adaptive_foreground.svg -o "$R/mipmap-$n/ic_launcher_foreground.png"
  rsvg-convert -w "$a" adaptive_background.svg -o "$R/mipmap-$n/ic_launcher_background.png"
done
