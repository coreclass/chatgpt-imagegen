#!/usr/bin/env python3
"""chatgpt-imagegen: generate or edit images with Codex CLI's built-in image tool.

Uses the user's ChatGPT subscription login (codex login). Never uses an OpenAI
API key and never falls back to the paid Image API.

Usage:
  python generate.py --check
  python generate.py --prompt "..." --name hero.png
  python generate.py --prompt "Change only: ..." --name hero-v2.png --edit images/hero.png
  python generate.py --prompt "..." --name hero.png --project public

Output (last line):  OK: <absolute path> (<width>x<height>, <bytes> bytes)
On failure:          ERROR[<CODE>]: <reason and fix>   (exit code 1)

Standard library only. Windows uses codex.cmd / npm.cmd, macOS/Linux use codex / npm.
"""
import argparse
import os
import platform
import re
import shutil
import struct
import subprocess
import sys
import tempfile
from datetime import datetime
from pathlib import Path

IS_WIN = platform.system() == "Windows"
CODEX = "codex.cmd" if IS_WIN else "codex"
NPM = "npm.cmd" if IS_WIN else "npm"
ALLOWED_EXT = (".png", ".jpg", ".jpeg", ".webp")

for stream in (sys.stdout, sys.stderr):
    try:
        stream.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass


def fail(code, msg):
    print(f"ERROR[{code}]: {msg}")
    sys.exit(1)


def run(cmd, **kw):
    """Run a command, return (exit_code, combined_output)."""
    exe = shutil.which(cmd[0]) or cmd[0]
    try:
        p = subprocess.run([exe] + cmd[1:], stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                           encoding="utf-8", errors="replace", **kw)
        return p.returncode, (p.stdout or "").strip()
    except FileNotFoundError:
        return 127, ""


# ---------------------------------------------------------------- checks
def check_env():
    if not shutil.which("node"):
        hint = "winget install OpenJS.NodeJS.LTS" if IS_WIN else "brew install node"
        fail("NO_NODE", f"Node.js is not installed. Install the LTS version from https://nodejs.org (or: {hint}), "
                        f"then: {NPM} install -g @openai/codex")
    if not shutil.which(CODEX):
        fail("NO_CODEX", f"Codex CLI is not installed. Run: {NPM} install -g @openai/codex")

    _, login = run([CODEX, "login", "status"])
    if "ChatGPT" not in login:
        if re.search(r"api key", login, re.I):
            fail("API_KEY_LOGIN", f"Codex is logged in with an API key (paid API). This skill only uses a ChatGPT "
                                  f"login. Run: {CODEX} logout   then   {CODEX} login  (choose 'Sign in with ChatGPT')")
        fail("NOT_LOGGED_IN", f"Codex is not logged in. Run in a terminal: {CODEX} login  "
                              f"(choose 'Sign in with ChatGPT'; on remote machines: {CODEX} login --device-auth)")

    _, ver = run([CODEX, "--version"])
    _, feats = run([CODEX, "features", "list"])
    m = re.search(r"^image_generation\s+(\S+(?:\s\S+)?)\s+(true|false)\s*$", feats, re.M)
    if m is None and feats:
        feat_note = "image_generation feature not listed (old Codex? try: " + NPM + " install -g @openai/codex@latest)"
    elif m and m.group(2) == "false":
        feat_note = "image_generation off by default (will pass --enable image_generation)"
    else:
        feat_note = "image_generation available"
    return ver, login, feat_note


# ---------------------------------------------------------------- image check
def image_size(path: Path):
    """Return (width, height) for PNG/JPEG/WebP by reading headers, else None."""
    with open(path, "rb") as f:
        head = f.read(64)
        if head.startswith(b"\x89PNG\r\n\x1a\n") and head[12:16] == b"IHDR":
            return struct.unpack(">II", head[16:24])
        if head[:4] == b"RIFF" and head[8:12] == b"WEBP":
            chunk = head[12:16]
            if chunk == b"VP8 ":
                w, h = struct.unpack("<HH", head[26:30]); return w & 0x3FFF, h & 0x3FFF
            if chunk == b"VP8L":
                b = head[21:25]
                w = 1 + (((b[1] & 0x3F) << 8) | b[0]); h = 1 + (((b[3] & 0xF) << 10) | (b[2] << 2) | ((b[1] & 0xC0) >> 6))
                return w, h
            if chunk == b"VP8X":
                return 1 + int.from_bytes(head[24:27], "little"), 1 + int.from_bytes(head[27:30], "little")
        if head[:2] == b"\xff\xd8":
            f.seek(2)
            while True:
                marker = f.read(2)
                if len(marker) < 2 or marker[0] != 0xFF:
                    return None
                if marker[1] in (0xC0, 0xC1, 0xC2, 0xC3, 0xC5, 0xC6, 0xC7, 0xC9, 0xCA, 0xCB, 0xCD, 0xCE, 0xCF):
                    f.read(3); h, w = struct.unpack(">HH", f.read(4)); return w, h
                seg_len = struct.unpack(">H", f.read(2))[0]
                f.seek(seg_len - 2, 1)
    return None


