#!/bin/bash
set -e

# Generate iOS app icon PNGs from SVG
# Requires: svgexport (npm install -g svgexport) or inkscape

SVG="CzechDrive/Assets/AppIcon.svg"
OUT="CzechDrive/CzechDrive/Assets.xcassets/AppIcon.appiconset"

echo "Generating CzechDrive app icons..."

if command -v svgexport &> /dev/null; then
    svgexport "$SVG" "$OUT/AppIcon-1024.png" 1024:1024
    echo "Generated 1024x1024 app icon"
elif command -v inkscape &> /dev/null; then
    inkscape "$SVG" --export-filename="$OUT/AppIcon-1024.png" --export-width=1024 --export-height=1024
    echo "Generated 1024x1024 app icon"
else
    echo "Warning: No SVG renderer found. Install svgexport (npm) or inkscape."
    echo "Copy AppIcon.svg to your design tool and export as 1024x1024 PNG."
fi

echo "Done. Place the 1024x1024 PNG in Xcode AppIcon.appiconset"
