<#
.SYNOPSIS
    一键初始化标准多 AI 统一工作区骨架（Windows PowerShell）。
.DESCRIPTION
    将本仓库的全部脱敏规则、统一工作流、提示词包、通用模板、全部便携按需技能（handoff-and-audit、
    apple-design、deploy-ai-workflow）以及工作区维护脚本（new-project、audit-workspace）一次性部署到目标目录，
    并自动将占位符 <WORKSPACE_ROOT> 替换为目标绝对路径。默认不覆盖已有文件。
.EXAMPLE
    .\scripts\init-workspace.ps1 -TargetDir "D:\ai-workspace"
.EXAMPLE
    .\scripts\init-workspace.ps1 -TargetDir "E:\ai-workspace" -Force
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$TargetDir,

    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

if (-not (Test-Path -LiteralPath $TargetDir)) {
    New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
}
$ResolvedTarget = (Resolve-Path -LiteralPath $TargetDir).Path.TrimEnd('\', '/')

Write-Host ">>> 初始化多 AI 统一工作区：$ResolvedTarget" -ForegroundColor Cyan

# 1. 创建标准目录骨架
$Dirs = @(
    'repos',
    'projects',
    'rules',
    'rules\templates',
    'scripts',
    'cache',
    'cache\private',
    '.agents\skills\handoff-and-audit',
    '.agents\skills\apple-design',
    '.agents\skills\deploy-ai-workflow'
)
foreach ($d in $Dirs) {
    $full = Join-Path $ResolvedTarget $d
    if (-not (Test-Path -LiteralPath $full)) {
        New-Item -ItemType Directory -Path $full -Force | Out-Null
    }
}

# 2. 文件映射（含全套规则、模板、3 个便携技能、2 个实用脚本）
$CopyPlan = @(
    @{ Src = 'templates\root\AGENTS.md';                    Dst = 'AGENTS.md';                                      Replace = $false },
    @{ Src = 'templates\root\CLAUDE.md';                    Dst = 'CLAUDE.md';                                      Replace = $false },
    @{ Src = 'workflows\unified-workflow.md';               Dst = 'rules\unified-workflow.md';                      Replace = $false },
    @{ Src = 'prompts\prompt-pack.md';                      Dst = 'rules\prompt-pack.md';                           Replace = $true  },
    @{ Src = 'templates\rules\preferences.example.md';      Dst = 'rules\preferences.md';                           Replace = $true  },
    @{ Src = 'templates\rules\workspace-map.example.md';    Dst = 'rules\workspace-map.md';                         Replace = $true  },
    @{ Src = 'templates\rules\global-snapshot.example.md';  Dst = 'rules\global-snapshot.md';                       Replace = $true  },
    @{ Src = 'templates\rules\pitfalls.example.md';         Dst = 'rules\pitfalls.md';                              Replace = $true  },
    @{ Src = 'templates\rules\migration-log.example.md';    Dst = 'rules\migration-log.md';                         Replace = $true  },
    @{ Src = 'templates\docs\project-skeleton.md';          Dst = 'rules\templates\project-skeleton.md';            Replace = $true  },
    @{ Src = 'templates\docs\execution-plan.md';            Dst = 'rules\templates\execution-plan.md';              Replace = $false },
    @{ Src = 'templates\docs\handoff-block.md';             Dst = 'rules\templates\handoff-block.md';               Replace = $false },
    @{ Src = 'templates\docs\troubleshooting-prompt.md';    Dst = 'rules\templates\troubleshooting-prompt.md';      Replace = $false },
    @{ Src = 'templates\docs\rules-audit-prompt.md';        Dst = 'rules\templates\rules-audit-prompt.md';          Replace = $true  },
    @{ Src = 'skills\handoff-and-audit\SKILL.md';           Dst = '.agents\skills\handoff-and-audit\SKILL.md';      Replace = $true  },
    @{ Src = 'skills\apple-design\SKILL.md';                Dst = '.agents\skills\apple-design\SKILL.md';           Replace = $false },
    @{ Src = 'skills\deploy-ai-workflow\SKILL.md';          Dst = '.agents\skills\deploy-ai-workflow\SKILL.md';     Replace = $false },
    @{ Src = 'scripts\new-project.ps1';                     Dst = 'scripts\new-project.ps1';                        Replace = $false },
    @{ Src = 'scripts\audit-workspace.ps1';                 Dst = 'scripts\audit-workspace.ps1';                    Replace = $false }
)

$Created = 0
$Skipped = 0

foreach ($item in $CopyPlan) {
    $srcPath = Join-Path $RepoRoot $item.Src
    $dstPath = Join-Path $ResolvedTarget $item.Dst

    if ((Test-Path -LiteralPath $dstPath) -and (-not $Force)) {
        Write-Host "  [跳过已存在] $($item.Dst)" -ForegroundColor Yellow
        $Skipped++
        continue
    }

    $content = [System.IO.File]::ReadAllText($srcPath, $Utf8NoBom)
    if ($item.Replace) {
        $content = $content.Replace('<WORKSPACE_ROOT>', $ResolvedTarget)
    }
    [System.IO.File]::WriteAllText($dstPath, $content, $Utf8NoBom)
    Write-Host "  [已写入]     $($item.Dst)" -ForegroundColor Green
    $Created++
}

# 3. 高隐私隔离区 .gitignore 兜底
$PrivateGitignore = Join-Path $ResolvedTarget 'cache\private\.gitignore'
if ((-not (Test-Path -LiteralPath $PrivateGitignore)) -or $Force) {
    [System.IO.File]::WriteAllText($PrivateGitignore, "*`n!.gitignore`n", $Utf8NoBom)
}

Write-Host ""
Write-Host ">>> 完成！新建/更新 $Created 个文件，跳过 $Skipped 个已有文件。" -ForegroundColor Cyan
Write-Host "内置已部署：3 个便携技能（handoff-and-audit / apple-design / deploy-ai-workflow）+ 2 个配套脚本（new-project / audit-workspace）。" -ForegroundColor White
Write-Host "下一步建议：" -ForegroundColor White
Write-Host "  1. 运行 $ResolvedTarget\scripts\audit-workspace.ps1 验证全部规则红线与编码。"
Write-Host "  2. 编辑 $ResolvedTarget\rules\preferences.md，把 <PROTECTED_DIRS> 填为你禁止 AI 访问的目录。"
Write-Host "  3. 在编辑器中直接打开 $ResolvedTarget 作为工作区根目录，按需从 rules\prompt-pack.md 复制薄指针。"
