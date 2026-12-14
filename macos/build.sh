#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
app="$PWD/dist/Pepper Tube VR.app"
mkdir -p "$app/Contents/MacOS"
cp ptvr-distribution/macos/Info.plist "$app/Contents/"
for bin in ptvr peppertubevr-node ptvr-desktop; do
    case "$bin" in
        ptvr-desktop) src=ptvr-desktop ;;
        *) src=ptvr-node ;;
    esac
    # Replace signed executables atomically in case a previous build is running.
    tmp=$(mktemp "$app/Contents/MacOS/.build-XXXXXX")
    cp "$src/target/release/$bin" "$tmp"
    chmod 755 "$tmp"
    codesign --force --sign - --identifier "$bin" "$tmp"
    mv -f "$tmp" "$app/Contents/MacOS/$bin"
done
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"
