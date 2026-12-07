#!/usr/bin/env python3
"""Package the hybrid with Content from the owner's CPU release zip."""
from pathlib import Path
import argparse
import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

project = Path(__file__).resolve().parents[1]
sdk = Path(os.environ.get("SDK", str(Path.home()/"RG35XX/RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot")))
gpu = Path(os.environ.get("GPU_PORT", str(project.parent/"Jazz2_RG35XX_PowerVR")))
sysroot = sdk/"arm-buildroot-linux-gnueabihf/sysroot"
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--game", action="store_true", help="package the W3 palette release")
parser.add_argument("--public", action="store_true", help="package the runtime for use with the owner's prepared Content")
parser.add_argument("source", type=Path)
parser.add_argument("target", type=Path)
args = parser.parse_args()
source, target = args.source, args.target
binary = project / (".work/game/jazz2" if args.game else ".work/build/jazz2")
title = "Jazz Jackrabbit 2 CPU PowerVR"
original = "Roms/PORTS/Jazz Jackrabbit 2/"
os.environ["LC_ALL"] = "C"

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def readelf(path, flag):
    return subprocess.check_output(["readelf", flag, str(path)], text=True)

system = {"libc.so.6", "libm.so.6", "libdl.so.2", "libpthread.so.0", "librt.so.1",
          "libresolv.so.2", "ld-linux-armhf.so.3", "libGLESv2.so", "libEGL.so"}
with tempfile.TemporaryDirectory(dir=project/".work") as temp:
    stage = Path(temp)
    ports = stage/"Roms/PORTS"
    game = ports/title
    lib = game/"lib"
    lib.mkdir(parents=True)
    (ports/"Imgs").mkdir()
    for name in ["Saves", "Logs"]:
        (game/name).mkdir()
    with zipfile.ZipFile(source) as old:
        for entry in old.infolist():
            if not args.public and entry.filename.startswith(original+"Content/") and not entry.is_dir():
                sub = Path(entry.filename[len(original):])
                if sub.is_absolute() or ".." in sub.parts:
                    raise ValueError(sub)
                dst = game/sub
                dst.parent.mkdir(parents=True, exist_ok=True)
                with old.open(entry) as inp, dst.open("wb") as out:
                    shutil.copyfileobj(inp, out)
        for name in ["LICENSE", "alsoft.conf"]:
            (game/name).write_bytes(old.read(original+name))
        (ports/"Imgs"/(title+".png")).write_bytes(old.read("Roms/PORTS/Imgs/Jazz Jackrabbit 2.png"))
    if not args.public:
        for name in ["Prebaked.pak", "Prebaked.version"]:
            assert (game/"Content"/name).stat().st_size
    shutil.copy2(project/"launchers"/(title+".sh"), ports)
    shutil.copy2(project/"launchers/powervr.ini", game)
    shutil.copy2(project/("README-game.md" if args.game else "README.md"), game/"README.md")
    exe = game/"jazz2"
    subprocess.run([sdk/"bin/arm-buildroot-linux-gnueabihf-strip", "-o", exe, binary],check=True)
    exe.chmod(0o755)
    sdl = lib/"libSDL2-2.0.so.0"
    shutil.copyfile(project/".work/sdl/lib"/sdl.name,sdl)
    assert digest(sdl) == "2fc0e5600155ac4f5ba0508eb2bceaeaaef990ea21843e9ed5740222baa7cb4d"
    queue = [exe, sdl]
    shutil.copy2(sysroot/"usr/lib/libasound.so.2", lib)
    queue.append(lib/"libasound.so.2")
    for item in queue:
        dynamic = readelf(item, "-dW")
        assert "hard-float ABI" in readelf(item, "-h")
        for name in re.findall(r"\(NEEDED\).*?\[(.*?)\]", dynamic):
            if "/" in name: raise ValueError(name)
            if name in system or (lib/name).exists(): continue
            dep = next(p/name for p in [sysroot/"usr/lib",sysroot/"lib"] if (p/name).is_file())
            shutil.copyfile(dep,lib/name)
            queue.append(lib/name)
    assert "ld-linux-armhf.so.3" in readelf(exe, "-lW") and "$ORIGIN/lib" in readelf(exe, "-dW")
    assert "libGLESv2.so" in readelf(exe, "-dW")
    licenses = game/"LICENSES"
    licenses.mkdir()
    for name in ["SDL2-2.28.4","libopenmpt-0.7.1","openal-soft-1.22.0","alsa-lib-1.2.10","zlib-1.3",
                 "GCC-COPYING3.txt","GCC-COPYING.RUNTIME.txt"]:
        origin = gpu/"dependencies/licenses"/name
        if origin.is_dir(): shutil.copytree(origin, licenses/name)
        else: shutil.copy2(origin, licenses)
    target.parent.mkdir(parents=True,exist_ok=True)
    tmp = target.with_suffix(".tmp")
    with zipfile.ZipFile(tmp,"w",zipfile.ZIP_DEFLATED,compresslevel=6) as out:
        for p in sorted(stage.rglob("*")):
            if p.is_file() or (p.is_dir() and not any(p.iterdir())): out.write(p,p.relative_to(stage))
    with zipfile.ZipFile(tmp) as out, zipfile.ZipFile(source) as old:
        assert out.testzip() is None
        for entry in old.infolist():
            if not args.public and entry.filename.startswith(original+"Content/") and not entry.is_dir():
                assert out.read("Roms/PORTS/"+title+"/"+entry.filename[len(original):]) == old.read(entry)
    tmp.replace(target)
    print(target.name, digest(target), "libraries", sorted(p.name for p in lib.iterdir()))
