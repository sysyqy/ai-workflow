<#
.SYNOPSIS
    完工前工作区根目录与规则硬指标一键自检脚本（Windows PowerShell）。
.EXAMPLE
    .\scripts\audit-workspace.ps1 -WorkspaceRoot "D:\ai-workspace"
#>
[CmdletBinding()]
param(
    [string]$WorkspaceRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$Utf8Strict = New-Object System.Text.UTF8Encoding($false, $true)
$Resolved = (Resolve-Path -LiteralPath $WorkspaceRoot).Path
$Failures = 0

Write-Host ">>> 工作区合规自检：$Resolved" -ForegroundColor Cyan

# 1. 根目录白名单检查
$AllowedRoot = @('AGENTS.md', 'CLAUDE.md', '.agents', 'repos', 'projects', 'rules', 'cache', 'scripts')
$RootItems = Get-ChildItem -LiteralPath $Resolved -Force | Select-Object -ExpandProperty Name
$Unexpected = $RootItems | Where-Object { $AllowedRoot -notcontains $_ }
if ($Unexpected) {
    Write-Host "  [FAIL] 根目录存在白名单外杂项：$($Unexpected -join ', ')" -ForegroundColor Red
    $Failures++
} else {
    Write-Host "  [PASS] 根目录白名单整洁（$($RootItems -join ', ')）" -ForegroundColor Green
}

# 2. AGENTS.md 行数与零括号校验
$AgentsPath = Join-Path $Resolved 'AGENTS.md'
if (Test-Path -LiteralPath $AgentsPath) {
    $AgentsText = [System.IO.File]::ReadAllText($AgentsPath, $Utf8Strict)
    $AgentsLines = (Get-Content -LiteralPath $AgentsPath -Encoding UTF8).Count
    $Parens = ([regex]::Matches($AgentsText, '[()（）]')).Count
    if ($AgentsLines -le 45 -and $Parens -eq 0) {
        Write-Host "  [PASS] AGENTS.md：$AgentsLines/45 行，零括号" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] AGENTS.md：lines=$AgentsLines (上限 45), parens=$Parens (应为 0)" -ForegroundColor Red
        $Failures++
    }
} else {
    Write-Host "  [FAIL] 缺少根目录 AGENTS.md" -ForegroundColor Red
    $Failures++
}

# 3. CLAUDE.md 独立一行裸写 @AGENTS.md 校验
$ClaudePath = Join-Path $Resolved 'CLAUDE.md'
if (Test-Path -LiteralPath $ClaudePath) {
    $ClaudeLines = Get-Content -LiteralPath $ClaudePath -Encoding UTF8
    if (($ClaudeLines -contains '@AGENTS.md') -and ($ClaudeLines.Count -le 10)) {
        Write-Host "  [PASS] CLAUDE.md：独立裸写 @AGENTS.md（$($ClaudeLines.Count)/10 行）" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] CLAUDE.md：未检测到独立一行裸写 @AGENTS.md 或超过 10 行" -ForegroundColor Red
        $Failures++
    }
} else {
    Write-Host "  [FAIL] 缺少根目录 CLAUDE.md" -ForegroundColor Red
    $Failures++
}

# 4. 快照与避坑账本行数校验 + UTF-8 编码核验
$SnapshotPath = Join-Path $Resolved 'rules\global-snapshot.md'
if (Test-Path -LiteralPath $SnapshotPath) {
    $SnapLines = (Get-Content -LiteralPath $SnapshotPath -Encoding UTF8).Count
    if ($SnapLines -le 100) {
        Write-Host "  [PASS] rules/global-snapshot.md：$SnapLines/100 行" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] rules/global-snapshot.md 超限：$SnapLines > 100 行" -ForegroundColor Red
        $Failures++
    }
}

$PitfallsPath = Join-Path $Resolved 'rules\pitfalls.md'
if (Test-Path -LiteralPath $PitfallsPath) {
    $PitLines = (Get-Content -LiteralPath $PitfallsPath -Encoding UTF8).Count
    if ($PitLines -le 35) {
        Write-Host "  [PASS] rules/pitfalls.md：$PitLines/35 行" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] rules/pitfalls.md 超限：$PitLines > 35 行" -ForegroundColor Red
        $Failures++
    }
}

# 5. 检查便携技能是否存在且 UTF-8 无乱码
$SkillFiles = Get-ChildItem -Path (Join-Path $Resolved '.agents\skills') -Filter 'SKILL.md' -Recurse -ErrorAction SilentlyContinue
$BadUtf8 = 0
foreach ($sf in $SkillFiles) {
    try {
        $t = $Utf8Strict.GetString([System.IO.File]::ReadAllBytes($sf.FullName))
        if ($t.Contains([char]0xFFFD)) { $BadUtf8++ }
    } catch { $BadUtf8++ }
}
if ($SkillFiles.Count -ge 1 -and $BadUtf8 -eq 0) {
    Write-Host "  [PASS] 便携按需技能就绪：$($SkillFiles.Count) 个（UTF-8 无乱码）" -ForegroundColor Green
} else {
    Write-Host "  [FAIL] 技能检测异常：count=$($SkillFiles.Count), badUtf8=$BadUtf8" -ForegroundColor Red
    $Failures++
}

Write-Host ""
if ($Failures -eq 0) {
    Write-Host ">>> 全部自检通过（0 异常）。" -ForegroundColor Green
    exit 0
} else {
    Write-Host ">>> 发现 $Failures 项未通过，请修复后再交付。" -ForegroundColor Red
    exit 1
}
