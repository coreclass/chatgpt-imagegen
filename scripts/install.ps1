# chatgpt-imagegen 설치 스크립트 (Windows PowerShell)
#
# 사용법 (저장소 폴더에서):
#   powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1
# 옵션:
#   -InstallCodex   Codex CLI가 없으면 묻지 않고 npm.cmd로 설치
#   -Uninstall      스킬 제거
param(
    [switch]$InstallCodex,
    [switch]$Uninstall
)
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# GitHub에 올린 뒤 'irm ... | iex' 한 줄 설치를 쓰려면 아래 값을 본인 저장소로 바꾸세요.
$RepoSlug = 'perform9347-stack/chatgpt-imagegen'
$Branch   = 'main'

$SkillName = 'chatgpt-imagegen'
$Dest      = Join-Path $env:USERPROFILE ".claude\skills\$SkillName"
$BackupDir = Join-Path $env:USERPROFILE ".claude\skill-backups"
# 설치할 파일/폴더 (저장소 루트 기준)
$Items     = @('SKILL.md', 'README.md', 'README_EN.md', 'LICENSE', 'scripts', 'examples')

function Step($m) { Write-Host "`n▶ $m" -ForegroundColor Cyan }
function Ok($m)   { Write-Host "  ✔ $m" -ForegroundColor Green }
function Warn($m) { Write-Host "  ! $m" -ForegroundColor Yellow }
function Die($m)  { Write-Host "  ✖ $m" -ForegroundColor Red; exit 1 }
function Run-Native([string]$exe, [string[]]$argv) { ((& $exe @argv 2>&1 | ForEach-Object { "$_" }) -join "`n").Trim() }

Write-Host "=== chatgpt-imagegen 설치 (Windows) ===" -ForegroundColor White

if ($Uninstall) {
    if (Test-Path $Dest) { Remove-Item $Dest -Recurse -Force; Ok "제거 완료: $Dest" } else { Warn "설치되어 있지 않습니다." }
    exit 0
}

# 1. OS
Step "운영체제 확인"
if ($env:OS -ne 'Windows_NT') { Die "Windows가 아닙니다. macOS/Linux에서는 scripts/install.sh를 사용하세요." }
Ok ([System.Environment]::OSVersion.VersionString)

# 2. Python (generate.py 실행용, 표준 라이브러리만 사용)
Step "Python 확인"
$Py = $null
foreach ($c in 'python', 'py') {
    if (Get-Command $c -ErrorAction SilentlyContinue) {
        $v = Run-Native $c @('--version')
        if ($v -match 'Python 3\.(\d+)' -and [int]$Matches[1] -ge 8) { $Py = $c; Ok "$c → $v"; break }
    }
}
if (-not $Py) {
    Warn "Python 3.8 이상이 필요합니다. ('python3'는 Microsoft Store 바로가기일 수 있어 사용하지 않습니다)"
    Write-Host "    설치 방법 (둘 중 하나):"
    Write-Host "      1) https://www.python.org/downloads/ 에서 설치 (설치 화면에서 'Add python.exe to PATH' 체크)"
    Write-Host "      2) PowerShell에서: winget install Python.Python.3.12"
    Write-Host "    설치 후 PowerShell 창을 새로 열고 이 스크립트를 다시 실행하세요."
    exit 1
}

# 3. Node.js
Step "Node.js 확인"
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Warn "Node.js가 설치되어 있지 않습니다."
    Write-Host "    설치 방법 (둘 중 하나):"
    Write-Host "      1) https://nodejs.org 에서 LTS 버전 다운로드 후 설치"
    Write-Host "      2) PowerShell에서: winget install OpenJS.NodeJS.LTS"
    Write-Host "    설치 후 PowerShell 창을 새로 열고 이 스크립트를 다시 실행하세요."
    exit 1
}
Ok "node $(Run-Native 'node' @('--version'))"

# 4. Codex CLI
Step "Codex CLI 확인 (codex.cmd)"
if (-not (Get-Command codex.cmd -ErrorAction SilentlyContinue)) {
    Warn "Codex CLI가 설치되어 있지 않습니다."
    $doInstall = $InstallCodex
    if (-not $doInstall) {
        $ans = Read-Host "    지금 'npm.cmd install -g @openai/codex' 로 설치할까요? (Y/n)"
        $doInstall = ($ans -eq '' -or $ans -match '^[Yy]')
    }
    if (-not $doInstall) { Write-Host "    직접 설치: npm.cmd install -g @openai/codex"; exit 1 }
    & npm.cmd install -g @openai/codex
    if (-not (Get-Command codex.cmd -ErrorAction SilentlyContinue)) {
        Die "설치 후에도 codex.cmd를 찾을 수 없습니다. PowerShell 창을 새로 열고 다시 실행하세요."
    }
}
Ok (Run-Native 'codex.cmd' @('--version'))

