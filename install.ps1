<#
.SYNOPSIS
    WinForge v1.0.0 小白一键安装 / 更新 / 卸载向导（同时支持 Antigravity 插件与多工具/工作区独立 Skill）
.DESCRIPTION
    规范编号：WF-INST-001、WF-INST-002、WF-INST-003
    兼容 Windows PowerShell 5.1+，支持交互式中文菜单、Windows 图形化文件夹选择框、旧版文件自动清除与命令行参数模式。
    - 插件完整安装：支持已实机验证的 Antigravity 与自定义目录，实时展示真实安装绝对路径。
    - 独立 Skill 安装：完整支持 Antigravity、Claude Code、Codex（.agents / .codex）、Cursor，
      可直接安装到指定程序文件夹/工作区、AI 工具全局目录或自定义完整路径。
    - 更新自动清旧：同目录更新采用临时暂存 + 净盘替换，100% 清除旧版废弃文件与空目录并输出清理明细；
      更新后自动巡检其他位置旧版残留，经确认可一键清理。
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1 -Mode Plugin -Target Antigravity -Force
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1 -Mode Skill -Scope Workspace -WorkspacePath "D:\MyApps\Pomodoro" -Target Antigravity -Force
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1 -Mode Skill -Scope Global -Target ClaudeCode -Force
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1 -Mode Skill -Scope Global -Target Codex -Force
#>
[CmdletBinding()]
param(
    [ValidateSet('Interactive', 'Plugin', 'Skill', 'Uninstall')]
    [string]$Mode = 'Interactive',

    [ValidateSet('Global', 'Workspace')]
    [string]$Scope = 'Global',

    [ValidateSet('Antigravity', 'ClaudeCode', 'Codex', 'CodexHome', 'Cursor', 'Direct', 'Custom')]
    [string]$Target = 'Antigravity',

    [string]$WorkspacePath = '',

    [string]$CustomPath = '',

    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$RepoRoot = [System.IO.Path]::GetFullPath((Split-Path -Parent $MyInvocation.MyCommand.Path)).TrimEnd('\')
$SkillSource = [System.IO.Path]::GetFullPath((Join-Path $RepoRoot 'skills\winforge')).TrimEnd('\')
$HomeDir = [System.IO.Path]::GetFullPath($env:USERPROFILE).TrimEnd('\')

function Write-Banner {
    Write-Host ''
    Write-Host '====================================================================' -ForegroundColor Cyan
    Write-Host '           WinForge v1.0.0 — Windows 小白 Vibe Coding 工坊' -ForegroundColor Cyan
    Write-Host '  支持【Antigravity 插件安装】与【独立 Skill 安装（全局 / 工作区）】' -ForegroundColor Gray
    Write-Host '====================================================================' -ForegroundColor Cyan
    Write-Host ''
}

function Normalize-UserPath {
    param([string]$RawPath)

    if ([string]::IsNullOrWhiteSpace($RawPath)) {
        return ''
    }

    $cleaned = $RawPath.Trim()
    if (($cleaned.StartsWith('"') -and $cleaned.EndsWith('"')) -or ($cleaned.StartsWith("'") -and $cleaned.EndsWith("'"))) {
        if ($cleaned.Length -ge 2) {
            $cleaned = $cleaned.Substring(1, $cleaned.Length - 2).Trim()
        }
    }
    if ([string]::IsNullOrWhiteSpace($cleaned)) {
        return ''
    }

    $expanded = [System.Environment]::ExpandEnvironmentVariables($cleaned)
    $fullPath = [System.IO.Path]::GetFullPath($expanded)
    if ($fullPath.Length -gt 3) {
        $fullPath = $fullPath.TrimEnd('\', '/')
    }
    return $fullPath
}

function Test-IsSameOrSubPath {
    param(
        [string]$CandidatePath,
        [string]$BasePath
    )

    $c = (Normalize-UserPath $CandidatePath).TrimEnd('\')
    $b = (Normalize-UserPath $BasePath).TrimEnd('\')
    if ([string]::IsNullOrWhiteSpace($c) -or [string]::IsNullOrWhiteSpace($b)) {
        return $false
    }
    if ($c.Equals($b, [System.StringComparison]::OrdinalIgnoreCase)) {
        return $true
    }
    return $c.StartsWith($b + '\', [System.StringComparison]::OrdinalIgnoreCase)
}

function Assert-SafeDestination {
    param(
        [string]$Destination,
        [string]$OperationLabel = '安装'
    )

    $normDest = Normalize-UserPath $Destination
    if ([string]::IsNullOrWhiteSpace($normDest)) {
        throw '目标路径不能为空。'
    }

    $rootPath = [System.IO.Path]::GetPathRoot($normDest).TrimEnd('\')
    if ($normDest.TrimEnd('\').Equals($rootPath, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "出于安全保护，禁止直接对磁盘根目录 ($normDest) 执行$OperationLabel。"
    }

    if ((Test-IsSameOrSubPath -CandidatePath $RepoRoot -BasePath $normDest) -or
        ($normDest.Equals($RepoRoot, [System.StringComparison]::OrdinalIgnoreCase))) {
        throw "安全拦截：目标路径 ($normDest) 是 WinForge 源码仓库本身或其父目录，为防误删源码已阻止$OperationLabel。"
    }

    if ((Test-IsSameOrSubPath -CandidatePath $normDest -BasePath $SkillSource) -or
        (Test-IsSameOrSubPath -CandidatePath $SkillSource -BasePath $normDest)) {
        throw "安全拦截：目标路径 ($normDest) 与 WinForge 技能源目录冲突，请更换其他程序文件夹或工作区。"
    }
}

function Get-FolderSizeText {
    param([string]$FolderPath)

    if (-not (Test-Path -LiteralPath $FolderPath)) {
        return '0 KB'
    }
    $bytes = 0L
    $files = @(Get-ChildItem -LiteralPath $FolderPath -Recurse -Force -File -ErrorAction SilentlyContinue)
    foreach ($f in $files) {
        $bytes += $f.Length
    }
    if ($bytes -ge 1MB) {
        return ('{0:N2} MB' -f ($bytes / 1MB))
    }
    return ('{0:N1} KB' -f ([Math]::Max($bytes / 1KB, 0.1)))
}

function Get-RelativeEntries {
    param(
        [string]$RootDir,
        [ValidateSet('File', 'Directory')]
        [string]$Kind = 'File'
    )

    $map = @{}
    if (-not (Test-Path -LiteralPath $RootDir)) {
        return $map
    }

    $normRoot = (Normalize-UserPath $RootDir).TrimEnd('\')
    $prefix = $normRoot + '\'
    $items = if ($Kind -eq 'File') {
        @(Get-ChildItem -LiteralPath $normRoot -Recurse -Force -File -ErrorAction SilentlyContinue)
    } else {
        @(Get-ChildItem -LiteralPath $normRoot -Recurse -Force -Directory -ErrorAction SilentlyContinue)
    }

    foreach ($item in $items) {
        if ($item.FullName.StartsWith($prefix, [System.StringComparison]::OrdinalIgnoreCase)) {
            $rel = $item.FullName.Substring($prefix.Length)
            $map[$rel.ToLowerInvariant()] = $rel
        }
    }
    return $map
}

function Get-UpdateDiffSummary {
    param(
        [string]$OldDir,
        [string]$NewStagingDir
    )

    $oldFiles = Get-RelativeEntries -RootDir $OldDir -Kind 'File'
    $newFiles = Get-RelativeEntries -RootDir $NewStagingDir -Kind 'File'
    $oldDirs  = Get-RelativeEntries -RootDir $OldDir -Kind 'Directory'
    $newDirs  = Get-RelativeEntries -RootDir $NewStagingDir -Kind 'Directory'

    $obsoleteFiles = @()
    foreach ($k in $oldFiles.Keys) {
        if (-not $newFiles.ContainsKey($k)) {
            $obsoleteFiles += $oldFiles[$k]
        }
    }

    $obsoleteDirs = @()
    foreach ($k in $oldDirs.Keys) {
        if (-not $newDirs.ContainsKey($k)) {
            $obsoleteDirs += $oldDirs[$k]
        }
    }

    $addedFiles = @()
    foreach ($k in $newFiles.Keys) {
        if (-not $oldFiles.ContainsKey($k)) {
            $addedFiles += $newFiles[$k]
        }
    }

    return @{
        OldFileCount  = $oldFiles.Count
        NewFileCount  = $newFiles.Count
        ObsoleteFiles = @($obsoleteFiles | Sort-Object)
        ObsoleteDirs  = @($obsoleteDirs | Sort-Object)
        AddedFiles    = @($addedFiles | Sort-Object)
    }
}

function Write-UpdateCleanupReport {
    param(
        [hashtable]$InstallResult
    )

    if (-not $InstallResult.IsUpdate -or -not $InstallResult.Diff) {
        return
    }

    $diff = $InstallResult.Diff
    $obsFiles = @($diff.ObsoleteFiles)
    $obsDirs  = @($diff.ObsoleteDirs)
    $added    = @($diff.AddedFiles)

    Write-Host ''
    Write-Host '旧版文件更新清理报告：' -ForegroundColor Yellow
    if ($obsFiles.Count -gt 0 -or $obsDirs.Count -gt 0) {
        Write-Host ("  - 已彻底清除 {0} 个旧版废弃文件、{1} 个旧版废弃目录：" -f $obsFiles.Count, $obsDirs.Count) -ForegroundColor Green
        $previewList = @()
        foreach ($f in $obsFiles) { $previewList += $f }
        foreach ($d in $obsDirs)  { $previewList += ($d + '\') }
        $maxShow = 15
        for ($i = 0; $i -lt [Math]::Min($previewList.Count, $maxShow); $i++) {
            Write-Host ("      × {0}" -f $previewList[$i]) -ForegroundColor DarkYellow
        }
        if ($previewList.Count -gt $maxShow) {
            Write-Host ("      ... 以及其他 {0} 项旧版条目" -f ($previewList.Count - $maxShow)) -ForegroundColor DarkGray
        }
    } else {
        Write-Host ("  - 旧目录已完整净盘替换，无多余旧版废弃文件残留（已同步写入 {0} 个最新文件）。" -f $diff.NewFileCount) -ForegroundColor Green
    }

    if ($added.Count -gt 0) {
        Write-Host ("  - 本次同步新增 {0} 个新版文件。" -f $added.Count) -ForegroundColor Gray
    }
}

function Get-DirectoryStatusText {
    param(
        [string]$DestPath,
        [string]$DetectRoot = ''
    )

    if (Test-Path -LiteralPath $DestPath) {
        return @{ Text = '[已安装 WinForge，更新将自动清除旧版文件]'; Color = 'Yellow' }
    }
    if (-not [string]::IsNullOrWhiteSpace($DetectRoot) -and (Test-Path -LiteralPath $DetectRoot)) {
        return @{ Text = '[已检测到工具目录]'; Color = 'Green' }
    }
    return @{ Text = '[首次安装将自动创建]'; Color = 'DarkGray' }
}

function Write-MenuOptionWithPath {
    param(
        [string]$IndexLabel,
        [string]$Title,
        [string]$DestPath,
        [string]$DetectRoot = '',
        [ConsoleColor]$TitleColor = 'White'
    )

    $status = Get-DirectoryStatusText -DestPath $DestPath -DetectRoot $DetectRoot
    Write-Host ("  [{0}] {1} " -f $IndexLabel, $Title) -ForegroundColor $TitleColor -NoNewline
    Write-Host $status.Text -ForegroundColor $status.Color
    Write-Host ("      安装位置: {0}" -f $DestPath) -ForegroundColor DarkCyan
}

function Select-FolderDialog {
    param(
        [string]$Description = '请选择目标程序文件夹 / 工作区',
        [string]$InitialPath = ''
    )

    if (-not [System.Environment]::UserInteractive) {
        Write-Host '当前处于非交互式会话，无法弹出图形化窗口，请直接输入路径。' -ForegroundColor Yellow
        return ''
    }

    if ([System.Threading.Thread]::CurrentThread.GetApartmentState() -ne [System.Threading.ApartmentState]::STA) {
        Write-Host '当前 PowerShell 线程模式不支持图形化对话框，请直接粘贴或拖入文件夹路径。' -ForegroundColor Yellow
        return ''
    }

    $owner = $null
    $dialog = $null
    try {
        Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
        $owner = New-Object System.Windows.Forms.Form
        $owner.TopMost = $true
        $owner.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
        $owner.Opacity = 0
        $owner.ShowInTaskbar = $false

        $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
        $dialog.Description = $Description
        $dialog.ShowNewFolderButton = $true
        if (-not [string]::IsNullOrWhiteSpace($InitialPath) -and (Test-Path -LiteralPath $InitialPath)) {
            $dialog.SelectedPath = $InitialPath
        }

        $result = $dialog.ShowDialog($owner)
        if ($result -eq [System.Windows.Forms.DialogResult]::OK -and -not [string]::IsNullOrWhiteSpace($dialog.SelectedPath)) {
            return (Normalize-UserPath $dialog.SelectedPath)
        }
        return ''
    } catch {
        Write-Host "图形化文件夹选择框调用失败（$($_.Exception.Message)），请直接输入或拖入文件夹路径。" -ForegroundColor Yellow
        return ''
    } finally {
        if ($dialog) { $dialog.Dispose() }
        if ($owner) { $owner.Dispose() }
    }
}

function Read-FolderPathInteractive {
    param(
        [string]$Title,
        [string]$DialogDescription,
        [string]$DefaultPath = '',
        [switch]$AllowDefault,
        [switch]$DisallowRepoRoot
    )

    while ($true) {
        Write-Host ''
        Write-Host $Title -ForegroundColor White
        Write-Host '  - 可直接粘贴路径，或把文件夹从资源管理器拖进窗口后按回车' -ForegroundColor Gray
        Write-Host '  - 输入 B 可弹出 Windows 图形化“浏览文件夹”窗口鼠标点选' -ForegroundColor Green
        if ($AllowDefault -and -not [string]::IsNullOrWhiteSpace($DefaultPath)) {
            Write-Host ("  - 直接按回车将使用当前目录：{0}" -f $DefaultPath) -ForegroundColor Gray
        }
        Write-Host '  - 输入 Q 可退出向导' -ForegroundColor DarkGray

        $raw = Read-Host '请输入路径 / B(浏览) / Q(退出)'
        if ($raw -match '^[Qq]$') {
            Write-Host '已退出安装向导。' -ForegroundColor Yellow
            exit 0
        }

        if ($raw -match '^[Bb]$') {
            $initDir = if ($AllowDefault -and -not [string]::IsNullOrWhiteSpace($DefaultPath) -and (Test-Path -LiteralPath $DefaultPath)) {
                $DefaultPath
            } else {
                $HomeDir
            }
            $picked = Select-FolderDialog -Description $DialogDescription -InitialPath $initDir
            if ([string]::IsNullOrWhiteSpace($picked)) {
                Write-Host '未选择文件夹，请重新输入或再次按 B 选择。' -ForegroundColor Yellow
                continue
            }
            Write-Host ("已选择文件夹：{0}" -f $picked) -ForegroundColor Cyan
            $candidate = $picked
        } elseif ([string]::IsNullOrWhiteSpace($raw)) {
            if ($AllowDefault -and -not [string]::IsNullOrWhiteSpace($DefaultPath)) {
                $candidate = Normalize-UserPath $DefaultPath
            } else {
                Write-Host '路径不能为空，请重新输入或按 B 浏览选择。' -ForegroundColor Yellow
                continue
            }
        } else {
            try {
                $candidate = Normalize-UserPath $raw
            } catch {
                Write-Host "路径格式无效（$($_.Exception.Message)），请重新输入。" -ForegroundColor Red
                continue
            }
        }

        if ($DisallowRepoRoot -and (Test-IsSameOrSubPath -CandidatePath $candidate -BasePath $RepoRoot)) {
            Write-Host ("提醒：你选择的路径 ({0}) 位于 WinForge 源码仓库内部，请选择你要开发的其他程序文件夹 / 工作区！" -f $candidate) -ForegroundColor Yellow
            continue
        }

        return $candidate
    }
}

function Get-TargetDisplayName {
    param(
        [string]$InstallMode,
        [string]$InstallScope,
        [string]$InstallTarget
    )

    if ($InstallMode -eq 'Plugin') {
        switch ($InstallTarget) {
            'Antigravity' { return 'Antigravity' }
            'Custom'      { return '自定义目录' }
            default       { return $InstallTarget }
        }
    }

    if ($InstallScope -eq 'Workspace') {
        switch ($InstallTarget) {
            'Antigravity' { return '通用工作区（Antigravity / Codex，.agents）' }
            'Codex'       { return '通用工作区（Antigravity / Codex，.agents）' }
            'ClaudeCode'  { return 'Claude Code 工作区（.claude）' }
            'CodexHome'   { return 'Codex 专用工作区（.codex）' }
            'Cursor'      { return 'Cursor 工作区（.cursor）' }
            'Direct'      { return '程序文件夹直装（skills\winforge）' }
            'Custom'      { return '自定义完整路径' }
            default       { return $InstallTarget }
        }
    } else {
        switch ($InstallTarget) {
            'Antigravity' { return 'Antigravity 全局 Skill' }
            'ClaudeCode'  { return 'Claude Code 全局 Skill' }
            'Codex'       { return 'Codex / 通用全局 Skill（.agents）' }
            'CodexHome'   { return 'Codex 专用全局 Skill（.codex）' }
            'Cursor'      { return 'Cursor 全局 Skill' }
            'Custom'      { return '自定义完整路径' }
            default       { return $InstallTarget }
        }
    }
}

function Resolve-InstallDestination {
    param(
        [string]$InstallMode,
        [string]$InstallScope = 'Global',
        [string]$InstallTarget = 'Antigravity',
        [string]$TargetWorkspacePath = '',
        [string]$UserCustomPath = ''
    )

    if ($InstallTarget -eq 'Custom') {
        $normCustom = Normalize-UserPath $UserCustomPath
        if ([string]::IsNullOrWhiteSpace($normCustom)) {
            throw '选择自定义路径时必须提供目标文件夹路径（-CustomPath）。'
        }
        return $normCustom
    }

    if ($InstallMode -eq 'Plugin') {
        if ($InstallScope -eq 'Workspace') {
            $normWs = Normalize-UserPath $TargetWorkspacePath
            if ([string]::IsNullOrWhiteSpace($normWs)) {
                throw '工作区插件安装模式必须提供程序文件夹/工作区路径（-WorkspacePath）。'
            }
            switch ($InstallTarget) {
                'Antigravity' { return (Join-Path $normWs '.agents\plugins\winforge') }
                default       { throw "当前插件安装仅面向已实机验证的 Antigravity；[$InstallTarget] 请使用独立 Skill 安装模式（-Mode Skill）。" }
            }
        }

        switch ($InstallTarget) {
            'Antigravity' { return (Join-Path $HomeDir '.gemini\config\plugins\winforge') }
            default       { throw "当前插件安装仅面向已实机验证的 Antigravity；[$InstallTarget] 请使用独立 Skill 安装模式（-Mode Skill）。" }
        }
    } else {
        if ($InstallScope -eq 'Workspace') {
            $normWs = Normalize-UserPath $TargetWorkspacePath
            if ([string]::IsNullOrWhiteSpace($normWs)) {
                throw '工作区 Skill 安装模式必须提供目标程序文件夹/工作区路径（-WorkspacePath）。'
            }
            switch ($InstallTarget) {
                'Antigravity' { return (Join-Path $normWs '.agents\skills\winforge') }
                'Codex'       { return (Join-Path $normWs '.agents\skills\winforge') }
                'ClaudeCode'  { return (Join-Path $normWs '.claude\skills\winforge') }
                'CodexHome'   { return (Join-Path $normWs '.codex\skills\winforge') }
                'Cursor'      { return (Join-Path $normWs '.cursor\skills\winforge') }
                'Direct'      { return (Join-Path $normWs 'skills\winforge') }
                default       { throw "工作区 Skill 安装不支持的目标类型：$InstallTarget" }
            }
        }

        switch ($InstallTarget) {
            'Antigravity' { return (Join-Path $HomeDir '.gemini\config\skills\winforge') }
            'ClaudeCode'  { return (Join-Path $HomeDir '.claude\skills\winforge') }
            'Codex'       { return (Join-Path $HomeDir '.agents\skills\winforge') }
            'CodexHome'   { return (Join-Path $HomeDir '.codex\skills\winforge') }
            'Cursor'      { return (Join-Path $HomeDir '.cursor\skills\winforge') }
            default       { throw "全局 Skill 安装不支持的目标工具：$InstallTarget" }
        }
    }
}

function Install-DirectoryCleanSwap {
    param(
        [string]$Destination,
        [string]$KindLabel,
        [scriptblock]$PopulateStagingAction,
        [string]$VerifyRelativeFile,
        [switch]$SkipOverwritePrompt
    )

    Assert-SafeDestination -Destination $Destination -OperationLabel $KindLabel

    $isUpdate = Test-Path -LiteralPath $Destination
    if ($isUpdate -and -not $Force -and -not $SkipOverwritePrompt) {
        $ans = Read-Host "目标位置已存在旧版 WinForge ($Destination)，是否覆盖更新并自动清除旧版废弃文件？(Y/N，默认 Y)"
        if ($ans -match '^[Nn]') {
            Write-Host '已取消覆盖更新。' -ForegroundColor Yellow
            return @{ Success = $false; IsUpdate = $false; Diff = $null }
        }
    }

    $parentDir = Split-Path -Parent $Destination
    if (-not (Test-Path -LiteralPath $parentDir)) {
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
    }

    $stagingDir = Join-Path $parentDir ('.winforge-staging-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    $diff = $null

    try {
        & $PopulateStagingAction $stagingDir

        $verifyPath = Join-Path $stagingDir $VerifyRelativeFile
        if (-not (Test-Path -LiteralPath $verifyPath)) {
            throw "新版暂存目录校验失败，缺少关键文件：$VerifyRelativeFile"
        }

        if ($isUpdate) {
            $diff = Get-UpdateDiffSummary -OldDir $Destination -NewStagingDir $stagingDir
            try {
                Remove-Item -LiteralPath $Destination -Recurse -Force
            } catch {
                throw "无法清除旧版目录 ($Destination)，可能有文件正在被编辑器或终端占用。请关闭相关程序后重试；本次原有文件未被破坏。（详情：$($_.Exception.Message)）"
            }
        }

        Move-Item -LiteralPath $stagingDir -Destination $Destination -Force
        return @{ Success = $true; IsUpdate = $isUpdate; Diff = $diff }
    } finally {
        if (Test-Path -LiteralPath $stagingDir) {
            Remove-Item -LiteralPath $stagingDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

function Copy-PluginBundle {
    param(
        [string]$Destination,
        [switch]$SkipOverwritePrompt
    )

    $itemsToCopy = @(
        'plugin.json',
        'README.md',
        'assets',
        'docs',
        'rules',
        'skills'
    )

    $populate = {
        param([string]$StagePath)
        New-Item -ItemType Directory -Path $StagePath -Force | Out-Null
        foreach ($item in $itemsToCopy) {
            $src = Join-Path $RepoRoot $item
            if (Test-Path -LiteralPath $src) {
                Copy-Item -LiteralPath $src -Destination $StagePath -Recurse -Force
            }
        }
    }

    return (Install-DirectoryCleanSwap `
        -Destination $Destination `
        -KindLabel '插件安装' `
        -PopulateStagingAction $populate `
        -VerifyRelativeFile 'plugin.json' `
        -SkipOverwritePrompt:$SkipOverwritePrompt)
}

function Copy-SkillOnly {
    param(
        [string]$Destination,
        [switch]$SkipOverwritePrompt
    )

    if (-not (Test-Path -LiteralPath (Join-Path $SkillSource 'SKILL.md'))) {
        throw "未找到核心技能文件：$SkillSource\SKILL.md"
    }

    $populate = {
        param([string]$StagePath)
        Copy-Item -LiteralPath $SkillSource -Destination $StagePath -Recurse -Force
    }

    return (Install-DirectoryCleanSwap `
        -Destination $Destination `
        -KindLabel 'Skill 安装' `
        -PopulateStagingAction $populate `
        -VerifyRelativeFile 'SKILL.md' `
        -SkipOverwritePrompt:$SkipOverwritePrompt)
}

function Find-LegacyResidues {
    param(
        [string]$CurrentDest,
        [string]$InstallMode,
        [string]$InstallScope,
        [string]$InstallTarget,
        [string]$TargetWorkspacePath = ''
    )

    $normCurrent = Normalize-UserPath $CurrentDest
    $candidates = @()

    if ($InstallScope -eq 'Workspace' -and -not [string]::IsNullOrWhiteSpace($TargetWorkspacePath)) {
        $normWs = Normalize-UserPath $TargetWorkspacePath
        $candidates += @(
            @{ Reason = '同工作区其他位置（通用 .agents）';          Path = (Join-Path $normWs '.agents\skills\winforge') },
            @{ Reason = '同工作区其他位置（Claude Code .claude）';    Path = (Join-Path $normWs '.claude\skills\winforge') },
            @{ Reason = '同工作区其他位置（Codex 专用 .codex）';      Path = (Join-Path $normWs '.codex\skills\winforge') },
            @{ Reason = '同工作区其他位置（Cursor .cursor）';         Path = (Join-Path $normWs '.cursor\skills\winforge') },
            @{ Reason = '同工作区其他位置（直接 skills\winforge）';   Path = (Join-Path $normWs 'skills\winforge') }
        )
    } else {
        # 旧版本曾使用过的已废弃插件目录
        $candidates += @(
            @{ Reason = '旧版废弃目录（未验证的 Claude Code 插件目录）'; Path = (Join-Path $HomeDir '.claude\plugins\winforge') },
            @{ Reason = '旧版废弃目录（未验证的 Codex 插件目录）';       Path = (Join-Path $HomeDir '.codex\plugins\winforge') }
        )

        # Antigravity 插件与全局独立 Skill 并存冲突检测
        if ($InstallMode -eq 'Plugin' -and $InstallTarget -eq 'Antigravity') {
            $candidates += @{ Reason = '与 Antigravity 插件重复的旧版全局独立 Skill（建议清理避免双份冲突）'; Path = (Join-Path $HomeDir '.gemini\config\skills\winforge') }
        } elseif ($InstallMode -eq 'Skill' -and $InstallTarget -eq 'Antigravity') {
            $candidates += @{ Reason = '同工具已存在的 Antigravity 插件目录（两者并存可能重复加载）'; Path = (Join-Path $HomeDir '.gemini\config\plugins\winforge') }
        } elseif ($InstallMode -eq 'Skill' -and $InstallTarget -eq 'Codex') {
            $candidates += @{ Reason = 'Codex 另一全局位置残留（.codex\skills\winforge）'; Path = (Join-Path $HomeDir '.codex\skills\winforge') }
        } elseif ($InstallMode -eq 'Skill' -and $InstallTarget -eq 'CodexHome') {
            $candidates += @{ Reason = 'Codex 另一全局位置残留（.agents\skills\winforge）'; Path = (Join-Path $HomeDir '.agents\skills\winforge') }
        }
    }

    $found = @()
    $seen = @{}
    foreach ($c in $candidates) {
        $p = Normalize-UserPath $c.Path
        $key = $p.ToLowerInvariant()
        if ($seen.ContainsKey($key)) { continue }
        $seen[$key] = $true
        if ($p.Equals($normCurrent, [System.StringComparison]::OrdinalIgnoreCase)) { continue }
        if (Test-Path -LiteralPath $p) {
            $found += @{
                Reason = $c.Reason
                Path   = $p
                Size   = (Get-FolderSizeText $p)
            }
        }
    }
    return $found
}

function Invoke-LegacyResidueCleanupPrompt {
    param(
        [array]$Residues,
        [bool]$InteractiveMode
    )

    if (-not $Residues -or $Residues.Count -eq 0) {
        return
    }

    Write-Host ''
    Write-Host '发现其他位置存在旧版/重复的 WinForge 残留目录：' -ForegroundColor Yellow
    for ($i = 0; $i -lt $Residues.Count; $i++) {
        Write-Host ("  [{0}] {1} ({2})" -f ($i + 1), $Residues[$i].Reason, $Residues[$i].Size) -ForegroundColor White
        Write-Host ("      路径: {0}" -f $Residues[$i].Path) -ForegroundColor DarkCyan
    }

    if (-not $InteractiveMode -or $Force) {
        Write-Host '提示：当前为非交互模式，不会擅自删除其他目录；如需清理可运行 .\install.ps1 进入【卸载 / 清理】菜单一键清除。' -ForegroundColor Gray
        return
    }

    Write-Host ''
    $cleanPick = Read-Host ("是否顺手清理以上旧版残留？(输入 A 全部清理 / 输入序号如 1,2 / 直接回车暂不清理)")
    if ([string]::IsNullOrWhiteSpace($cleanPick)) {
        Write-Host '已保留以上目录，暂不清理。' -ForegroundColor Gray
        return
    }

    $toDelete = @()
    if ($cleanPick.Trim() -match '^[Aa]$') {
        $toDelete = $Residues
    } else {
        $parts = $cleanPick -split '[,，\s]+' | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
        foreach ($part in $parts) {
            $num = 0
            if ([int]::TryParse($part, [ref]$num) -and $num -ge 1 -and $num -le $Residues.Count) {
                $toDelete += $Residues[$num - 1]
            }
        }
    }

    if ($toDelete.Count -eq 0) {
        Write-Host '未匹配到有效序号，暂不清理其他目录。' -ForegroundColor Yellow
        return
    }

    foreach ($item in $toDelete) {
        Assert-SafeDestination -Destination $item.Path -OperationLabel '旧版残留清理'
        if (Test-Path -LiteralPath $item.Path) {
            Remove-Item -LiteralPath $item.Path -Recurse -Force
            Write-Host ("已清理旧版残留：{0}（释放 {1}）" -f $item.Path, $item.Size) -ForegroundColor Green
        }
    }
}

function Invoke-Uninstall {
    param([string]$Destination)

    Assert-SafeDestination -Destination $Destination -OperationLabel '卸载'

    if (-not (Test-Path -LiteralPath $Destination)) {
        Write-Host "未在以下位置发现已安装的 WinForge：$Destination" -ForegroundColor Yellow
        return
    }

    $sizeText = Get-FolderSizeText $Destination
    if (-not $Force) {
        $ans = Read-Host "确认卸载并删除 $Destination ($sizeText) 吗？(Y/N)"
        if ($ans -notmatch '^[Yy]') {
            Write-Host '已取消卸载。' -ForegroundColor Yellow
            return
        }
    }

    Remove-Item -LiteralPath $Destination -Recurse -Force
    Write-Host ("已成功卸载：{0}（释放 {1}）" -f $Destination, $sizeText) -ForegroundColor Green
}

function Invoke-WorkspaceUninstallInteractive {
    $wsPath = Read-FolderPathInteractive `
        -Title '请选择要清理 WinForge Skill 的程序文件夹 / 工作区：' `
        -DialogDescription '选择包含 WinForge Skill 的程序文件夹 / 工作区' `
        -DefaultPath $PWD.Path `
        -AllowDefault `
        -DisallowRepoRoot

    $candidates = @(
        @{ Label = '通用工作区（Antigravity / Codex）'; Path = (Join-Path $wsPath '.agents\skills\winforge') },
        @{ Label = 'Claude Code 工作区';                 Path = (Join-Path $wsPath '.claude\skills\winforge') },
        @{ Label = 'Codex 专用工作区';                   Path = (Join-Path $wsPath '.codex\skills\winforge') },
        @{ Label = 'Cursor 工作区';                      Path = (Join-Path $wsPath '.cursor\skills\winforge') },
        @{ Label = '程序文件夹直装（skills\winforge）';  Path = (Join-Path $wsPath 'skills\winforge') }
    )

    $installed = @($candidates | Where-Object { Test-Path -LiteralPath $_.Path })
    if ($installed.Count -eq 0) {
        Write-Host ''
        Write-Host "未在工作区 [$wsPath] 下的常见 Skill 目录中检测到已安装的 WinForge。" -ForegroundColor Yellow
        return
    }

    Write-Host ''
    Write-Host ("在工作区 [{0}] 中发现以下已安装的 WinForge Skill：" -f $wsPath) -ForegroundColor White
    for ($i = 0; $i -lt $installed.Count; $i++) {
        $sz = Get-FolderSizeText $installed[$i].Path
        Write-Host ("  [{0}] {1} ({2})" -f ($i + 1), $installed[$i].Label, $sz) -ForegroundColor Green
        Write-Host ("      路径: {0}" -f $installed[$i].Path) -ForegroundColor DarkCyan
    }
    if ($installed.Count -gt 1) {
        Write-Host '  [A] 全部清理以上发现的工作区 Skill' -ForegroundColor Yellow
    }

    $pick = Read-Host ("请输入要清理的序号 (1-{0}{1})" -f $installed.Count, $(if ($installed.Count -gt 1) { '/A' } else { '' }))
    if ($installed.Count -gt 1 -and $pick -match '^[Aa]$') {
        foreach ($item in $installed) {
            Invoke-Uninstall -Destination $item.Path
        }
        return
    }

    $idx = 0
    if (-not [int]::TryParse($pick, [ref]$idx) -or $idx -lt 1 -or $idx -gt $installed.Count) {
        Write-Host '无效选项，已取消操作。' -ForegroundColor Red
        exit 1
    }

    Invoke-Uninstall -Destination $installed[$idx - 1].Path
}

function Invoke-LegacyDeprecatedScanInteractive {
    $legacyTargets = @(
        @{ Reason = '旧版废弃的 Claude Code 插件目录'; Path = (Join-Path $HomeDir '.claude\plugins\winforge') },
        @{ Reason = '旧版废弃的 Codex 插件目录';       Path = (Join-Path $HomeDir '.codex\plugins\winforge') }
    )

    $found = @()
    foreach ($lt in $legacyTargets) {
        if (Test-Path -LiteralPath $lt.Path) {
            $found += @{
                Reason = $lt.Reason
                Path   = $lt.Path
                Size   = (Get-FolderSizeText $lt.Path)
            }
        }
    }

    if ($found.Count -eq 0) {
        Write-Host ''
        Write-Host '已扫描完成：未发现旧版废弃插件目录，本机非常干净！' -ForegroundColor Green
        return
    }

    Invoke-LegacyResidueCleanupPrompt -Residues $found -InteractiveMode $true
}

Write-Banner

$isInteractiveSession = ($Mode -eq 'Interactive')
$skipOverwritePrompt = $false

if ($isInteractiveSession) {
    Write-Host '请选择操作（输入数字后按回车）：' -ForegroundColor White
    Write-Host '  [1] 插件完整安装 / 更新（推荐：含 Skill + 常驻红线规则 + 插件图标，适用 Antigravity）' -ForegroundColor Green
    Write-Host '  [2] 独立 Skill 安装 / 更新（通用：支持 Antigravity / Claude Code / Codex / Cursor，可选全局或程序工作区）'
    Write-Host '  [3] 卸载 WinForge 或清理旧版残留'
    Write-Host '  [0] 退出'
    Write-Host ''
    $modeChoice = Read-Host '请输入选项 (1/2/3/0，默认 1)'
    if ([string]::IsNullOrWhiteSpace($modeChoice)) { $modeChoice = '1' }

    switch ($modeChoice) {
        '1' { $Mode = 'Plugin' }
        '2' { $Mode = 'Skill' }
        '3' { $Mode = 'Uninstall' }
        '0' { Write-Host '已退出安装向导。'; exit 0 }
        default { Write-Host '无效选项，已退出。' -ForegroundColor Red; exit 1 }
    }

    Write-Host ''
    if ($Mode -eq 'Plugin') {
        $Scope = 'Global'
        $pAntigravity = Resolve-InstallDestination -InstallMode 'Plugin' -InstallScope 'Global' -InstallTarget 'Antigravity'

        Write-Host '请选择插件安装位置（下方已显示真实安装位置）：' -ForegroundColor White
        Write-MenuOptionWithPath -IndexLabel '1' -Title 'Antigravity（推荐，已实机验证）' -DestPath $pAntigravity -DetectRoot (Join-Path $HomeDir '.gemini') -TitleColor Green
        Write-Host '  [2] 自定义目录' -ForegroundColor White
        Write-Host '      安装位置: 手动输入或通过文件夹选择框指定完整路径' -ForegroundColor DarkGray
        Write-Host ''
        Write-Host '  提示：Claude Code / Codex / Cursor 请返回主菜单选择【[2] 独立 Skill 安装】。' -ForegroundColor Gray
        Write-Host ''

        $tChoice = Read-Host '请输入选项 (1/2，默认 1)'
        if ([string]::IsNullOrWhiteSpace($tChoice)) { $tChoice = '1' }
        switch ($tChoice) {
            '1' { $Target = 'Antigravity' }
            '2' {
                $Target = 'Custom'
                $CustomPath = Read-FolderPathInteractive `
                    -Title '请指定插件安装的完整目录路径（建议以 \winforge 结尾）：' `
                    -DialogDescription '选择 WinForge 插件安装目标文件夹' `
                    -DisallowRepoRoot
            }
            default { Write-Host '无效选项，已退出。' -ForegroundColor Red; exit 1 }
        }
    } elseif ($Mode -eq 'Skill') {
        Write-Host '请选择独立 Skill 的安装位置类型：' -ForegroundColor White
        Write-Host '  [1] 安装到指定程序文件夹 / 工作区（仅对该项目生效，推荐单项目使用）' -ForegroundColor Green
        Write-Host '  [2] 安装到 AI 工具全局目录（本机所有项目通用：Antigravity / Claude Code / Codex / Cursor）'
        Write-Host '  [3] 自定义完整目标路径（直接把 winforge 技能包复制到指定位置）'
        Write-Host ''

        $scopeChoice = Read-Host '请输入选项 (1/2/3，默认 1)'
        if ([string]::IsNullOrWhiteSpace($scopeChoice)) { $scopeChoice = '1' }

        switch ($scopeChoice) {
            '1' {
                $Scope = 'Workspace'
                $defaultWs = $PWD.Path
                $allowDefaultWs = -not (Test-IsSameOrSubPath -CandidatePath $defaultWs -BasePath $RepoRoot)
                $WorkspacePath = Read-FolderPathInteractive `
                    -Title '请选择目标程序文件夹 / 工作区：' `
                    -DialogDescription '选择要安装 WinForge Skill 的程序文件夹 / 工作区' `
                    -DefaultPath $defaultWs `
                    -AllowDefault:$allowDefaultWs `
                    -DisallowRepoRoot

                $wsAgents = Resolve-InstallDestination -InstallMode 'Skill' -InstallScope 'Workspace' -InstallTarget 'Antigravity' -TargetWorkspacePath $WorkspacePath
                $wsClaude = Resolve-InstallDestination -InstallMode 'Skill' -InstallScope 'Workspace' -InstallTarget 'ClaudeCode'  -TargetWorkspacePath $WorkspacePath
                $wsCodex  = Resolve-InstallDestination -InstallMode 'Skill' -InstallScope 'Workspace' -InstallTarget 'CodexHome'   -TargetWorkspacePath $WorkspacePath
                $wsCursor = Resolve-InstallDestination -InstallMode 'Skill' -InstallScope 'Workspace' -InstallTarget 'Cursor'      -TargetWorkspacePath $WorkspacePath
                $wsDirect = Resolve-InstallDestination -InstallMode 'Skill' -InstallScope 'Workspace' -InstallTarget 'Direct'      -TargetWorkspacePath $WorkspacePath

                Write-Host ''
                Write-Host ("已选定程序文件夹 / 工作区：{0}" -f $WorkspacePath) -ForegroundColor Cyan
                Write-Host '请选择要落盘的工作区 Skill 目录（下方已显示真实安装位置）：' -ForegroundColor White
                Write-MenuOptionWithPath -IndexLabel '1' -Title '通用工作区（推荐：Antigravity 与 Codex 均自动识别 .agents）' -DestPath $wsAgents -DetectRoot (Join-Path $WorkspacePath '.agents') -TitleColor Green
                Write-MenuOptionWithPath -IndexLabel '2' -Title 'Claude Code 工作区（.claude）'                              -DestPath $wsClaude -DetectRoot (Join-Path $WorkspacePath '.claude')
                Write-MenuOptionWithPath -IndexLabel '3' -Title 'Codex 专用工作区（.codex）'                                 -DestPath $wsCodex  -DetectRoot (Join-Path $WorkspacePath '.codex')
                Write-MenuOptionWithPath -IndexLabel '4' -Title 'Cursor 工作区（.cursor）'                                   -DestPath $wsCursor -DetectRoot (Join-Path $WorkspacePath '.cursor')
                Write-MenuOptionWithPath -IndexLabel '5' -Title '直接放入程序文件夹的 skills\winforge'                        -DestPath $wsDirect -DetectRoot (Join-Path $WorkspacePath 'skills')
                Write-Host ''

                $wsChoice = Read-Host '请输入选项 (1/2/3/4/5，默认 1)'
                if ([string]::IsNullOrWhiteSpace($wsChoice)) { $wsChoice = '1' }
                switch ($wsChoice) {
                    '1' { $Target = 'Antigravity' }
                    '2' { $Target = 'ClaudeCode' }
                    '3' { $Target = 'CodexHome' }
                    '4' { $Target = 'Cursor' }
                    '5' { $Target = 'Direct' }
                    default { Write-Host '无效选项，已退出。' -ForegroundColor Red; exit 1 }
                }
            }
            '2' {
                $Scope = 'Global'
                $sAntigravity = Resolve-InstallDestination -InstallMode 'Skill' -InstallScope 'Global' -InstallTarget 'Antigravity'
                $sClaude      = Resolve-InstallDestination -InstallMode 'Skill' -InstallScope 'Global' -InstallTarget 'ClaudeCode'
                $sCodex       = Resolve-InstallDestination -InstallMode 'Skill' -InstallScope 'Global' -InstallTarget 'Codex'
                $sCodexHome   = Resolve-InstallDestination -InstallMode 'Skill' -InstallScope 'Global' -InstallTarget 'CodexHome'
                $sCursor      = Resolve-InstallDestination -InstallMode 'Skill' -InstallScope 'Global' -InstallTarget 'Cursor'

                Write-Host ''
                Write-Host '请选择要安装全局 Skill 的 AI 工具（下方已显示真实安装位置）：' -ForegroundColor White
                Write-MenuOptionWithPath -IndexLabel '1' -Title 'Antigravity'                         -DestPath $sAntigravity -DetectRoot (Join-Path $HomeDir '.gemini') -TitleColor Green
                Write-MenuOptionWithPath -IndexLabel '2' -Title 'Claude Code'                         -DestPath $sClaude      -DetectRoot (Join-Path $HomeDir '.claude')
                Write-MenuOptionWithPath -IndexLabel '3' -Title 'Codex / 通用 Agent（.agents，推荐）' -DestPath $sCodex       -DetectRoot (Join-Path $HomeDir '.agents')
                Write-MenuOptionWithPath -IndexLabel '4' -Title 'Codex 专用目录（.codex）'            -DestPath $sCodexHome   -DetectRoot (Join-Path $HomeDir '.codex')
                Write-MenuOptionWithPath -IndexLabel '5' -Title 'Cursor'                              -DestPath $sCursor      -DetectRoot (Join-Path $HomeDir '.cursor')
                Write-Host ''

                $tChoice = Read-Host '请输入选项 (1/2/3/4/5，默认 1)'
                if ([string]::IsNullOrWhiteSpace($tChoice)) { $tChoice = '1' }
                switch ($tChoice) {
                    '1' { $Target = 'Antigravity' }
                    '2' { $Target = 'ClaudeCode' }
                    '3' { $Target = 'Codex' }
                    '4' { $Target = 'CodexHome' }
                    '5' { $Target = 'Cursor' }
                    default { Write-Host '无效选项，已退出。' -ForegroundColor Red; exit 1 }
                }
            }
            '3' {
                $Scope = 'Global'
                $Target = 'Custom'
                $pickedCustom = Read-FolderPathInteractive `
                    -Title '请指定 Skill 安装的完整目录路径（若未以 \winforge 结尾，可自动帮你追加 \winforge）：' `
                    -DialogDescription '选择独立 Skill 安装目标文件夹' `
                    -DisallowRepoRoot
                $leafName = Split-Path -Leaf $pickedCustom
                if ($leafName -and -not $leafName.Equals('winforge', [System.StringComparison]::OrdinalIgnoreCase)) {
                    $appendAns = Read-Host ("是否自动安装到子文件夹 [{0}]？（Y=装入 winforge 子目录，N=直接装到所选目录；默认 Y）" -f (Join-Path $pickedCustom 'winforge'))
                    if ($appendAns -notmatch '^[Nn]') {
                        $pickedCustom = Join-Path $pickedCustom 'winforge'
                    }
                }
                $CustomPath = $pickedCustom
            }
            default { Write-Host '无效选项，已退出。' -ForegroundColor Red; exit 1 }
        }
    } else {
        $uninstallItems = @(
            @{ Key = '1'; Title = 'Antigravity 插件';               Path = (Join-Path $HomeDir '.gemini\config\plugins\winforge') },
            @{ Key = '2'; Title = 'Antigravity 独立 Skill';         Path = (Join-Path $HomeDir '.gemini\config\skills\winforge') },
            @{ Key = '3'; Title = 'Claude Code 独立 Skill';         Path = (Join-Path $HomeDir '.claude\skills\winforge') },
            @{ Key = '4'; Title = 'Codex / 通用 Skill（.agents）';  Path = (Join-Path $HomeDir '.agents\skills\winforge') },
            @{ Key = '5'; Title = 'Codex 专用 Skill（.codex）';     Path = (Join-Path $HomeDir '.codex\skills\winforge') },
            @{ Key = '6'; Title = 'Cursor 独立 Skill';              Path = (Join-Path $HomeDir '.cursor\skills\winforge') }
        )

        Write-Host '请选择要卸载或清理的位置（已自动检测当前安装状态）：' -ForegroundColor White
        foreach ($u in $uninstallItems) {
            $exists = Test-Path -LiteralPath $u.Path
            $tagText = if ($exists) { "[已安装，$(Get-FolderSizeText $u.Path)]" } else { '[未安装]' }
            $tagColor = if ($exists) { 'Green' } else { 'DarkGray' }
            $titleColor = if ($exists) { 'White' } else { 'Gray' }
            Write-Host ("  [{0}] {1} " -f $u.Key, $u.Title) -ForegroundColor $titleColor -NoNewline
            Write-Host $tagText -ForegroundColor $tagColor
            Write-Host ("      位置: {0}" -f $u.Path) -ForegroundColor DarkCyan
        }
        Write-Host '  [7] 扫描并清理指定程序文件夹 / 工作区中的 Skill' -ForegroundColor White
        Write-Host '  [8] 扫描并清理旧版废弃插件目录（如旧版 .claude\plugins / .codex\plugins）' -ForegroundColor Yellow
        Write-Host '  [9] 卸载自定义目录' -ForegroundColor White
        Write-Host ''

        $uChoice = Read-Host '请输入选项 (1-9)'
        if ($uChoice -eq '7') {
            Invoke-WorkspaceUninstallInteractive
            exit 0
        }
        if ($uChoice -eq '8') {
            Invoke-LegacyDeprecatedScanInteractive
            exit 0
        }
        if ($uChoice -eq '9') {
            $uCustom = Read-FolderPathInteractive `
                -Title '请输入或选择要卸载的完整 WinForge 目录路径：' `
                -DialogDescription '选择要卸载的 WinForge 文件夹' `
                -DisallowRepoRoot
            Invoke-Uninstall -Destination $uCustom
            exit 0
        }

        $matched = $uninstallItems | Where-Object { $_.Key -eq $uChoice } | Select-Object -First 1
        if (-not $matched) {
            Write-Host '无效选项，已退出。' -ForegroundColor Red
            exit 1
        }
        Invoke-Uninstall -Destination $matched.Path
        exit 0
    }
}

if ($Mode -eq 'Uninstall') {
    $targetsToRemove = @()
    if ($Target -eq 'Custom') {
        $normCustom = Normalize-UserPath $CustomPath
        if ([string]::IsNullOrWhiteSpace($normCustom)) {
            throw '使用 -Mode Uninstall -Target Custom 时必须提供 -CustomPath。'
        }
        $targetsToRemove += $normCustom
    } else {
        try {
            $destPlugin = Resolve-InstallDestination -InstallMode 'Plugin' -InstallScope $Scope -InstallTarget $Target -TargetWorkspacePath $WorkspacePath -UserCustomPath $CustomPath
            if ($destPlugin) { $targetsToRemove += $destPlugin }
        } catch { }
        try {
            $destSkill = Resolve-InstallDestination -InstallMode 'Skill' -InstallScope $Scope -InstallTarget $Target -TargetWorkspacePath $WorkspacePath -UserCustomPath $CustomPath
            if ($destSkill) { $targetsToRemove += $destSkill }
        } catch { }
    }

    $uniqueTargets = @($targetsToRemove | Select-Object -Unique)
    $foundAny = $false
    foreach ($t in $uniqueTargets) {
        if (Test-Path -LiteralPath $t) {
            $foundAny = $true
            Invoke-Uninstall -Destination $t
        }
    }
    if (-not $foundAny) {
        Write-Host '未在对应默认位置发现已安装的 WinForge。' -ForegroundColor Yellow
        foreach ($t in $uniqueTargets) {
            Write-Host ("  已检查: {0}" -f $t) -ForegroundColor Gray
        }
    }
    exit 0
}

$destination = Resolve-InstallDestination -InstallMode $Mode -InstallScope $Scope -InstallTarget $Target -TargetWorkspacePath $WorkspacePath -UserCustomPath $CustomPath
Assert-SafeDestination -Destination $destination -OperationLabel '安装'

$modeLabel    = if ($Mode -eq 'Plugin') { '插件完整安装 (Plugin)' } else { '独立 Skill 安装 (Skill)' }
$scopeLabel   = if ($Scope -eq 'Workspace') { "程序文件夹 / 工作区 ($WorkspacePath)" } else { 'AI 工具全局目录 (Global)' }
$targetLabel  = Get-TargetDisplayName -InstallMode $Mode -InstallScope $Scope -InstallTarget $Target
$existsBefore = Test-Path -LiteralPath $destination
$stateLabel   = if ($existsBefore) { '已存在旧版（更新时将净盘替换并彻底清除旧版废弃文件）' } else { '全新安装（将自动创建所需目录）' }

Write-Host ''
Write-Host '--------------------------------------------------------------------' -ForegroundColor Cyan
Write-Host '  即将执行以下安装配置：' -ForegroundColor White
Write-Host ("  安装方式 : {0}" -f $modeLabel) -ForegroundColor Gray
Write-Host ("  安装范围 : {0}" -f $scopeLabel) -ForegroundColor Gray
Write-Host ("  目标工具 : {0}" -f $targetLabel) -ForegroundColor Gray
Write-Host ("  安装位置 : {0}" -f $destination) -ForegroundColor Cyan
Write-Host ("  目录状态 : {0}" -f $stateLabel) -ForegroundColor $(if ($existsBefore) { 'Yellow' } else { 'Green' })
Write-Host '--------------------------------------------------------------------' -ForegroundColor Cyan

if ($isInteractiveSession -and -not $Force) {
    $confirmAns = Read-Host '确认安装到以上位置吗？(Y/N，默认 Y)'
    if ($confirmAns -match '^[Nn]') {
        Write-Host '已取消本次安装。' -ForegroundColor Yellow
        exit 0
    }
    $skipOverwritePrompt = $true
}

$installResult = if ($Mode -eq 'Plugin') {
    Copy-PluginBundle -Destination $destination -SkipOverwritePrompt:$skipOverwritePrompt
} else {
    Copy-SkillOnly -Destination $destination -SkipOverwritePrompt:$skipOverwritePrompt
}

if ($installResult.Success) {
    Write-Host ''
    if ($installResult.IsUpdate) {
        Write-Host '更新成功！（旧版文件已彻底清理替换）' -ForegroundColor Green
    } else {
        Write-Host '安装成功！' -ForegroundColor Green
    }
    Write-Host ("安装位置：{0}" -f $destination) -ForegroundColor Cyan

    Write-UpdateCleanupReport -InstallResult $installResult

    # 第 2 层：自动巡检其他位置是否存在旧版/重复残留
    $residues = Find-LegacyResidues `
        -CurrentDest $destination `
        -InstallMode $Mode `
        -InstallScope $Scope `
        -InstallTarget $Target `
        -TargetWorkspacePath $WorkspacePath
    Invoke-LegacyResidueCleanupPrompt -Residues $residues -InteractiveMode $isInteractiveSession

    Write-Host ''
    Write-Host '下一步怎么用？' -ForegroundColor Yellow
    if ($Scope -eq 'Workspace' -and $Mode -eq 'Skill') {
        Write-Host ("  使用你的 AI 编程工具打开程序文件夹 [{0}]，直接对它说：" -f $WorkspacePath) -ForegroundColor White
    } else {
        Write-Host '  直接打开你的 AI 编程工具，对它说：' -ForegroundColor White
    }
    Write-Host '  “用 WinForge 帮我做一个 Windows 桌面番茄钟，要液态玻璃风格！”' -ForegroundColor Cyan
}
