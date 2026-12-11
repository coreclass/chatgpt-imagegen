# chatgpt-imagegen

**A Claude Code skill that generates and edits images with your existing ChatGPT subscription**

[한국어](README.md) · MIT License

Ask Claude Code to "make an image" and this skill runs the **built-in image generation tool** of [OpenAI Codex CLI](https://github.com/openai/codex) non-interactively (`codex exec`). The result is saved to the current project's `images/` folder.

- ✅ **No API key needed.** You sign in with the ChatGPT account you already use.
- ✅ **No paid API calls.** If the built-in tool fails, the skill explains why. It never switches to the API.
- ✅ **Generate and edit.** For example, "change only the background to a sunset". The original stays untouched and the result is saved as a new file.
- ✅ **Website-aware.** When building a site, it creates hero and section images and links them in your HTML/CSS.
- ✅ **Windows and macOS.** On Windows PowerShell it uses `npm.cmd` and `codex.cmd`.

> ⚠️ Image generation **counts toward your ChatGPT plan's usage limits**. It may not work on plans without image generation (for example, Free). See [Codex pricing](https://developers.openai.com/codex/pricing).

---

## File structure

```
chatgpt-imagegen/
├── SKILL.md          Core instructions (read by Claude Code)
├── README.md         Korean guide
├── README_EN.md      English guide
├── scripts/
│   ├── install.ps1   Windows installer
│   ├── install.sh    macOS/Linux installer
│   └── generate.py   Generate/edit runner (Python standard library only)
├── examples/         Usage examples
├── LICENSE           MIT
└── .gitignore        Keeps credentials and generated images out of git
```

## Requirements

| Item | Check | If missing |
|---|---|---|
| [Claude Code](https://claude.com/claude-code) | `claude --version` | Install from the official site |
| Python 3.8+ | Win: `python --version` / Mac: `python3 --version` | Win: install from [python.org](https://www.python.org/downloads/) and tick "Add python.exe to PATH" / Mac: `xcode-select --install` |
| Node.js 18+ | `node --version` | Install the LTS version from [nodejs.org](https://nodejs.org) |
| Codex CLI | Win: `codex.cmd --version` / Mac: `codex --version` | The installer offers to install it |
| Paid ChatGPT plan (Plus/Pro/Business, …) | — | — |

## Install (3 steps)

### 1. Download this repository
- **Without Git:** click the green **Code → Download ZIP** button and unzip it.
- **With Git:**
  ```bash
  git clone https://github.com/perform9347-stack/chatgpt-imagegen.git
  cd chatgpt-imagegen
  ```

### 2. Run the installer

**Windows:** open PowerShell in the unzipped folder and run the command below. (Typing `powershell` in File Explorer's address bar opens it in that folder.)
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1
```

**macOS:**
```bash
bash scripts/install.sh
```

The installer does three things:
1. It checks your OS, Python, Node.js and Codex CLI. If Codex is missing, it asks whether to install it.
2. It installs the skill to `~/.claude/skills/chatgpt-imagegen/`. Any previous install is backed up to `~/.claude/skill-backups/`.
3. It checks your ChatGPT login and image generation support.

### 3. Sign in with ChatGPT (first time only)
If the installer says you are not logged in, run the command below. Choose **Sign in with ChatGPT** in the browser, then run the installer again.
```powershell
codex.cmd login     # Windows
```
```bash
codex login         # macOS
```
> On remote or headless machines, use `codex login --device-auth`.

You are done when you see `=== 설치 완료 ===` (Installation complete). **Restart Claude Code.**

---

## Usage examples

Just ask Claude Code. The skill starts automatically.

```
Make a cozy cafe illustration
```
```
In images/cafe.png, change only the cup color to blue
```
```
Build a landing page for a yoga studio, and generate a hero image plus 3 class images for it
```

More examples are in [examples/README.md](examples/README.md).

### Run directly (without Claude Code)
```powershell
# Windows
python "$env:USERPROFILE\.claude\skills\chatgpt-imagegen\scripts\generate.py" --prompt "a cute orange cat on a desk, flat illustration" --name cat.png
python "$env:USERPROFILE\.claude\skills\chatgpt-imagegen\scripts\generate.py" --prompt "Change only: add a red scarf. Keep everything else unchanged." --name cat-scarf.png --edit images\cat.png
```
```bash
# macOS
python3 ~/.claude/skills/chatgpt-imagegen/scripts/generate.py --prompt "a cute orange cat on a desk, flat illustration" --name cat.png
python3 ~/.claude/skills/chatgpt-imagegen/scripts/generate.py --prompt "Change only: add a red scarf." --name cat-scarf.png --edit images/cat.png
```
On success it prints `OK: <path> (<width>x<height>, <bytes> bytes)`.

| Option | Meaning |
|---|---|
| `--prompt` | What to create (or what to change when editing) |
| `--name` | Output file name (never overwrites: `-v2`, `-v3`, … are added) |
| `--edit` | Image to edit, or a reference image |
| `--project` | Base folder (default: current folder; output goes to `<folder>/images/`) |
| `--timeout` | Max wait in seconds (default 900) |
| `--check` | Only check installation and login |

## How it works
1. `generate.py` checks Node.js, Codex and your ChatGPT login.
2. It runs `codex exec --sandbox workspace-write --enable image_generation [-i source] -` with `OPENAI_API_KEY` removed from the environment.
3. Codex's built-in `image_gen` tool creates the image under `~/.codex/generated_images/…`.
4. Codex copies the image to `<project>/images/`.
5. `generate.py` checks that the file exists and has a valid image header (width x height).

## Troubleshooting

| Message | Cause | Fix |
|---|---|---|
| `python` not found | Python missing | See Requirements |
| `ERROR[NO_NODE]` | Node.js missing | Install the LTS version from nodejs.org (Windows: `winget install OpenJS.NodeJS.LTS`) |
| `ERROR[NO_CODEX]` | Codex missing | `npm.cmd install -g @openai/codex` (Win) / `npm install -g @openai/codex` (Mac) |
| `ERROR[NOT_LOGGED_IN]` | Not signed in | `codex.cmd login` / `codex login` |
| `ERROR[API_KEY_LOGIN]` | Signed in with an API key | `codex logout`, then `codex login` and choose ChatGPT |
| `ERROR[IMAGEGEN_UNAVAILABLE]` | Image tool unavailable | Update Codex (`npm install -g @openai/codex@latest`) and check that your plan supports image generation |
| `ERROR[CODEX_EXIT]`, `ERROR[TIMEOUT]` | Run failed or timed out | Usage limit reached (retry later), network problem, or expired login |
| PowerShell says scripts are disabled | Execution policy | Run with `powershell -ExecutionPolicy Bypass -File ...` |

## Uninstall
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1 -Uninstall
```
```bash
bash scripts/install.sh --uninstall
```

## Privacy and security
- The skill **never stores or reads credentials**. Codex manages authentication itself in `~/.codex/`.
- `.gitignore` excludes `auth.json`, `.env`, key files and generated `images/`, so they are not committed.
- Prompts are sent to OpenAI through Codex. Do not put sensitive data in prompts.

## Verification status

| Item | Status |
|---|---|
| Windows 10 + Python 3.12 + Codex CLI 0.175.0 + ChatGPT login: generate | ✅ Tested for real |
| Windows: edit an existing image (`--edit`) | ✅ Tested for real |
| `codex exec` non-interactive mode | ✅ Tested for real |
| Windows installer (`scripts/install.ps1`) | ✅ Tested for real |
| macOS (`scripts/install.sh`, `python3 generate.py`) | ⚠️ Written but **not tested on a real Mac** |
| Linux | ⚠️ Not tested |
| Free plan | ❓ Not verified. Image generation may be unavailable on it. |

The official web docs did not confirm the `image_gen` tool name, the edit flow or the save location (`~/.codex/generated_images`). These were confirmed from the `imagegen` skill bundled with Codex CLI 0.175.0 and from actual runs. Behavior may change in future Codex releases.

## License
[MIT](LICENSE)

OpenAI, ChatGPT and Codex are trademarks of OpenAI. This is an unofficial project, not affiliated with OpenAI or Anthropic.
