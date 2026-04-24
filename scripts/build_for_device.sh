#!/bin/bash
set -e

# CzechDrive Device Build Script
# Builds and deploys to local "senik" iOS device

SCHEME="CzechDrive"
DEVICE_NAME="senik"
WORKSPACE="CzechDrive/CzechDrive.xcodeproj"
PROJECT_DIR="CzechDrive"

echo "=== CzechDrive Device Builder ==="
echo "Target device: $DEVICE_NAME"
echo ""

# Step 1: Generate questions
echo "[1/5] Generating question data..."
python3 scripts/scrape_czech_driving.py

# Step 2: Check if Xcode project exists
echo "[2/5] Checking Xcode project..."
if [ ! -d "$WORKSPACE" ]; then
    echo "No Xcode project found. Generating one with xcodegen..."
    if ! command -v xcodegen &> /dev/null; then
        echo "xcodegen is required to generate CzechDrive.xcodeproj."
        echo "Install it with: brew install xcodegen"
        exit 1
    fi
    (cd "$PROJECT_DIR" && xcodegen generate)
fi

# Step 3: Build for device
echo "[3/5] Building for device..."
if command -v flowdeck &> /dev/null; then
    flowdeck run \
        --workspace "$WORKSPACE" \
        --scheme "$SCHEME" \
        --device "$DEVICE_NAME" \
        --configuration Release \
        --xcodebuild-options='-allowProvisioningUpdates -allowProvisioningDeviceRegistration'
else
    xcodebuild \
        -project "$WORKSPACE" \
        -scheme "$SCHEME" \
        -destination "name=$DEVICE_NAME" \
        -configuration Release \
        -allowProvisioningUpdates \
        build
fi

# Step 4: Install to device
echo "[4/5] Installing to $DEVICE_NAME..."
# Use ios-deploy if available, otherwise rely on Xcode auto-deploy
if command -v ios-deploy &> /dev/null; then
    APP_PATH=$(find ~/Library/Developer/Xcode/DerivedData -name "*.app" -path "*CzechDrive*" -print -quit)
    ios-deploy --bundle "$APP_PATH" --id $(instruments -s devices | grep "$DEVICE_NAME" | awk -F'[][]' '{print $2}')
else
    echo "Build complete. Xcode should have auto-deployed to $DEVICE_NAME."
    echo "If not installed, open Xcode and use Product > Run"
fi

echo "[5/5] Done!"
echo ""
echo "Alternative: Open CzechDrive/Package.swift in Xcode 16+"
echo "Select your device 'senik' from the device picker (⌘+Shift+J)"
echo "Press ⌘+R to build and run"
