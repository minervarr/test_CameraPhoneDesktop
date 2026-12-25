#!/usr/bin/env python3
"""Smoke checks of src-phonecam (python syntax, submodule declaration, no secrets, no absolute paths).
usage: static_check.py <src_dir>"""
import ast, pathlib, re, subprocess, sys

src = pathlib.Path(sys.argv[1])
bad = []

for f in ["prototype/phone-cam-gui"]:
    try:
        ast.parse((pathlib.Path(__file__).resolve().parents[1] / f).read_text(), f)
        print("ast ok", f)
    except Exception as e:
        bad.append(f"{f}: {e}")

gm = (src / ".gitmodules").read_text()
if "https://github.com/minervarr/src-pro-camera.git" not in gm:
    bad.append(".gitmodules: src-pro-camera url missing")
if "audio_engine" in gm:
    bad.append(".gitmodules: an engine must not be nested here")

for p in src.rglob("*"):
    if ".git" in p.parts or "libs" in p.parts[len(src.parts):] or not p.is_file():
        continue
    rel = p.relative_to(src)
    if p.suffix in (".jks", ".keystore", ".pem", ".pk8") or p.name == "keystore.properties":
        bad.append(f"secret file versioned: {rel}")
    txt = p.read_text(errors="ignore")
    if "/home/" + "nerio" in txt:
        bad.append(f"absolute home path in {rel}")
    if re.search(r"(storePassword|keyPassword)\s*[=:]\s*['\"]?\w", txt):
        bad.append(f"password in clear in {rel}")

if bad:
    print("FAIL:\n  " + "\n  ".join(bad)); sys.exit(1)
print("static_check OK")
