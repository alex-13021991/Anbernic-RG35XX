#!/usr/bin/env python3
"""Build the timing variant beside an up-to-date hybrid, reusing its unchanged objects."""
import argparse
import json
import shlex
import shutil
import subprocess
from pathlib import Path

project = Path(__file__).resolve().parents[1]
src = project / ".work/src"
build = project / ".work/build"
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--vsync60", action="store_true", help="also apply timing experiment 0003")
parser.add_argument("--workers", action="store_true", help="build 0004 on top of VSync60")
parser.add_argument("--cpu-profile", action="store_true", help="profile W3 CPU stages by swap interval (0005)")
parser.add_argument("--palette-cache", action="store_true", help="build W3 palette cache experiment (0006)")
parser.add_argument("--game", action="store_true", help="build the standalone W3 game without frame profiling")
options = parser.parse_args()
if options.game and any((options.vsync60, options.workers, options.cpu_profile, options.palette_cache)):
    parser.error("--game builds a separate variant")
cpu_profile = options.cpu_profile or options.palette_cache
workers = options.workers or cpu_profile
vsync60 = options.vsync60 or workers
diag = project / (".work/diagnostic-vsync60" if vsync60 else ".work/diagnostic")
executable = "jazz2-vsync60" if vsync60 else "jazz2-diag"
if workers:
    diag = project / ".work/diagnostic-workers"
    executable = "jazz2-workers"
if cpu_profile:
    diag = project / ".work/diagnostic-cpu-profile"
    executable = "jazz2-cpu-profile"
if options.palette_cache:
    diag = project / ".work/palette-cache"
    executable = "jazz2-palette"
if options.game:
    diag = project / ".work/game"
    executable = "jazz2"
if not (build / "build.ninja").exists():
    subprocess.run(["bash", project / "scripts/build.sh"], check=True)
subprocess.run(["ninja", "-C", build, "jazz2"], check=True)
diag.mkdir(exist_ok=True)
overlay = diag / "src"
changed = ["Sources/Main.cpp", "Sources/nCine/Application.cpp",
           "Sources/nCine/Backends/SdlGfxDevice.cpp"]
if workers:
    changed.append("Sources/nCine/Graphics/RHI/Software/SwTileRenderer.cpp")
if options.palette_cache:
    changed.append("Sources/nCine/Graphics/RHI/Software/SwTexture.cpp")
if options.game:
    changed = ["Sources/Main.cpp", "Sources/nCine/Application.cpp", "Sources/Jazz2/PreferencesCache.cpp",
               "Sources/nCine/Graphics/RHI/Software/SwTileRenderer.cpp",
               "Sources/nCine/Graphics/RHI/Software/SwTexture.cpp"]
backend = overlay / "Sources/nCine/Backends"
backend.mkdir(parents=True, exist_ok=True)
for rel in changed + ["Sources/nCine/Backends/RgPowerVrPresent.h"]:
    (overlay / rel).parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(src / rel, overlay / rel)
(backend / "RgFrameTiming.h").unlink(missing_ok=True)
patches = ["0002-frame-timing.patch"]
if vsync60:
    patches.append("0003-gameplay-vsync60.patch")
if workers:
    patches.append("0004-tile-workers.patch")
if cpu_profile:
    patches.append("0005-w3-cpu-profile.patch")
if options.palette_cache:
    patches.append("0006-palette-cache.patch")
if options.game:
    (backend / "RgDisplayPacing.h").unlink(missing_ok=True)
    patches = ["game-w3-palette.patch"]
for name in patches:
    subprocess.run(["patch", "--batch", "--fuzz=0", "-p1", "-i",
                    project / "patches" / name], cwd=overlay, check=True)

db = json.loads(subprocess.check_output(["ninja", "-t", "compdb"], cwd=build))
objects = {}
for rel in changed:
    original = src / rel
    entry, = [e for e in db if Path(e["file"]) == original]
    args = shlex.split(entry["command"])
    oldobj = args[args.index("-o") + 1]
    newobj = str(diag / (Path(rel).stem + ".o"))
    objects[oldobj] = newobj
    args[args.index("-o")+1] = newobj
    if "-MF" in args:
        args[args.index("-MF")+1] = newobj + ".d"
    args[args.index(str(original))] = str(overlay / rel)
    args[1:1] = ["-iquote", str(original.parent), "-I", str(backend)]
    subprocess.run(args, cwd=build, check=True)

# Reuse the application's actual link flags and library order from Ninja.
commands = subprocess.check_output(["ninja", "-t", "commands", "jazz2"],cwd=build,text=True)
args = shlex.split(commands.splitlines()[-1])
assert args[:2] == [":", "&&"] and args[-2:] == ["&&", ":"]
args = args[2:-2]
assert all(args.count(k) == 1 for k in objects)
args = [objects.get(arg, arg) for arg in args]
assert args[args.index("-o")+1] == "jazz2"
args[args.index("-o")+1] = str(diag / executable)
subprocess.run(args, cwd=build, check=True)
