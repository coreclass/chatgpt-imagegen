---
name: chatgpt-imagegen
description: Generate or edit raster images (photos, illustrations, hero images, banners, thumbnails, icons, product shots) through OpenAI Codex CLI's built-in ChatGPT image tool, using the user's existing ChatGPT subscription login — no OpenAI API key, no paid API calls. Saves to the current project's ./images folder and wires images into websites being built. Use whenever the user asks to make/generate/draw/edit an image or picture, "이미지 만들어줘", "그림 그려줘", "이미지 생성/편집", "ChatGPT 이미지", or when building a website/landing page/document that needs images.
---

# chatgpt-imagegen

Codex CLI(`codex exec`, 비대화형)의 **내장 이미지 생성 도구(`image_gen`)**로 이미지를 생성·편집합니다.
사용자의 **ChatGPT 구독 로그인**으로 동작하며(플랜 사용량에서 차감), **OpenAI API 키·유료 API는 절대 사용하지 않습니다.**
실행은 항상 이 스킬의 `scripts/generate.py`(Python 표준 라이브러리만 사용)로 합니다.

## 절대 규칙
1. `OPENAI_API_KEY`를 요구·설정·사용하지 않는다. `generate.py`는 Codex 실행 시 이 환경변수를 제거한다.
2. 내장 도구가 실패해도 **API 방식(Codex의 `scripts/image_gen.py`, Image API, SDK)으로 자동 전환 금지.** 원인을 안내하고 멈춘다.
3. 사용자가 원하지 않는 한 이미지를 SVG/canvas/코드로 그려 대체하지 않는다.
4. 결과는 **현재 프로젝트의 `images/` 폴더**에 저장. 기존 파일은 덮어쓰지 않는다(스크립트가 `-v2`, `-v3`… 로 저장).
5. Codex가 API 키로 로그인돼 있으면 생성하지 말고 ChatGPT 로그인으로 바꾸도록 안내한다.
6. 로그인(브라우저 인증)은 사용자가 직접 한다. 비밀번호·토큰을 대신 입력하거나 요청하지 않는다.

## 실행 명령 (OS별)
Claude Code 환경 정보의 Platform으로 OS를 판단한다.

| OS | Python | 스크립트 경로 |
|---|---|---|
| Windows (`win32`) | `python` (없으면 `py`). `python3`는 Store 바로가기일 수 있어 쓰지 않음 | `"$env:USERPROFILE\.claude\skills\chatgpt-imagegen\scripts\generate.py"` |
| macOS/Linux | `python3` | `~/.claude/skills/chatgpt-imagegen/scripts/generate.py` |

아래 예시의 `GEN`은 위 표의 `<python> <스크립트 경로>`를 뜻한다. 내부적으로 Windows는 `codex.cmd`/`npm.cmd`, macOS는 `codex`/`npm`을 사용한다.

### 1단계: 환경 점검 (세션 첫 사용 시 1회)
```
GEN --check
```
`OK: ...` 이면 진행. `ERROR[코드]: ...` 이면 아래 문제 해결표대로 사용자에게 안내하고 멈춘다.

### 2단계: 생성 / 편집
현재 프로젝트 루트에서 실행한다. 1장에 보통 30초~2분 → 셸 도구 timeout을 600000ms로 준다.
여러 장이 필요하면 장마다 따로 호출한다(독립적인 이미지는 병렬 실행 가능).

```
# 새 이미지
GEN --prompt "<상세 프롬프트>" --name hero.png

# 기존 이미지 편집 (원본 유지, 새 파일로 저장)
GEN --prompt "Change only: <변경 내용>. Keep everything else unchanged." --name hero-edited.png --edit images/hero.png

# 다른 폴더 기준으로 저장 (그 폴더 아래 images/)
GEN --prompt "..." --name hero.png --project public
```
Windows 실제 예:
```powershell
python "$env:USERPROFILE\.claude\skills\chatgpt-imagegen\scripts\generate.py" --prompt "..." --name hero.png
```
macOS 실제 예:
```bash
python3 ~/.claude/skills/chatgpt-imagegen/scripts/generate.py --prompt "..." --name hero.png
```
참조 이미지(스타일 참고용)도 `--edit`로 첨부하되 프롬프트에 "use the attached image only as a style reference; create a new image"라고 명시한다.

