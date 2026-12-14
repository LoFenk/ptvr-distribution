# Local desktop and headset packaging

This repo assembles the sibling projects into `../dist/`. The static download page works from disk. It has no remote scripts, fonts, APIs, trackers, or deployment step. The apps continue to work with this folder offline.

## Rebuild on a prepared Mac

Arrange the component directories as shown in the [Pepper Tube VR workspace](https://github.com/LoFenk/PepperTubeVR). With the tooling and caches in place, run `./build-local.sh`. The script uses the existing workspace-local Rust, cargo-zigbuild, Zig, target caches, local Android SDK and an installed Gradle 9.0.0. It builds every target offline, runs the Rust unit tests, assembles and verifies the Quest APK, ad hoc signs the Mac bundle, packages the four outputs and verifies their SHA-256 hashes. It replaces generated output files. If necessary, set `PTVR_GRADLE` to the full path of the installed Gradle executable and `PTVR_JAVA_HOME` to a JDK 17 home.

For packaging alone, run `./macos/build.sh`, then `python3 package.py`. Package inputs are as follows.

| Platform | Input |
| --- | --- |
| Apple silicon | `../ptvr-node/target/release/{ptvr,peppertubevr-node}` and `../ptvr-desktop/target/release/ptvr-desktop` |
| Linux x64 | The same three names under `../.local-tools/targets/x86_64-unknown-linux-gnu/release/` or `PTVR_LINUX` |
| Windows x64 | The same three names with .exe under `../.local-tools/wintargets/x86_64-pc-windows-gnu/release/` or `PTVR_WINDOWS` |
| Quest | `../ptvr-quest/app/build/outputs/apk/debug/app-debug.apk` |

The packaging driver runs on macOS because it verifies the app signature. A new build machine needs the four sibling directories and the toolchains. The local tools directory is generated outside Git. The first build used stable Rust 1.100.1 with aarch64-apple-darwin, aarch64-linux-android, x86_64-unknown-linux-gnu and x86_64-pc-windows-gnu targets, cargo-zigbuild 0.24.1 and Zig 0.13.0. Windows dlltool shims call `zig dlltool`. The Linux target requests glibc 2.28. Each app repo also has native build instructions. Use a separate trusted FFmpeg installation for desktop viewing and broadcasting.

## Checks

- From `dist/`, run `shasum -a 256 -c SHA256SUMS`. The adjacent checksums detect changed files. They provide no independent release authentication.
- Run `node check-page.cjs` with playwright-core 1.55.0 available and `CHROME_PATH` set to a local browser executable. Set `PTVR_TEST_OUTPUT` to an existing directory for screenshots.
- `linux-smoke.sh` expects a disposable Linux environment with a writable `/tmp` and the built `ptvr` and `peppertubevr-node` binaries in `/payload`. It starts two loopback nodes and checks discovery by explicit address. The test uses its own fixed temporary paths, so run it inside a fresh container.
- [Verification record](VERIFICATION.md) documents coverage and limits.

## Distribution status

These packages are for local testing. No upload, notarization, public certificate, update mechanism or production security review is included. Before public distribution, review dependency licenses and notices, media codec distribution, native platform permissions and signing, build provenance and a signed release manifest. Keep profiles, signing keys, caches and test logs out of any public site.
