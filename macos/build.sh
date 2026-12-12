#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
app="$PWD/dist/PeerTubeVR.app"
mkdir -p "$app/Contents/MacOS"
cp ptvr-distribution/macos/Info.plist "$app/Contents/"
for bin in ptvr peertubevr-node ptvr-desktop; do
    case "$bin" in
        ptvr-desktop) src=ptvr-desktop ;;
        *) src=ptvr-node ;;
    esac
    cp "$src/target/release/$bin" "$app/Contents/MacOS/$bin"
    codesign --force --sign - "$app/Contents/MacOS/$bin"
done
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"
