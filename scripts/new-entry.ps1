# Dev Log - 새 항목 추가
# 사용법: .\scripts\new-entry.ps1 [-Project "project-slug"] [-WhatDone "..."]

param(
    [string]$Project = "",
    [string]$WhatDone = ""
)

$LogDir = "$PSScriptRoot\..\src\content\projects"
$Today = Get-Date -Format "yyyy-MM-dd"

# 프로젝트 선택
if (-not $Project) {
    $files = Get-ChildItem $LogDir -Filter "*.md" | Select-Object -ExpandProperty BaseName
    Write-Host "`n프로젝트 목록:" -ForegroundColor Cyan
    for ($i = 0; $i -lt $files.Count; $i++) {
        Write-Host "  [$i] $($files[$i])"
    }
    Write-Host "  [n] 새 프로젝트 생성"
    $choice = Read-Host "`n선택"

    if ($choice -eq 'n') {
        $Project = Read-Host "프로젝트 슬러그 (예: my-project)"
        $ProjectName = Read-Host "프로젝트 이름"
        $Description = Read-Host "설명 (선택)"
        $Tags = Read-Host "태그 (쉼표 구분, 예: claude-code,react)"

        $TagArray = ($Tags -split ',') | ForEach-Object { "`"$($_.Trim())`"" }
        $TagStr = $TagArray -join ', '

        $NewFile = "$LogDir\$Project.md"
        @"
---
name: "$ProjectName"
description: "$Description"
status: active
startDate: $Today
tags: [$TagStr]
draft: false
---
"@ | Set-Content $NewFile -Encoding UTF8
        Write-Host "`n✓ 새 프로젝트 생성: $NewFile" -ForegroundColor Green
    } else {
        $Project = $files[$choice]
    }
}

$LogFile = "$LogDir\$Project.md"

if (-not (Test-Path $LogFile)) {
    Write-Host "프로젝트 파일을 찾을 수 없습니다: $LogFile" -ForegroundColor Red
    exit 1
}

# 오늘 날짜 항목이 이미 있는지 확인
$content = Get-Content $LogFile -Raw
if ($content -match "## $Today") {
    Write-Host "`n오늘($Today) 항목이 이미 있습니다. 파일을 열어서 수정하세요." -ForegroundColor Yellow
} else {
    # 새 항목 추가
    $Entry = @"

## $Today

**한 것:** $WhatDone
**배운 것:**
**다음에 할 것:**
"@
    Add-Content $LogFile $Entry -Encoding UTF8
    Write-Host "`n✓ $Today 항목 추가됨" -ForegroundColor Green
}

# 파일 열기 (VS Code가 있으면 VS Code로, 없으면 메모장)
if (Get-Command code -ErrorAction SilentlyContinue) {
    code $LogFile
} else {
    notepad $LogFile
}