출력의 `OK: <절대경로> (<가로>x<세로>, <바이트> bytes)` 를 확인한 뒤 **Read 도구로 이미지를 열어 직접 검수**하고 사용자에게 경로를 알린다. 의도와 다르면 한 가지만 바꿔 `--edit`로 재시도한다.

### 프롬프트 작성 요령
영어 프롬프트가 안정적이다. 필요한 항목만 사용:
`Asset type(어디에 쓰는지) / Subject / Style / Composition(비율·여백, 예: wide 16:9 landscape, empty space on the left for headline) / Lighting / Color palette / Text (verbatim) / Avoid (no text, no watermark, no logos)`.
이미지 안 글자는 정확한 문구를 따옴표로 지정. 편집은 "change only X; keep Y unchanged"를 명시.

## 웹사이트 제작 시 자동 적용
1. 페이지 구조를 보고 필요한 이미지를 정한다: hero(가로형, 텍스트 여백), 섹션/기능 일러스트, 카드 썸네일, 배경, OG 이미지 등.
2. 사이트 공통 톤(색상·스타일)을 모든 프롬프트에 넣어 일관성 유지.
3. 파일명은 용도별: `hero.png`, `feature-1.png`, `og-image.png`.
4. 코드에 연결 — 정적 HTML: `<img src="images/hero.png" alt="...">`, CSS: `url('../images/hero.png')` (CSS 파일 위치 기준).
   Next.js/Vite/Astro 등 `public/` 폴더가 있으면 `--project public` 으로 생성해 `/images/hero.png`로 참조.
5. 의미 있는 `alt`, `width`/`height`(OK 줄의 크기) 지정, 첫 화면 밖 이미지는 `loading="lazy"`.
6. 적용 후 브라우저로 열어 이미지가 실제로 보이는지 확인.

## 문제 해결
| 코드 | 원인 | 안내 |
|---|---|---|
| (python 실행 불가) | Python 미설치 | Windows: python.org 설치('Add to PATH' 체크) 또는 `winget install Python.Python.3.12` / Mac: `xcode-select --install` |
| `NO_NODE` | Node.js 미설치 | https://nodejs.org LTS (Windows: `winget install OpenJS.NodeJS.LTS`, Mac: `brew install node`) |
| `NO_CODEX` | Codex 미설치 | Windows `npm.cmd install -g @openai/codex` / Mac `npm install -g @openai/codex` 또는 `brew install --cask codex` |
| `NOT_LOGGED_IN` | 로그인 안 됨 | `codex.cmd login`(Win) / `codex login`(Mac) → "Sign in with ChatGPT". 원격 환경은 `codex login --device-auth` |
| `API_KEY_LOGIN` | API 키로 로그인됨 | `codex logout` 후 ChatGPT로 다시 로그인 (유료 API 방지) |
| `IMAGEGEN_UNAVAILABLE` | 내장 도구 사용 불가 | Codex 최신화(`npm install -g @openai/codex@latest`), 플랜이 이미지 생성을 지원하는지 확인. API로 전환하지 않음 |
| `CODEX_EXIT` / `TIMEOUT` | 실행 실패·지연 | 사용량 한도(나중에 재시도), 네트워크, 로그인 만료(`codex login`) |
| `NO_FILE` / `BAD_IMAGE` | 저장 이상 | 1회 재시도. 계속되면 `~/.codex/generated_images/` 에서 원본 확인 |
| `NO_EDIT_SOURCE` / `BAD_PROJECT` / `NO_PROMPT` | 인자 오류 | 경로·인자 확인 |

## 동작 원리
`codex exec --skip-git-repo-check --sandbox workspace-write --enable image_generation -C <프로젝트> -o <임시파일> [-i <원본>] -`
로 지시문을 stdin 전달 → Codex 내장 `imagegen` 스킬이 `image_gen` 도구 호출 → 결과가 `~/.codex/generated_images/<세션>/`에 저장 → Codex가 `./images/`로 복사 → `generate.py`가 파일 존재와 PNG/JPEG/WebP 헤더(가로x세로)를 검증.
