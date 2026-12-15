<#
.SYNOPSIS
    一键新建符合 GitHub 工程级纯英文四件套规范的新项目（Windows PowerShell）。
.EXAMPLE
    .\scripts\new-project.ps1 -Name "log-analyzer" -Type project
.EXAMPLE
    .\scripts\new-project.ps1 -Name "my-open-tool" -Type repo -WorkspaceRoot "D:\ai-workspace"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[a-z0-9][a-z0-9_-]*$')]
    [string]$Name,

    [ValidateSet('project', 'repo')]
    [string]$Type = 'project',

    [string]$WorkspaceRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$Now = Get-Date -Format 'yyyy-MM-DD HH:mm'

$ParentDir = if ($Type -eq 'repo') { Join-Path $WorkspaceRoot 'repos' } else { Join-Path $WorkspaceRoot 'projects' }
$ProjectDir = Join-Path $ParentDir $Name

if (Test-Path -LiteralPath $ProjectDir) {
    Write-Error "目标项目已存在：$ProjectDir"
    exit 1
}

# 创建标准四件套与常用纯英文子目录
$SubDirs = @('src', 'plans', 'docs', 'reports', 'archive')
foreach ($sub in $SubDirs) {
    New-Item -ItemType Directory -Path (Join-Path $ProjectDir $sub) -Force | Out-Null
}

$ReadmeContent = @"
# $Name

一句话说明项目定位与使用边界。

## 目录导览

- ``README.md``：项目定位、快速启动与目录说明
- ``PROGRESS.md``：精确到 ``YYYY-MM-DD HH:MM`` 的阶段推进记录（单次 <= 5 行）
- ``ISSUES.md``：Bug、异常与修复闭环台账
- ``.gitignore``：数据、日志、密钥与临时产物隔离规则
- ``src/``：核心源码脚本
- ``plans/``：执行计划与阶段交接单（``handoff.md``）
- ``docs/``：架构与接口说明文档
- ``reports/``：带日期正式交付报告
- ``archive/``：历史旧档与淘汰稿
"@

$ProgressContent = @"
# PROGRESS

- ${Now}：使用 ``new-project.ps1`` 初始化 ``$Name`` 纯英文四件套标准骨架。
"@

$IssuesContent = @"
# ISSUES

| ID | 提出时间 | 类别 | 现象与复现步骤 | 处置方案 / 根因 | 状态 |
|---|---|---|---|---|---|
"@

$GitignoreContent = @"
data/
logs/
exports/
*.db
*.sqlite
*.csv
*.xlsx
*.jsonl
.env
.env.*
*secret*
*key*.json
.venv/
__pycache__/
*.pyc
.DS_Store
Thumbs.db
"@

[System.IO.File]::WriteAllText((Join-Path $ProjectDir 'README.md'), $ReadmeContent, $Utf8NoBom)
[System.IO.File]::WriteAllText((Join-Path $ProjectDir 'PROGRESS.md'), $ProgressContent, $Utf8NoBom)
[System.IO.File]::WriteAllText((Join-Path $ProjectDir 'ISSUES.md'), $IssuesContent, $Utf8NoBom)
[System.IO.File]::WriteAllText((Join-Path $ProjectDir '.gitignore'), $GitignoreContent, $Utf8NoBom)

Write-Host ">>> 已创建标准项目：$ProjectDir" -ForegroundColor Green
Write-Host "提示：别忘了在 rules/workspace-map.md 与 rules/global-snapshot.md 中登记本项目。" -ForegroundColor Cyan