# 5. 스킬 파일 준비 (저장소 폴더 또는 GitHub에서 다운로드)
Step "스킬 파일 준비"
$Src = $null
if ($PSScriptRoot) {
    $root = Split-Path $PSScriptRoot -Parent
    if (Test-Path (Join-Path $root 'SKILL.md')) { $Src = $root }
}
if (-not $Src) {
    if ($RepoSlug -like 'perform9347-stack/*') { Die "SKILL.md를 찾을 수 없습니다. 저장소를 내려받은 폴더에서 실행하세요." }
    $tmp = Join-Path $env:TEMP "chatgpt-imagegen-$([guid]::NewGuid())"
    New-Item -ItemType Directory -Force $tmp | Out-Null
    $zip = Join-Path $tmp 'repo.zip'
    try {
        Invoke-WebRequest -UseBasicParsing "https://github.com/$RepoSlug/archive/refs/heads/$Branch.zip" -OutFile $zip
        Expand-Archive $zip -DestinationPath $tmp -Force
    } catch { Die "GitHub에서 내려받지 못했습니다: $_" }
    $Src = Get-ChildItem $tmp -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') } | Select-Object -First 1 -ExpandProperty FullName
    if (-not $Src) { Die "내려받은 파일에서 SKILL.md를 찾지 못했습니다." }
}
Ok "원본: $Src"

# 6. 설치 (기존 설치는 백업). 이미 스킬 폴더에서 실행 중이면 복사 생략.
Step "전역 스킬 설치: $Dest"
$sameDir = (Test-Path $Dest) -and ((Resolve-Path $Src).Path.TrimEnd('\') -eq (Resolve-Path $Dest).Path.TrimEnd('\'))
if ($sameDir) {
    Ok "이미 스킬 폴더에서 실행 중입니다 (복사 생략)"
} else {
    if (Test-Path $Dest) {
        New-Item -ItemType Directory -Force $BackupDir | Out-Null
        $bk = Join-Path $BackupDir "$SkillName-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Move-Item $Dest $bk
        Ok "기존 설치 백업: $bk"
    }
    New-Item -ItemType Directory -Force $Dest | Out-Null
    foreach ($it in $Items) {
        $p = Join-Path $Src $it
        if (Test-Path $p) { Copy-Item $p $Dest -Recurse -Force }
    }
    Ok "복사 완료"
}
Get-ChildItem $Dest -Recurse -File | Unblock-File -ErrorAction SilentlyContinue

# 7. 로그인 확인
Step "ChatGPT 로그인 상태 확인"
$login = Run-Native 'codex.cmd' @('login', 'status')
if ($login -match 'ChatGPT') {
    Ok $login
} elseif ($login -match 'API key') {
    Warn "API 키로 로그인되어 있습니다. 이 스킬은 ChatGPT 구독 로그인만 사용합니다."
    Write-Host "    다음 명령을 차례로 실행하세요:  codex.cmd logout   →   codex.cmd login  ('Sign in with ChatGPT' 선택)"
    exit 1
} else {
    Warn "Codex에 로그인되어 있지 않습니다."
    Write-Host "    다음 명령을 실행해 브라우저에서 ChatGPT 계정으로 로그인하세요:  codex.cmd login"
    Write-Host "    로그인 후 다음으로 점검하세요:"
    Write-Host "      $Py `"$Dest\scripts\generate.py`" --check"
    exit 1
}

# 8. 최종 점검
Step "최종 점검"
$check = Run-Native $Py @("$Dest\scripts\generate.py", '--check')
if ($check -match '^OK') { Ok $check } else { Die $check }

Write-Host "`n=== 설치 완료 ===" -ForegroundColor Green
Write-Host "Claude Code를 새로 열고 이렇게 말해 보세요:"
Write-Host "  `"귀여운 고양이 일러스트 이미지 만들어줘`""
Write-Host "  `"images/hero.png 배경을 노을로 바꿔줘`""
Write-Host "생성된 이미지는 현재 프로젝트의 images 폴더에 저장됩니다."
