#!/bin/bash
set -e

# Quick simulator run without Xcode project

echo "=== CzechDrive Simulator Runner ==="

# Generate data
python3 scripts/scrape_czech_driving.py

cd CzechDrive

# Find available simulator
SIMULATOR=$(xcrun simctl list devices available | grep -E "iPhone.*(16|17|18|19|20)" | head -1 | sed 's/.*(\([A-Z0-9-]*\)).*/\1/')

if [ -z "$SIMULATOR" ]; then
    echo "No suitable simulator found. Booting iPhone 16..."
    xcrun simctl boot "iPhone 16" 2>/dev/null || true
    SIMULATOR=$(xcrun simctl list devices | grep "iPhone 16" | grep -oE '[A-Z0-9-]{36}' | head -1)
fi

echo "Using simulator: $SIMULATOR"

# Build and run
echo "Building..."
swift build 2>/dev/null || {
    echo "Note: Full iOS app requires Xcode project."
    echo "Open CzechDrive/Package.swift in Xcode and press ⌘+R"
}

echo ""
echo "To run on simulator:"
echo "  1. Open CzechDrive folder in Xcode (open Package.swift)"
echo "  2. Select iPhone simulator from top toolbar"
echo "  3. Press ⌘+R to run"
