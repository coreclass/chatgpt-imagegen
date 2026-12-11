#!/usr/bin/env bash
# chatgpt-imagegen 설치 스크립트 (macOS / Linux)
#
# 사용법 (저장소 폴더에서):
#   bash scripts/install.sh
# 옵션:
#   --install-codex   Codex CLI가 없으면 묻지 않고 npm으로 설치
#   --uninstall       스킬 제거
set -uo pipefail

# GitHub에 올린 뒤 'curl ... | bash' 한 줄 설치를 쓰려면 아래 값을 본인 저장소로 바꾸세요.
REPO_SLUG="perform9347-stack/chatgpt-imagegen"
BRANCH="main"

SKILL_NAME="chatgpt-imagegen"
DEST="$HOME/.claude/skills/$SKILL_NAME"
BACKUP_DIR="$HOME/.claude/skill-backups"
ITEMS="SKILL.md README.md README_EN.md LICENSE scripts examples"
INSTALL_CODEX=0; UNINSTALL=0
for a in "$@"; do
  case "$a" in
    --install-codex) INSTALL_CODEX=1;;
    --uninstall) UNINSTALL=1;;
  esac
done

step() { printf '\n\033[36m▶ %s\033[0m\n' "$1"; }
ok()   { printf '  \033[32m✔ %s\033[0m\n' "$1"; }
warn() { printf '  \033[33m! %s\033[0m\n' "$1"; }
die()  { printf '  \033[31m✖ %s\033[0m\n' "$1"; exit 1; }

echo "=== chatgpt-imagegen 설치 (macOS/Linux) ==="

if [ "$UNINSTALL" = 1 ]; then
  if [ -d "$DEST" ]; then rm -rf "$DEST"; ok "제거 완료: $DEST"; else warn "설치되어 있지 않습니다."; fi
  exit 0
fi

# 1. OS
step "운영체제 확인"
OS="$(uname -s)"
case "$OS" in
  Darwin) ok "macOS $(sw_vers -productVersion 2>/dev/null)";;
  Linux)  ok "Linux";;
  *) die "지원하지 않는 OS입니다 ($OS). Windows에서는 scripts/install.ps1을 사용하세요.";;
esac

# 2. Python
step "Python 확인"
if command -v python3 >/dev/null 2>&1 && python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 8) else 1)' 2>/dev/null; then
  ok "$(python3 --version 2>&1)"
else
  warn "Python 3.8 이상이 필요합니다."
  echo "    macOS: xcode-select --install  (또는 brew install python)"
  echo "    Linux: sudo apt install python3  (배포판에 맞게)"
  exit 1
fi

# 3. Node.js
step "Node.js 확인"
if ! command -v node >/dev/null 2>&1; then
  warn "Node.js가 설치되어 있지 않습니다."
  echo "    설치 방법 (둘 중 하나):"
  echo "      1) https://nodejs.org 에서 LTS 버전 다운로드 후 설치"
  echo "      2) Homebrew 사용 시: brew install node"
  echo "    설치 후 터미널을 새로 열고 이 스크립트를 다시 실행하세요."
  exit 1
fi
ok "node $(node --version)"

# 4. Codex CLI
step "Codex CLI 확인 (codex)"
if ! command -v codex >/dev/null 2>&1; then
  warn "Codex CLI가 설치되어 있지 않습니다."
  if [ "$INSTALL_CODEX" != 1 ]; then
    if [ -t 0 ]; then
      read -r -p "    지금 'npm install -g @openai/codex' 로 설치할까요? (Y/n) " ans
    else
      ans="n"
    fi
    case "${ans:-Y}" in [Yy]*) INSTALL_CODEX=1;; esac
  fi
  if [ "$INSTALL_CODEX" != 1 ]; then
    echo "    직접 설치: npm install -g @openai/codex   (또는 brew install --cask codex)"
    exit 1
  fi
  npm install -g @openai/codex || die "설치 실패. 권한 오류라면 nodejs.org 설치본 또는 Homebrew Node를 쓰거나 'sudo npm install -g @openai/codex'를 직접 실행하세요."
  command -v codex >/dev/null 2>&1 || die "설치 후에도 codex를 찾을 수 없습니다. 터미널을 새로 열고 다시 실행하세요."
