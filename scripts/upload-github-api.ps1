# GitHub API로 파일 일괄 업로드 (Git 없이 push 가능)
# 사용: .\scripts\upload-github-api.ps1 -Token "ghp_xxxx"
# 토큰: GitHub → Settings → Developer settings → Personal access tokens (repo 권한)

param(
    [Parameter(Mandatory = $true)]
    [string]$Token,
    [string]$Owner = "ryuryuhahaha-glitch",
    [string]$Repo = "KUcustormer25",
    [string]$Branch = "main"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path $PSScriptRoot -Parent
$headers = @{
    Authorization = "Bearer $Token"
    Accept        = "application/vnd.github+json"
    "X-GitHub-Api-Version" = "2022-11-28"
}
$base = "https://api.github.com/repos/$Owner/$Repo"

# 업로드할 파일 목록
$files = @(
    ".cursor/agents/ad-ae.md",
    ".cursor/agents/ad-copywriter.md",
    ".cursor/agents/ad-image-team.md",
    ".cursor/agents/ad-video-team.md",
    ".cursor/agents/ad-outdoor-team.md",
    ".cursor/agents/ad-creative-team.md",
    ".cursor/agents/ad-ceo-review.md",
    ".cursor/rules/ad-campaign-workflow.mdc",
    ".cursor/skills/ad-agency/SKILL.md",
    "README.md",
    ".gitignore",
    "scripts/push-to-github.ps1",
    "scripts/upload-github-api.ps1"
)

Write-Host "1) main 브랜치 ref 조회..." -ForegroundColor Cyan
$ref = Invoke-RestMethod -Uri "$base/git/ref/heads/$Branch" -Headers $headers
$baseSha = $ref.object.sha

$commit = Invoke-RestMethod -Uri "$base/git/commits/$baseSha" -Headers $headers
$baseTreeSha = $commit.tree.sha

Write-Host "2) blob 생성 중..." -ForegroundColor Cyan
$treeItems = @()
foreach ($rel in $files) {
    $full = Join-Path $RepoRoot $rel
    if (-not (Test-Path $full)) { Write-Warning "Skip (없음): $rel"; continue }
    $bytes = [System.IO.File]::ReadAllBytes($full)
    $b64 = [Convert]::ToBase64String($bytes)
    $blob = Invoke-RestMethod -Method Post -Uri "$base/git/blobs" -Headers $headers -Body (@{ content = $b64; encoding = "base64" } | ConvertTo-Json) -ContentType "application/json"
    $treeItems += @{ path = $rel -replace '\\','/'; mode = "100644"; type = "blob"; sha = $blob.sha }
    Write-Host "  + $rel"
}

Write-Host "3) tree · commit · ref 업데이트..." -ForegroundColor Cyan
$newTree = Invoke-RestMethod -Method Post -Uri "$base/git/trees" -Headers $headers -Body (@{ base_tree = $baseTreeSha; tree = $treeItems } | ConvertTo-Json -Depth 5) -ContentType "application/json"
$newCommit = Invoke-RestMethod -Method Post -Uri "$base/git/commits" -Headers $headers -Body (@{
    message = "Add Cursor AI ad-agency agents and skill"
    tree    = $newTree.sha
    parents = @($baseSha)
} | ConvertTo-Json) -ContentType "application/json"
Invoke-RestMethod -Method Patch -Uri "$base/git/refs/heads/$Branch" -Headers $headers -Body (@{ sha = $newCommit.sha; force = $false } | ConvertTo-Json) -ContentType "application/json"

Write-Host "완료: https://github.com/$Owner/$Repo" -ForegroundColor Green
