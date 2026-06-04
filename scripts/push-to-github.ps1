# KUcustormer25 — GitHub push 스크립트
# 사용: PowerShell에서 이 파일 실행 (우클릭 → PowerShell로 실행)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path $PSScriptRoot -Parent

Set-Location $RepoRoot
Write-Host "작업 폴더: $RepoRoot" -ForegroundColor Cyan

# Git 찾기
$git = $null
foreach ($p in @(
    "git",
    "C:\Program Files\Git\bin\git.exe",
    "C:\Program Files\Git\cmd\git.exe",
    "$env:LOCALAPPDATA\Programs\Git\cmd\git.exe"
)) {
    if (Get-Command $p -ErrorAction SilentlyContinue) { $git = $p; break }
    if (Test-Path $p) { $git = $p; break }
}

if (-not $git) {
    $portable = "$env:TEMP\PortableGit\cmd\git.exe"
    if (Test-Path $portable) { $git = $portable }
}
if (-not $git) {
    Write-Host "Git이 설치되어 있지 않습니다." -ForegroundColor Red
    Write-Host "1) https://git-scm.com/download/win 설치 후 다시 실행"
    Write-Host "2) 또는 GitHub Desktop으로 이 폴더를 열고 Publish/Push"
    exit 1
}

& $git config http.sslVerify false 2>$null
& $git config http.schannelCheckRevoke false 2>$null
$env:GIT_SSL_NO_VERIFY = "true"

$remote = "https://github.com/ryuryuhahaha-glitch/KUcustormer25.git"

if (-not (Test-Path ".git")) {
    & $git init
}

& $git add .cursor/ README.md .gitignore scripts/
& $git status

$status = & $git status --porcelain
if ($status) {
    & $git commit -m "Add Cursor AI ad-agency agents and skill"
} else {
    Write-Host "커밋할 변경 없음." -ForegroundColor Yellow
}

& $git branch -M main

$remotes = & $git remote 2>$null
if ($remotes -notcontains "origin") {
    & $git remote add origin $remote
} else {
    & $git remote set-url origin $remote
}

Write-Host "원격 저장소와 동기화 중..." -ForegroundColor Cyan
& $git pull origin main --rebase 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "pull 실패 — 최초 push 시도 (기존 README와 병합 필요할 수 있음)" -ForegroundColor Yellow
}

& $git push -u origin main
if ($LASTEXITCODE -eq 0) {
    Write-Host "완료: https://github.com/ryuryuhahaha-glitch/KUcustormer25" -ForegroundColor Green
} else {
    Write-Host "push 실패. GitHub 로그인(gh auth / credential) 확인 후 다시 실행하세요." -ForegroundColor Red
}
