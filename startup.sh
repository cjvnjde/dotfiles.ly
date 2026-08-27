#!/bin/sh

if [ "${TERM:-}" != "linux" ]; then
  exit 0
fi

# Linux virtual consoles expose 16 configurable colors rather than true color.
colors="
1E1E2E
F38BA8
A6E3A1
F9E2AF
89B4FA
CBA6F7
94E2D5
BAC2DE
45475A
F38BA8
A6E3A1
F9E2AF
89B4FA
CBA6F7
89DCEB
CDD6F4
"

index=0
for color in $colors; do
  printf '\033]P%x%s' "$index" "$color"
  index=$((index + 1))
done

# Clear cells painted with the palette that was active before this script ran.
printf '\033[2J\033[H'
