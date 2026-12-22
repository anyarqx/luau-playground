#!/usr/bin/env python3
import pathlib, shutil, subprocess, sys

root = pathlib.Path(__file__).resolve().parent
libs = {"Fluid": ("Samerion/Fluid", "v0.9.2"), "Meykolau": ("anyarqx/Meykolau", "v0.2.0")}

for name, (repo, tag) in libs.items():
    dest = root / "deps" / name
    if not dest.exists():
        subprocess.run(["git", "clone", "--depth=1", "--branch", tag,
                        f"https://github.com/{repo}", str(dest)], check=True)

subprocess.run([sys.executable, "tools/dev.py", "native"], cwd=root / "deps/Meykolau", check=True)
shutil.copy(root / "deps/Fluid/tour/ibm-plex-mono.ttf", root / "mono.ttf")
print("Use dub run")
