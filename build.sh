#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
cargo build --locked
app="dist/OLED Night.app"
contents="$app/Contents"
mkdir -p "$contents/MacOS" "$contents/Resources" target/Night.iconset
cp Info.plist "$contents/Info.plist"
cp target/debug/oled-night "$contents/MacOS/OLEDNight"
xcrun swiftc main.swift -o "$contents/MacOS/NightScreen"
for n in 16 32 128 256 512; do
    sips -z "$n" "$n" icon.png --out "target/Night.iconset/icon_${n}x${n}.png" >/dev/null
    sips -z "$((2*n))" "$((2*n))" icon.png --out "target/Night.iconset/icon_${n}x${n}@2x.png" >/dev/null
done
iconutil -c icns target/Night.iconset -o "$contents/Resources/Night.icns"
codesign -fs - "$contents/MacOS/NightScreen"
codesign -fs - "$app"
codesign --verify --deep --strict "$app"
echo "Built $app"
