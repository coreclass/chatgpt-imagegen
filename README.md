# chatgpt-imagegen

**Claude Code에서 내 ChatGPT 구독으로 이미지를 만들고 고치는 스킬**

[English](README_EN.md) · MIT License

Claude Code에게 "이미지 만들어줘"라고 말하면 [OpenAI Codex CLI](https://github.com/openai/codex)의 **내장 이미지 생성 도구**를 비대화형(`codex exec`)으로 실행합니다. 결과는 현재 프로젝트의 `images/` 폴더에 저장됩니다.

- ✅ **API 키가 필요 없습니다.** 이미 쓰고 있는 ChatGPT 계정으로 로그인합니다.
- ✅ **유료 API를 호출하지 않습니다.** 내장 도구가 실패해도 API 방식으로 넘어가지 않고 원인만 알려 줍니다.
- ✅ **새로 만들기와 편집을 모두 지원합니다.** 예: "배경만 노을로 바꿔줘". 원본은 그대로 두고 새 파일로 저장합니다.
- ✅ **웹사이트를 만들 때 바로 적용합니다.** 히어로·섹션 이미지를 만들어 HTML/CSS에 연결합니다.
- ✅ **Windows와 macOS를 지원합니다.** Windows PowerShell에서는 `npm.cmd`, `codex.cmd`를 사용합니다.

> ⚠️ 이미지 생성은 **ChatGPT 플랜 사용량에서 차감**됩니다. 이미지 생성이 되지 않는 플랜(예: 무료 플랜)에서는 동작하지 않을 수 있습니다. 자세한 내용은 [Codex 요금 안내](https://developers.openai.com/codex/pricing)를 참고하세요.

---

## 파일 구조

```
chatgpt-imagegen/
├── SKILL.md          핵심 실행 지침 (Claude Code가 읽는 파일)
├── README.md         한글 사용 가이드
├── README_EN.md      영문 사용 가이드
├── scripts/
│   ├── install.ps1   Windows 설치 스크립트
│   ├── install.sh    macOS/Linux 설치 스크립트
│   └── generate.py   이미지 생성·편집 실행 스크립트 (Python 표준 라이브러리만 사용)
├── examples/         사용 예시
├── LICENSE           MIT
└── .gitignore        인증정보·생성 이미지 업로드 방지
```

## 준비물

| 항목 | 확인 방법 | 없을 때 |
|---|---|---|
| [Claude Code](https://claude.com/claude-code) | `claude --version` | 공식 사이트에서 설치 |
| Python 3.8 이상 | Win: `python --version` / Mac: `python3 --version` | Win: [python.org](https://www.python.org/downloads/)에서 설치 ('Add python.exe to PATH' 체크) / Mac: `xcode-select --install` |
| Node.js 18 이상 | `node --version` | [nodejs.org](https://nodejs.org)에서 LTS 설치 |
| Codex CLI | Win: `codex.cmd --version` / Mac: `codex --version` | 설치 스크립트가 설치해 줍니다 |
| ChatGPT 유료 구독 (Plus/Pro/Business 등) | — | — |

## 설치 (3단계)

### 1단계: 이 저장소 내려받기
- **Git이 없을 때:** 이 페이지 위쪽의 초록색 **Code → Download ZIP**을 누른 뒤 압축을 풉니다.
- **Git이 있을 때:**
  ```bash
  git clone https://github.com/perform9347-stack/chatgpt-imagegen.git
  cd chatgpt-imagegen
  ```

### 2단계: 설치 스크립트 실행

**Windows:** 압축을 푼 폴더에서 PowerShell을 열고 아래 명령을 실행합니다. (탐색기 주소창에 `powershell`을 입력하고 Enter를 누르면 그 폴더에서 열립니다.)
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1
```

**macOS:** 터미널에서 저장소 폴더로 이동한 뒤 실행합니다.
```bash
bash scripts/install.sh
```

설치 스크립트가 하는 일은 다음과 같습니다.
1. 운영체제, Python, Node.js, Codex CLI를 확인합니다. Codex가 없으면 설치할지 묻습니다.
2. `~/.claude/skills/chatgpt-imagegen/`에 스킬을 설치합니다. 기존에 설치된 것은 `~/.claude/skill-backups/`에 백업합니다.
3. ChatGPT 로그인 상태와 이미지 생성 기능을 점검합니다.

### 3단계: ChatGPT로 로그인 (처음 한 번만)
설치 중에 "로그인되어 있지 않습니다"라고 나오면 아래 명령을 실행합니다. 브라우저가 열리면 **Sign in with ChatGPT**를 선택해 로그인하고, 설치 스크립트를 다시 실행합니다.
```powershell
codex.cmd login     # Windows
```
```bash
codex login         # macOS
```
> 원격·SSH 환경처럼 브라우저가 없는 곳에서는 `codex login --device-auth`를 사용합니다.

마지막에 `=== 설치 완료 ===`가 보이면 끝입니다. **Claude Code를 새로 열어 주세요.**

---

## 사용 예시

Claude Code에 그냥 말하면 됩니다. 스킬이 자동으로 실행됩니다.

```
따뜻한 분위기의 카페 일러스트 만들어줘
```
```
images/cafe.png 에서 컵 색깔만 파란색으로 바꿔줘
```
```
요가 스튜디오 랜딩페이지 만들어줘. 히어로 이미지랑 수업 소개 이미지 3장도 생성해서 넣어줘
```
```
이 사진(images/product.jpg) 스타일을 참고해서 비슷한 느낌의 배너 만들어줘
```

더 많은 예시와 직접 실행하는 명령어는 [examples/README.md](examples/README.md)에 있습니다.

### 직접 실행 (Claude Code 없이)
```powershell
# Windows: 생성
python "$env:USERPROFILE\.claude\skills\chatgpt-imagegen\scripts\generate.py" --prompt "a cute orange cat on a desk, flat illustration" --name cat.png
# Windows: 편집
python "$env:USERPROFILE\.claude\skills\chatgpt-imagegen\scripts\generate.py" --prompt "Change only: add a red scarf. Keep everything else unchanged." --name cat-scarf.png --edit images\cat.png
```
```bash
# macOS: 생성 / 편집
python3 ~/.claude/skills/chatgpt-imagegen/scripts/generate.py --prompt "a cute orange cat on a desk, flat illustration" --name cat.png
python3 ~/.claude/skills/chatgpt-imagegen/scripts/generate.py --prompt "Change only: add a red scarf." --name cat-scarf.png --edit images/cat.png
```
성공하면 `OK: <저장 경로> (<가로>x<세로>, <크기> bytes)`가 출력됩니다. 점검만 하려면 `--check`를 붙입니다.

| 옵션 | 설명 |
|---|---|
| `--prompt` | 만들 이미지 설명 (편집이면 바꿀 내용) |
| `--name` | 저장 파일명 (같은 이름이 있으면 `-v2`, `-v3`…로 저장) |
| `--edit` | 편집할 이미지 또는 참고 이미지 |
| `--project` | 기준 폴더 (기본값: 현재 폴더, 저장 위치는 `<폴더>/images/`) |
| `--timeout` | 최대 대기 시간(초), 기본값 900 |
| `--check` | 설치·로그인 상태만 점검 |

---

## 동작 방식

```
Claude Code ──(SKILL.md)──▶ scripts/generate.py
                            │ 1. Node·Codex 설치, ChatGPT 로그인 확인
                            │ 2. OPENAI_API_KEY를 지운 상태로 실행
                            ▼
        codex exec --sandbox workspace-write --enable image_generation [-i 원본] -
                            │ Codex 내장 image_gen 도구 (ChatGPT 구독 사용량)
                            ▼
        ~/.codex/generated_images/…  ──복사──▶  <프로젝트>/images/파일.png
                            │ 3. 파일이 있는지, 이미지 헤더(가로x세로)가 올바른지 확인
```

## 문제 해결

| 메시지 | 원인 | 해결 |
|---|---|---|
| `python`을 찾을 수 없음 | Python 없음 | 준비물 표 참고 |
| `ERROR[NO_NODE]` | Node.js 없음 | [nodejs.org](https://nodejs.org) LTS 설치 (Windows: `winget install OpenJS.NodeJS.LTS`) |
| `ERROR[NO_CODEX]` | Codex 없음 | Windows `npm.cmd install -g @openai/codex` / Mac `npm install -g @openai/codex` |
| `ERROR[NOT_LOGGED_IN]` | 로그인 안 됨 | `codex.cmd login` (Mac: `codex login`) |
| `ERROR[API_KEY_LOGIN]` | API 키로 로그인되어 있음 | `codex logout` → `codex login` 후 ChatGPT 선택 |
| `ERROR[IMAGEGEN_UNAVAILABLE]` | 이미지 도구를 쓸 수 없음 | Codex 업데이트(`npm install -g @openai/codex@latest`), 이미지 생성이 되는 플랜인지 확인 |
| `ERROR[CODEX_EXIT]`, `ERROR[TIMEOUT]` | 실행 실패·지연 | 사용량 한도 도달(잠시 후 재시도), 인터넷 연결, 로그인 만료 확인 |
| `스크립트를 실행할 수 없습니다` (Windows) | 실행 정책 | 명령 앞에 `powershell -ExecutionPolicy Bypass -File`을 붙여 실행 |
| `'codex'은(는) … 인식되지 않습니다` | PATH 미반영 | PowerShell 창을 새로 열기 |

## 제거
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1 -Uninstall   # Windows
```
```bash
bash scripts/install.sh --uninstall                                         # macOS
```

## 개인정보와 보안
- 이 스킬은 **로그인 정보를 저장하거나 읽지 않습니다.** 인증은 Codex가 `~/.codex/`에서 직접 관리합니다.
- `auth.json`, `.env`, 키 파일, 생성된 이미지(`images/`)는 `.gitignore`에 등록되어 있어 커밋되지 않습니다.
- 생성 요청 내용(프롬프트)은 Codex를 통해 OpenAI로 전송됩니다. 민감한 정보는 프롬프트에 넣지 마세요.

## 검증 현황 (정직한 표기)

| 항목 | 상태 |
|---|---|
| Windows 10 + Python 3.12 + Codex CLI 0.175.0 + ChatGPT 로그인: 생성 | ✅ 실제 테스트 완료 |
| Windows: 기존 이미지 편집 (`--edit`) | ✅ 실제 테스트 완료 |
| `codex exec` 비대화형 실행 | ✅ 실제 테스트 완료 |
| Windows 설치 스크립트 (`scripts/install.ps1`) | ✅ 실제 테스트 완료 |
| macOS (`scripts/install.sh`, `python3 generate.py`) | ⚠️ 스크립트는 작성했지만 **실제 Mac에서는 테스트하지 않았습니다.** |
| Linux | ⚠️ 테스트하지 않음 |
| 무료 플랜 | ❓ 확인하지 않음. 공식 요금 안내 기준으로 이미지 생성이 되지 않을 수 있습니다. |

`image_gen` 도구 이름, 편집 방식, 저장 위치(`~/.codex/generated_images`)는 공식 웹 문서로는 확인하지 못했습니다. 설치된 Codex CLI 0.175.0에 들어 있는 `imagegen` 스킬 문서와 실제 실행 결과로 확인했습니다. Codex가 업데이트되면 동작이 달라질 수 있습니다.

## 라이선스
[MIT](LICENSE)

OpenAI, ChatGPT, Codex는 OpenAI의 상표입니다. 이 프로젝트는 OpenAI 또는 Anthropic과 관련이 없는 비공식 프로젝트입니다.
