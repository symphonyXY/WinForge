<#
.SYNOPSIS
    WinForge Windows 环境只读体检脚本（零修改、小白友好）
.DESCRIPTION
    规范编号：WF-UX-004、WF-UI-003
    检查 Windows 版本、透明特效开关、winget、Node.js/npm、Python、Git、GitHub CLI、Inno Setup 与 WebView2。
#>
[CmdletBinding()]
param(
    [switch]$Json
)

$ErrorActionPreference = 'SilentlyContinue'

function Get-ToolStatus {
    param(
        [string]$CommandName,
        [string]$VersionArg = '--version'
    )
    $cmd = Get-Command $CommandName -ErrorAction SilentlyContinue
    if (-not $cmd) {
        return [pscustomobject]@{ Installed = $false; Version = ''; Path = '' }
    }
    $ver = ''
    try {
        $raw = & $cmd.Source $VersionArg 2>&1 | Select-Object -First 1
        if ($raw) { $ver = $raw.ToString().Trim() }
    } catch {}
    return [pscustomobject]@{
        Installed = $true
        Version   = $ver
        Path      = $cmd.Source
    }
}

function Find-InnoSetup {
    $cmd = Get-Command 'ISCC.exe' -ErrorAction SilentlyContinue
    if ($cmd) {
        return [pscustomobject]@{ Installed = $true; Path = $cmd.Source }
    }
    $candidates = @(
        (Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6\ISCC.exe'),
        (Join-Path $env:ProgramFiles 'Inno Setup 6\ISCC.exe'),
        (Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 6\ISCC.exe')
    )
    foreach ($p in $candidates) {
        if ($p -and (Test-Path $p)) {
            return [pscustomobject]@{ Installed = $true; Path = $p }
        }
    }
    return [pscustomobject]@{ Installed = $false; Path = '' }
}

function Test-WebView2Installed {
    $regPaths = @(
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}',
        'HKLM:\SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}',
        'HKCU:\Software\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}'
    )
    foreach ($rp in $regPaths) {
        if (Test-Path $rp) {
            $pv = (Get-ItemProperty -Path $rp -Name 'pv' -ErrorAction SilentlyContinue).pv
            if ($pv -and $pv -ne '0.0.0.0') { return $true }
        }
    }
    return $false
}

$osInfo = Get-CimInstance Win32_OperatingSystem
$buildNum = 0
if ($osInfo -and $osInfo.BuildNumber) { [int]::TryParse($osInfo.BuildNumber, [ref]$buildNum) | Out-Null }
$isWin11 = ($buildNum -ge 22000)

$transparencyEnabled = $true
try {
    $pers = Get-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -Name 'EnableTransparency' -ErrorAction SilentlyContinue
    if ($null -ne $pers.EnableTransparency) {
        $transparencyEnabled = ($pers.EnableTransparency -eq 1)
    }
} catch {}

$winget = Get-ToolStatus -CommandName 'winget' -VersionArg '--version'
$node   = Get-ToolStatus -CommandName 'node' -VersionArg '-v'
$npm    = Get-ToolStatus -CommandName 'npm' -VersionArg '-v'
$python = Get-ToolStatus -CommandName 'python' -VersionArg '--version'
if (-not $python.Installed) {
    $python = Get-ToolStatus -CommandName 'py' -VersionArg '--version'
}
$git    = Get-ToolStatus -CommandName 'git' -VersionArg '--version'
$gh     = Get-ToolStatus -CommandName 'gh' -VersionArg '--version'
$inno   = Find-InnoSetup
$wv2    = Test-WebView2Installed

$ghLoggedIn = $false
if ($gh.Installed) {
    & gh auth status 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) { $ghLoggedIn = $true }
}

$report = [pscustomobject]@{
    Windows = [pscustomobject]@{
        Caption             = if ($osInfo) { $osInfo.Caption } else { 'Windows' }
        BuildNumber         = $buildNum
        IsWindows11         = $isWin11
        TransparencyEnabled = $transparencyEnabled
        RecommendedBackdrop = if ($isWin11 -and $transparencyEnabled) { 'acrylic-with-fallback' } else { 'ambient-fallback' }
        WebView2Installed   = $wv2
    }
    Tools = [pscustomobject]@{
        Winget    = $winget
        NodeJS    = $node
        Npm       = $npm
        Python    = $python
        Git       = $git
        GitHubCLI = [pscustomobject]@{
            Installed = $gh.Installed
            Version   = $gh.Version
            LoggedIn  = $ghLoggedIn
        }
        InnoSetup = $inno
    }
}

if ($Json) {
    $report | ConvertTo-Json -Depth 5
    exit 0
}

Write-Host ''
Write-Host '================ WinForge Windows 环境体检报告 ================' -ForegroundColor Cyan
Write-Host ("系统版本：{0} (Build {1})" -f $report.Windows.Caption, $report.Windows.BuildNumber)
Write-Host ("系统透明特效：{0}（推荐液态玻璃底层：{1}）" -f $(if ($transparencyEnabled) { '已开启' } else { '未开启' }), $report.Windows.RecommendedBackdrop)
Write-Host ("Edge WebView2：{0}" -f $(if ($wv2) { '已就绪' } else { '未检测到' }))
Write-Host '---------------------------------------------------------------' -ForegroundColor DarkGray

$rows = @(
    [pscustomobject]@{ 工具 = 'winget（一键安装器）'; 状态 = if ($winget.Installed) { '已就绪' } else { '未安装' }; 版本 = $winget.Version; 补装提示 = 'Microsoft Store 更新“应用安装程序”' },
    [pscustomobject]@{ 工具 = 'Node.js（Electron 主力栈）'; 状态 = if ($node.Installed) { '已就绪' } else { '未安装' }; 版本 = $node.Version; 补装提示 = 'winget install -e --id OpenJS.NodeJS.LTS' },
    [pscustomobject]@{ 工具 = 'Python（数据/自动化栈）'; 状态 = if ($python.Installed) { '已就绪' } else { '未安装' }; 版本 = $python.Version; 补装提示 = 'winget install -e --id Python.Python.3.12' },
    [pscustomobject]@{ 工具 = 'Git（版本存档与上传）'; 状态 = if ($git.Installed) { '已就绪' } else { '未安装' }; 版本 = $git.Version; 补装提示 = 'winget install -e --id Git.Git' },
    [pscustomobject]@{ 工具 = 'GitHub CLI（仓库/Release）'; 状态 = if ($gh.Installed) { if ($ghLoggedIn) { '已就绪且已登录' } else { '已安装（未登录）' } } else { '未安装' }; 版本 = $gh.Version; 补装提示 = 'winget install -e --id GitHub.cli' },
    [pscustomobject]@{ 工具 = 'Inno Setup（Python 安装包）'; 状态 = if ($inno.Installed) { '已就绪' } else { '未安装（仅Python打包需）' }; 版本 = if ($inno.Installed) { '已找到 ISCC' } else { '' }; 补装提示 = 'winget install -e --id JRSoftware.InnoSetup' }
)

$rows | Format-Table -AutoSize
Write-Host '===============================================================' -ForegroundColor Cyan