fi
ok "$(codex --version 2>&1)"

# 5. 스킬 파일 준비
step "스킬 파일 준비"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." 2>/dev/null && pwd)"
if [ -f "$ROOT/SKILL.md" ]; then
  SRC="$ROOT"
else
  case "$REPO_SLUG" in perform9347-stack/*) die "SKILL.md를 찾을 수 없습니다. 저장소를 내려받은 폴더에서 실행하세요.";; esac
  TMP="$(mktemp -d)"
  curl -fsSL "https://github.com/$REPO_SLUG/archive/refs/heads/$BRANCH.tar.gz" | tar -xz -C "$TMP" || die "GitHub에서 내려받지 못했습니다."
  SRC="$(find "$TMP" -maxdepth 2 -name SKILL.md -print -quit | xargs dirname 2>/dev/null)"
  [ -n "$SRC" ] || die "내려받은 파일에서 SKILL.md를 찾지 못했습니다."
fi
ok "원본: $SRC"

# 6. 설치
step "전역 스킬 설치: $DEST"
if [ -d "$DEST" ] && [ "$(cd "$SRC" && pwd -P)" = "$(cd "$DEST" && pwd -P)" ]; then
  ok "이미 스킬 폴더에서 실행 중입니다 (복사 생략)"
else
  if [ -d "$DEST" ]; then
    mkdir -p "$BACKUP_DIR"
    BK="$BACKUP_DIR/$SKILL_NAME-$(date +%Y%m%d-%H%M%S)"
    mv "$DEST" "$BK"; ok "기존 설치 백업: $BK"
  fi
  mkdir -p "$DEST"
  for it in $ITEMS; do [ -e "$SRC/$it" ] && cp -R "$SRC/$it" "$DEST/"; done
  ok "복사 완료"
fi
chmod +x "$DEST/scripts/"*.sh "$DEST/scripts/"*.py 2>/dev/null
xattr -dr com.apple.quarantine "$DEST" 2>/dev/null || true

# 7. 로그인 확인
step "ChatGPT 로그인 상태 확인"
LOGIN="$(codex login status 2>&1)"
if echo "$LOGIN" | grep -q "ChatGPT"; then
  ok "$LOGIN"
elif echo "$LOGIN" | grep -qi "API key"; then
  warn "API 키로 로그인되어 있습니다. 이 스킬은 ChatGPT 구독 로그인만 사용합니다."
  echo "    다음 명령을 차례로 실행하세요:  codex logout   →   codex login  ('Sign in with ChatGPT' 선택)"
  exit 1
else
  warn "Codex에 로그인되어 있지 않습니다."
  echo "    다음 명령으로 브라우저에서 ChatGPT 계정 로그인:  codex login"
  echo "    (원격/SSH 환경이면: codex login --device-auth)"
  echo "    로그인 후 점검:  python3 $DEST/scripts/generate.py --check"
  exit 1
fi

# 8. 최종 점검
step "최종 점검"
CHECK="$(python3 "$DEST/scripts/generate.py" --check 2>&1)"
echo "$CHECK" | grep -q '^OK' && ok "$CHECK" || die "$CHECK"

printf '\n\033[32m=== 설치 완료 ===\033[0m\n'
echo "Claude Code를 새로 열고 이렇게 말해 보세요:"
echo '  "귀여운 고양이 일러스트 이미지 만들어줘"'
echo '  "images/hero.png 배경을 노을로 바꿔줘"'
echo "생성된 이미지는 현재 프로젝트의 images 폴더에 저장됩니다."
