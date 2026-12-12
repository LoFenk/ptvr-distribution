"""Assemble the four local builds. No service, deployment or remote API."""
from hashlib import sha256
from html import escape
from pathlib import Path
from tempfile import TemporaryDirectory
import os
import shutil
import subprocess
import tarfile
import zipfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
DIST = ROOT / "dist"
CACHE = ROOT / ".local-tools"
LINUX = Path(os.getenv("PTVR_LINUX", CACHE / "targets/x86_64-unknown-linux-gnu/release"))
WINDOWS = Path(os.getenv("PTVR_WINDOWS", CACHE / "wintargets/x86_64-pc-windows-gnu/release"))
QUEST = ROOT / "ptvr-quest/app/build/outputs/apk/debug/app-debug.apk"
APP = DIST / "PeerTubeVR.app"
BINS = ["ptvr-desktop", "ptvr", "peertubevr-node"]
NOTICES = {
    "START-HERE.txt": HERE / "START-HERE.txt",
    "hls.js-NOTICE.txt": ROOT / "ptvr-node/vendor/hls/LICENSE",
    "Apache-2.0.txt": ROOT / "ptvr-node/vendor/hls/LICENSE-APACHE",
}


def make_zip(path, entries):
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as z:
        for name, src in entries.items():
            z.write(src, name)
    with zipfile.ZipFile(path) as z:
        if z.testzip():
            raise ValueError("Zip checksum failure")


def bundle(dest):
    mac = dest / "PeerTubeVR-macOS-arm64.zip"
    win = dest / "PeerTubeVR-Windows-x64.zip"
    linux = dest / "PeerTubeVR-Linux-x64.tar.gz"
    apk = dest / "PeerTubeVR-Quest-arm64-debug.apk"
    subprocess.run(["codesign", "--verify", "--deep", "--strict", str(APP)], check=True)
    # Never collect unrelated files, profiles or symlinks from the output tree.
    allowed = ["Info.plist","_CodeSignature/CodeResources"] + ["MacOS/"+name for name in BINS]
    files = {}
    for entry in allowed:
        path = APP / "Contents" / entry
        if path.is_symlink() or not path.is_file() or not path.resolve().is_relative_to(APP.resolve()):
            raise ValueError(f"Invalid bundle file {path}")
        files[str(path.relative_to(DIST))] = path
    make_zip(mac, {**files, **NOTICES})
    make_zip(win, {**{f"{b}.exe": WINDOWS / f"{b}.exe" for b in BINS}, **NOTICES})
    with tarfile.open(linux, "w:gz", compresslevel=6) as tar:
        for name, src in {**{b: LINUX / b for b in BINS}, **NOTICES}.items():
            info = tar.gettarinfo(str(src), arcname="PeerTubeVR/" + name)
            info.uid = info.gid = 0
            info.uname = info.gname = ""
            info.mode = 0o755 if name in BINS else 0o644
            with src.open("rb") as f:
                tar.addfile(info, f)
    with zipfile.ZipFile(QUEST) as z:
        if z.testzip() or "lib/arm64-v8a/libptvr.so" not in z.namelist():
            raise ValueError("Invalid Quest build or missing native engine")
    shutil.copyfile(QUEST, apk)
    for name, src in NOTICES.items():
        shutil.copyfile(src, dest / name)
    return [
        (mac, "macOS", "Apple silicon", "Local signature · Demo tested", "ZIP"),
        (win, "Windows", "x64", "Unsigned · Runtime untested", "ZIP"),
        (linux, "Linux", "x64 · glibc", "CLI tested · Desktop untested", "TAR.GZ"),
        (apk, "Meta Quest", "3 and 3S", "Debug build · Headset untested", "APK"),
    ]


def digest(path):
    h = sha256()
    with path.open("rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def main():
    DIST.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=DIST) as tmp:
        dest = Path(tmp)
        rows = []
        for path, os_name, platform, note, kind in bundle(dest):
            size = path.stat().st_size / 1_000_000
            rows.append(f'<li><div><h3>{escape(os_name)}</h3><span>{platform}</span></div>'
                        f'<small>{note}</small><a class="download" download href="{path.name}" '
                        f'aria-label="Download {os_name} {kind}">↓  {kind} · {size:.1f} MB</a></li>')
        template = (HERE / "index.template.html").read_text(encoding="utf-8")
        (dest / "index.html").write_text(template.replace("<!-- downloads -->", "\n".join(rows)), encoding="utf-8")
        checksums = "".join(f"{digest(p)}  {p.name}\n" for p in sorted(dest.iterdir()))
        (dest / "SHA256SUMS").write_text(checksums, encoding="utf-8")
        for p in dest.iterdir():
            p.replace(DIST / p.name)
    print(DIST / "index.html")


if __name__ == "__main__":
    main()
