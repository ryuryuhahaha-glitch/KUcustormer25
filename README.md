# KUcustormer25 — Cursor AI 광고 대행사

[ryuryuhahaha-glitch/KUcustormer25](https://github.com/ryuryuhahaha-glitch/KUcustormer25) 에서 관리하는 Cursor 에이전트·스킬 패키지입니다.

AE → 카피 → 제작 4팀(병렬) → 대표 검수 → 캠페인 바이블까지 **한 번에** 실행합니다.

## 포함 내용

```
.cursor/
├── agents/                    # 팀원 7명
│   ├── ad-ae.md
│   ├── ad-copywriter.md
│   ├── ad-image-team.md
│   ├── ad-video-team.md
│   ├── ad-outdoor-team.md
│   ├── ad-creative-team.md
│   └── ad-ceo-review.md
├── skills/ad-agency/SKILL.md  # 감독 스킬 → /ad-agency
└── rules/ad-campaign-workflow.mdc
```

## 사용법

1. 이 repo를 clone 하거나 `.cursor` 폴더를 프로젝트에 복사
2. Cursor에서 `/ad-agency` 또는 `ad-agency` 스킬 실행
3. 산출물: `campaigns/{캠페인명}/` (로컬, Git 제외)

## 다른 프로젝트에 적용

```powershell
git clone https://github.com/ryuryuhahaha-glitch/KUcustormer25.git _tmp
Copy-Item -Recurse _tmp\.cursor .\your-project\
Remove-Item -Recurse _tmp
```

## GitHub에 올리기 (로컬 → remote)

`scripts\push-to-github.ps1` 실행 또는 아래 참고.

```powershell
git init
git add .cursor/ README.md .gitignore scripts/
git commit -m "Add Cursor AI ad-agency agents and skill"
git branch -M main
git remote add origin https://github.com/ryuryuhahaha-glitch/KUcustormer25.git
git pull origin main --rebase
git push -u origin main
```

Git 미설치 시: [Git for Windows](https://git-scm.com/download/win) 또는 **GitHub Desktop** 사용.