# ---------------------------------------------------------------- main
def main():
    ap = argparse.ArgumentParser(description="Generate/edit images via Codex CLI built-in image_gen (ChatGPT login).")
    ap.add_argument("--check", action="store_true", help="only check Node/Codex/login")
    ap.add_argument("--prompt", help="what to generate, or what to change when --edit is given")
    ap.add_argument("--name", help="output file name, e.g. hero.png (saved under <project>/images/)")
    ap.add_argument("--edit", help="existing image to edit / use as reference")
    ap.add_argument("--project", default=".", help="project folder (default: current folder)")
    ap.add_argument("--timeout", type=int, default=900, help="seconds to wait for Codex (default 900)")
    a = ap.parse_args()

    ver, login, feat_note = check_env()
    if a.check:
        print(f"OK: {ver} | {login} | {feat_note} | python {platform.python_version()} | {platform.system()}")
        return

    if not a.prompt:
        fail("NO_PROMPT", "--prompt is required")

    project = Path(a.project).resolve()
    if not project.is_dir():
        fail("BAD_PROJECT", f"Project folder not found: {project}")

    name = a.name or f"image-{datetime.now():%Y%m%d-%H%M%S}.png"
    if not name.lower().endswith(ALLOWED_EXT):
        name += ".png"
    name = Path(name).name  # no directories in the name
    img_dir = project / "images"
    img_dir.mkdir(parents=True, exist_ok=True)
    stem, ext = Path(name).stem, Path(name).suffix
    target, i = img_dir / name, 2
    while target.exists():  # never overwrite
        target, i = img_dir / f"{stem}-v{i}{ext}", i + 1
    rel = f"./images/{target.name}"

    extra = []
    if a.edit:
        src = Path(a.edit).resolve()
        if not src.is_file():
            fail("NO_EDIT_SOURCE", f"Image to edit not found: {a.edit}")
        extra = ["-i", str(src)]
        task = (f"EDIT the attached image (it is the edit target) using image_gen edit mode.\n{a.prompt}\n"
                f"Keep everything not mentioned unchanged.")
    else:
        task = f"Generate ONE image: {a.prompt}"

    instruction = (
        "Use ONLY your built-in image generation tool (image_gen). Do NOT use scripts/image_gen.py, the OpenAI "
        "Image API, any API key, HTTP calls, or code-drawn images (SVG/canvas/PIL). If the built-in image_gen tool "
        'is unavailable or fails, do NOT fall back to anything; reply exactly "IMAGEGEN_UNAVAILABLE: <reason>" '
        "and stop.\n"
        f"{task}\n"
        f"After generation, copy the final image from $CODEX_HOME/generated_images/... to {rel} "
        "(create ./images if needed, do not overwrite existing files). Reply with the saved path only."
    )

    env = os.environ.copy()
    for k in ("OPENAI_API_KEY", "CODEX_API_KEY"):  # make paid-API use impossible
        env.pop(k, None)

    fd, last_msg = tempfile.mkstemp(prefix="chatgpt-imagegen-", suffix=".txt")
    os.close(fd)
    cmd = [shutil.which(CODEX) or CODEX, "exec", "--skip-git-repo-check", "--sandbox", "workspace-write",
           "--enable", "image_generation", "-C", str(project), "-o", last_msg] + extra + ["-"]
    try:
        p = subprocess.run(cmd, input=instruction, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                           encoding="utf-8", errors="replace", env=env, timeout=a.timeout)
        code, log = p.returncode, p.stdout or ""
    except subprocess.TimeoutExpired:
        fail("TIMEOUT", f"Codex did not finish within {a.timeout}s. Try again or raise --timeout.")
    reply = Path(last_msg).read_text(encoding="utf-8", errors="replace").strip() if os.path.exists(last_msg) else ""
    try:
        os.remove(last_msg)
    except OSError:
        pass

    if "IMAGEGEN_UNAVAILABLE" in reply:
        fail("IMAGEGEN_UNAVAILABLE", reply + f"  (update Codex: {NPM} install -g @openai/codex@latest; "
                                             "check that your ChatGPT plan includes image generation)")
    if code != 0:
        tail = " | ".join(l for l in log.strip().splitlines()[-5:])
        fail("CODEX_EXIT", f"codex exec exited with {code}. Last output: {reply or tail}  "
                           f"(usage limit reached? network? expired login -> {CODEX} login)")
    if not target.is_file():
        fail("NO_FILE", f"Codex finished but {rel} was not created. Codex reply: {reply}")
    size = image_size(target)
    if not size:
        fail("BAD_IMAGE", f"{target} exists but is not a readable PNG/JPEG/WebP image.")
    print(f"OK: {target} ({size[0]}x{size[1]}, {target.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
