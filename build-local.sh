#!/bin/sh
# Offline rebuild with the developer tools already present on the build Mac.
set -eu
cd "$(dirname "$0")/.."
. ./env.sh
export CARGO_NET_OFFLINE=true
export ANDROID_USER_HOME="$PWD/.local-tools/android"
export JAVA_HOME="${PTVR_JAVA_HOME:-/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home}"
: "${ANDROID_HOME:?Set ANDROID_HOME to the installed Android SDK}"
export ANDROID_HOME
cargo build --release --locked --manifest-path ptvr-node/Cargo.toml --bins
cargo test --release --locked --manifest-path ptvr-node/Cargo.toml
cargo build --release --locked --manifest-path ptvr-desktop/Cargo.toml
ptvr-distribution/macos/build.sh

cross_build() (
    export PATH="$PWD/.local-tools/zig-python/ziglang:$PATH"
    export XDG_CACHE_HOME="$PWD/.local-tools/cache"
    export ZIG_GLOBAL_CACHE_DIR="$PWD/.local-tools/zig-cache"
    export CARGO_ZIGBUILD_CACHE_DIR="$PWD/.local-tools/cargo-zig"
    export CARGO_TARGET_DIR="$PWD/.local-tools/$2"
    if [ "$2" = wintargets ]; then
        export PATH="$PWD/.local-tools/win-tools:$PATH"
    fi
    for project in ptvr-node ptvr-desktop; do
        cargo zigbuild --locked --release -j 4 --manifest-path "$project/Cargo.toml" --target "$1" --bins
    done
)
cross_build x86_64-unknown-linux-gnu.2.28 targets
cross_build x86_64-pc-windows-gnu wintargets

ptvr-quest/native.sh --offline --locked
(
    cd ptvr-quest
    if [ -n "${PTVR_GRADLE:-}" ]; then
        gradle="$PTVR_GRADLE"
    else
        set -- "$HOME"/.gradle/wrapper/dists/gradle-9.0.0-bin/*/gradle-9.0.0/bin/gradle
        gradle=$1
    fi
    "$gradle" --offline --no-daemon --max-workers=3 :app:assembleDebug :app:lintDebug
    "$ANDROID_HOME/build-tools/36.0.0/apksigner" verify app/build/outputs/apk/debug/app-debug.apk
)
python3 ptvr-distribution/package.py
(cd dist && shasum -a 256 -c SHA256SUMS)
