"""Behavior test of prototype/phone-cam (in this repository) on its argument-validation paths (no phone, scrcpy or v4l2loopback).
usage: phone_cam_behavior.py <src_dir>"""
import os
import pathlib
import subprocess
import sys

script = pathlib.Path(sys.argv[1]) / "prototype" / "phone-cam"


def run(*args, **env):
    e = {k: v for k, v in os.environ.items() if not k.startswith("PHONE_CAM_")}
    e.update(env)
    return subprocess.run(["bash", str(script), *args], capture_output=True, text=True, env=e, timeout=30)


r = run("--help")
assert r.returncode == 0 and "PHONE_CAM_DRY_RUN" in r.stdout and "--setup" in r.stdout, r

# A non numeric device is rejected before touching anything.
r = run("--help", PHONE_CAM_DEV="video0; rm")
assert r.returncode == 1 and "PHONE_CAM_DEV must be a device number" in r.stderr, r

# --setup option parsing (fails before asking for any administrator right).
r = run("--setup", "--bogus")
assert r.returncode == 1 and "unknown setup option: --bogus" in r.stderr, r
r = run("--setup", "--dev")
assert r.returncode == 1 and "--dev needs a device number" in r.stderr, r
r = run("--setup", "--dev", "abc")
assert r.returncode == 1 and "must be a device number" in r.stderr, r
print("phone-cam behavior ok")
