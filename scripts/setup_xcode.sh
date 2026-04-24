#!/bin/bash
set -e

cd "$(dirname "$0")/../CzechDrive"

echo "Generating Xcode project for CzechDrive..."

if ! command -v xcodegen &> /dev/null; then
    echo "xcodegen is required to generate CzechDrive.xcodeproj."
    echo "Install it with: brew install xcodegen"
    exit 1
fi

xcodegen generate

echo "Xcode project setup complete."
echo "Open CzechDrive/CzechDrive.xcodeproj in Xcode or use FlowDeck with the generated project."
