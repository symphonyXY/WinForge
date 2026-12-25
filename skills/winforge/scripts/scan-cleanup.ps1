<#
.SYNOPSIS
    WinForge 任务收尾无用文件安全扫描器（严格只读，绝不自动删除）
.DESCRIPTION
    规范编号：WF-CLN-001
    扫描目标程序文件夹中的构建残留、运行缓存与临时日志文件，输出通俗中文说明与占用体积供用户确认。
    硬编码保护源码目录、配置文件、.git、docs、assets、用户数据与最终 release\*.exe 安装包。
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectPath,

    [switch]$Json
)

$ErrorActionPreference = 'SilentlyContinue'

if (-not (Test-Path $ProjectPath)) {
    Write-Error "找不到项目目录：$ProjectPath"
    exit 1
}

$rootFull = (Resolve-Path $ProjectPath).Path.TrimEnd('\', '/')

function Get-DirectorySizeBytes {
    param([string]$TargetPath)
    if (-not (Test-Path $TargetPath)) { return 0 }
    $item = Get-Item -LiteralPath $TargetPath -Force
    if (-not $item.PSIsContainer) { return [long]$item.Length }
    $sum = (Get-ChildItem -LiteralPath $TargetPath -Recurse -File -Force | Measure-Object -Property Length -Sum).Sum
    if ($null -eq $sum) { return 0 }
    return [long]$sum
}

function Format-Size {
    param([long]$Bytes)
    if ($Bytes -ge 1GB) { return ('{0:N2} GB' -f ($Bytes / 1GB)) }
    if ($Bytes -ge 1MB) { return ('{0:N2} MB' -f ($Bytes / 1MB)) }
    if ($Bytes -ge 1KB) { return ('{0:N1} KB' -f ($Bytes / 1KB)) }
    return ("$Bytes B")
}

# Hard-coded protected paths / extensions (NEVER suggest for deletion)
function Test-IsProtected {
    param([string]$RelativePath)
    $norm = ($RelativePath -replace '/', '\').TrimStart('\').ToLowerInvariant()
    if ($norm -match '^(src|app|docs|assets|data|user-data|\.git)(\\|$)') { return $true }
    if ($norm -match '^release\\[^\\]+\.(exe|msi|zip)$') { return $true }
    if ($norm -match '^(package\.json|package-lock\.json|requirements\.txt|pyproject\.toml|\.gitignore|readme\.md)$') { return $true }
    if ($norm -match '\.(db|sqlite|sqlite3|ico|png|jpg|jpeg|svg|iss)$') { return $true }
    return $false
}

$candidates = New-Object System.Collections.Generic.List[object]
$seenPaths = New-Object System.Collections.Generic.HashSet[string]

function Add-Candidate {
    param(
        [string]$FullPath,
        [string]$PlainReason,
        [string]$Category
    )
    if (-not (Test-Path -LiteralPath $FullPath)) { return }
    $resolved = (Resolve-Path -LiteralPath $FullPath).Path
    if (-not $resolved.StartsWith($rootFull, [System.StringComparison]::OrdinalIgnoreCase)) { return }
    $rel = $resolved.Substring($rootFull.Length).TrimStart('\', '/')
    if ([string]::IsNullOrWhiteSpace($rel)) { return }
    if (Test-IsProtected -RelativePath $rel) { return }
    if ($seenPaths.Contains($rel.ToLowerInvariant())) { return }

    [void]$seenPaths.Add($rel.ToLowerInvariant())
    $bytes = Get-DirectorySizeBytes -TargetPath $resolved
    $candidates.Add([pscustomobject]@{
        Index        = $candidates.Count + 1
        RelativePath = $rel
        FullPath     = $resolved
        Category     = $Category
        PlainReason  = $PlainReason
        SizeBytes    = $bytes
        SizeText     = (Format-Size -Bytes $bytes)
    })
}

# 1. Exact known build/temp intermediate directories & files
$knownItems = @(
    @{ Rel = 'release\win-unpacked';               Cat = '打包半成品'; Reason = '打包 .exe 时生成的中间散装目录，安装包已生成，删掉不影响运行' },
    @{ Rel = 'release\builder-effective-config.yaml'; Cat = '打包记录'; Reason = 'electron-builder 自动留下的临时配置记录，可放心清理' },
    @{ Rel = 'release\builder-debug.yml';          Cat = '打包日志';   Reason = '打包过程的调试信息记录，可放心清理' },
    @{ Rel = 'dist';                               Cat = '构建中转';   Reason = 'PyInstaller/前端打包留下的中转输出目录（最终安装包已在 release 目录）' },
    @{ Rel = 'build\pyinstaller';                  Cat = '编译缓存';   Reason = 'Python 打包时的临时缓存目录，下次打包会自动重建' },
    @{ Rel = '.pytest_cache';                      Cat = '测试缓存';   Reason = '运行自检测试留下的临时缓存，可放心清理' },
    @{ Rel = '.vite';                              Cat = '预览缓存';   Reason = '前端热预览缓存，下次运行会自动重建' },
    @{ Rel = '.cache';                             Cat = '临时缓存';   Reason = '工具运行产生的临时缓存文件夹' },
    @{ Rel = 'tmp';                                Cat = '临时目录';   Reason = '本次任务产生的临时工作文件' },
    @{ Rel = 'temp';                               Cat = '临时目录';   Reason = '本次任务产生的临时工作文件' }
)

foreach ($entry in $knownItems) {
    $full = Join-Path $rootFull $entry.Rel
    if (Test-Path -LiteralPath $full) {
        Add-Candidate -FullPath $full -PlainReason $entry.Reason -Category $entry.Cat
    }
}

# Check root 'build' only if it looks like PyInstaller temp (contains *.toc or warns), NOT Electron buildResources
$rootBuild = Join-Path $rootFull 'build'
if (Test-Path -LiteralPath $rootBuild) {
    $hasPyInstallerMarkers = @(Get-ChildItem -LiteralPath $rootBuild -Recurse -Include '*.toc', 'warn-*.txt', 'xref-*.html' -ErrorAction SilentlyContinue).Count -gt 0
    if ($hasPyInstallerMarkers) {
        Add-Candidate -FullPath $rootBuild -PlainReason 'Python 打包（PyInstaller）生成的临时中转文件夹，删掉不影响源码与最终安装包' -Category '编译缓存'
    }
}

# 2. Recursive Python __pycache__ directories (skipping node_modules / .venv / .git)
Get-ChildItem -LiteralPath $rootFull -Directory -Recurse -Force -ErrorAction SilentlyContinue | Where-Object {
    $_.Name -eq '__pycache__' -and $_.FullName -notmatch '\\(node_modules|\.venv|venv|\.git)\\'
} | ForEach-Object {
    Add-Candidate -FullPath $_.FullName -PlainReason 'Python 自动生成的运行加速缓存，删掉无任何影响' -Category '运行缓存'
}

# 3. Root-level stray log/tmp/bak files
Get-ChildItem -LiteralPath $rootFull -File -Force -ErrorAction SilentlyContinue | Where-Object {
    $_.Extension -in @('.log', '.tmp', '.bak') -or $_.Name -match '^(npm-debug|yarn-error|debug)\.log$'
} | ForEach-Object {
    Add-Candidate -FullPath $_.FullName -PlainReason '开发或调试过程中产生的临时日志/备份文件' -Category '临时日志'
}

$totalBytes = ($candidates | Measure-Object -Property SizeBytes -Sum).Sum
if ($null -eq $totalBytes) { $totalBytes = 0 }

$result = [pscustomobject]@{
    ProjectPath    = $rootFull
    ItemCount      = $candidates.Count
    TotalSizeBytes = [long]$totalBytes
    TotalSizeText  = (Format-Size -Bytes ([long]$totalBytes))
    Items          = $candidates.ToArray()
}

if ($Json) {
    $result | ConvertTo-Json -Depth 5
    exit 0
}

Write-Host ''
Write-Host '================ WinForge 无用文件扫描清单（仅预览，未删除） ================' -ForegroundColor Cyan
if ($candidates.Count -eq 0) {
    Write-Host '项目文件夹非常干净，未发现需要清理的临时/缓存文件！' -ForegroundColor Green
} else {
    $candidates | Select-Object @{N='序号';E={$_.Index}}, @{N='文件/文件夹';E={$_.RelativePath}}, @{N='占用空间';E={$_.SizeText}}, @{N='大白话说明';E={$_.PlainReason}} | Format-Table -AutoSize
    Write-Host ("合计可释放空间：{0}（共 {1} 项）" -f $result.TotalSizeText, $result.ItemCount) -ForegroundColor Yellow
    Write-Host '安全保障：以上清单已自动避开源码、配置、用户数据与 release 目录下的最终 .exe 安装包。' -ForegroundColor Gray
}
Write-Host '=============================================================================' -ForegroundColor Cyan
