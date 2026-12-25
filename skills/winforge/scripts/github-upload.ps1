<#
.SYNOPSIS
    WinForge GitHub 上传监控与 3 步卡顿自愈止损脚本
.DESCRIPTION
    规范编号：WF-GIT-001（绝不私自 commit）、WF-GIT-002（定时播报速度与进度 + 卡顿自愈 + 失败及时结束）、WF-GIT-003（可选 GitHub Release 传 .exe）
    兼容 Windows PowerShell 5.1+。
    本脚本永不执行 git commit！仅在已有本地提交的前提下监控 git push，写入结构化状态 JSON 供 Agent 每 10~15 秒在对话中播报。
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$RepoPath,

    [string]$Remote = 'origin',

    [string]$Branch = '',

    [string]$StatusFile = '',

    [int]$MaxRetries = 3,

    [int]$StallSeconds = 25,

    [double]$MinSpeedKBps = 10.0,

    [string]$ReleaseTag = '',

    [string]$ReleaseAsset = '',

    [switch]$ReleaseOnly
)

$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($StatusFile)) {
    $StatusFile = Join-Path $env:TEMP ('winforge-github-upload-' + [guid]::NewGuid().ToString('N') + '.json')
}

$scriptStart = Get-Date

function Write-Status {
    param(
        [string]$State,
        [int]$Attempt,
        [int]$Percent,
        [string]$SpeedText,
        [double]$SpeedKBps,
        [string]$Phase,
        [string]$UserMessage,
        [string[]]$Suggestions = @()
    )
    $elapsed = [int]((Get-Date) - $scriptStart).TotalSeconds
    $payload = [pscustomobject]@{
        state           = $State
        attempt         = $Attempt
        maxRetries      = $MaxRetries
        percent         = $Percent
        speedText       = $SpeedText
        speedKBps       = [math]::Round($SpeedKBps, 2)
        elapsedSeconds  = $elapsed
        phase           = $Phase
        userMessage     = $UserMessage
        suggestions     = $Suggestions
        updatedAt       = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
    }
    try {
        $json = $payload | ConvertTo-Json -Depth 4
        [System.IO.File]::WriteAllText($StatusFile, $json, [System.Text.UTF8Encoding]::new($true))
    } catch {}

    Write-Host ("[{0}] 状态={1} | 第{2}/{3}次 | 进度={4}% | 速度={5} | 已耗时={6}s | {7}" -f `
        (Get-Date).ToString('HH:mm:ss'), $State, $Attempt, $MaxRetries, $Percent, $SpeedText, $elapsed, $UserMessage)
}

function Parse-SpeedKBps {
    param([string]$Line)
    if ($Line -match '([0-9]+(?:\.[0-9]+)?)\s*(KiB|MiB|GiB|KB|MB|B)/s') {
        $val = [double]$Matches[1]
        $unit = $Matches[2]
        switch ($unit) {
            'B'   { return @{ KBps = $val / 1024.0; Text = "$val B/s" } }
            'KiB' { return @{ KBps = $val; Text = "$val KiB/s" } }
            'KB'  { return @{ KBps = $val; Text = "$val KB/s" } }
            'MiB' { return @{ KBps = $val * 1024.0; Text = "$val MiB/s" } }
            'MB'  { return @{ KBps = $val * 1024.0; Text = "$val MB/s" } }
            'GiB' { return @{ KBps = $val * 1048576.0; Text = "$val GiB/s" } }
        }
    }
    return $null
}

function Test-ProxyEndpoint {
    param([string]$ProxyUrl)
    if ([string]::IsNullOrWhiteSpace($ProxyUrl)) { return $false }
    try {
        $normalized = $ProxyUrl
        if ($normalized -notmatch '^[a-zA-Z]+://') { $normalized = "http://$normalized" }
        $uri = [System.Uri]$normalized
        $client = New-Object System.Net.Sockets.TcpClient
        $iar = $client.BeginConnect($uri.Host, $uri.Port, $null, $null)
        $connected = $iar.AsyncWaitHandle.WaitOne(1500, $false)
        if ($connected) {
            $client.EndConnect($iar)
            $client.Close()
            return $true
        }
        $client.Close()
    } catch {}
    return $false
}

function Get-WindowsSystemProxy {
    try {
        $reg = Get-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings' -ErrorAction SilentlyContinue
        if ($reg -and $reg.ProxyEnable -eq 1 -and -not [string]::IsNullOrWhiteSpace($reg.ProxyServer)) {
            $raw = $reg.ProxyServer.ToString().Trim()
            # Handle format like "http=127.0.0.1:7890;https=127.0.0.1:7890"
            if ($raw -match 'https=([^;]+)') {
                $raw = $Matches[1]
            } elseif ($raw -match 'http=([^;]+)') {
                $raw = $Matches[1]
            }
            if ($raw -notmatch '^[a-zA-Z]+://') {
                $raw = "http://$raw"
            }
            return $raw
        }
    } catch {}
    return ''
}

function Find-OversizedTrackedFiles {
    param([string]$PathToRepo, [int]$LimitMB = 50)
    $large = @()
    $limitBytes = $LimitMB * 1MB
    $files = & git -C $PathToRepo ls-files 2>$null
    if ($files) {
        foreach ($rel in $files) {
            $full = Join-Path $PathToRepo $rel
            if (Test-Path $full) {
                $len = (Get-Item $full -ErrorAction SilentlyContinue).Length
                if ($len -ge $limitBytes) {
                    $large += [pscustomobject]@{
                        File   = $rel
                        SizeMB = [math]::Round($len / 1MB, 1)
                    }
                }
            }
        }
    }
    return $large
}

function Invoke-MonitoredGitPush {
    param(
        [string]$PathToRepo,
        [string[]]$ExtraGitConfigs,
        [string]$RemoteName,
        [string]$BranchName,
        [int]$AttemptNum
    )

    $argList = New-Object System.Collections.Generic.List[string]
    $argList.Add('-C')
    $argList.Add($PathToRepo)
    foreach ($c in $ExtraGitConfigs) {
        $argList.Add('-c')
        $argList.Add($c)
    }
    $argList.Add('push')
    $argList.Add('--progress')
    $argList.Add('--verbose')
    $argList.Add('-u')
    $argList.Add($RemoteName)
    $argList.Add($BranchName)

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = 'git'
    $psi.Arguments = ($argList | ForEach-Object {
        if ($_ -match '\s' -or $_ -eq '') { '"' + ($_ -replace '"', '\"') + '"' } else { $_ }
    }) -join ' '
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true

    $proc = New-Object System.Diagnostics.Process
    $proc.StartInfo = $psi

    $logQueue = [System.Collections.Concurrent.ConcurrentQueue[string]]::new()
    $allLines = New-Object System.Collections.Generic.List[string]

    $errHandler = {
        param($sender, $e)
        if ($null -ne $e.Data) {
            $Event.MessageData.Enqueue($e.Data)
        }
    }

    $errSub = Register-ObjectEvent -InputObject $proc -EventName ErrorDataReceived -Action $errHandler -MessageData $logQueue
    $outSub = Register-ObjectEvent -InputObject $proc -EventName OutputDataReceived -Action $errHandler -MessageData $logQueue

    try {
        [void]$proc.Start()
        $proc.BeginErrorReadLine()
        $proc.BeginOutputReadLine()

        $lastProgressAt = Get-Date
        $lastHeartbeatAt = Get-Date
        $lowSpeedSince = $null
        $currentPercent = 0
        $currentSpeedText = '连接中...'
        $currentSpeedKBps = 0.0
        $stalledReason = ''

        Write-Status -State 'uploading' -Attempt $AttemptNum -Percent 0 -SpeedText '连接中...' -SpeedKBps 0 -Phase 'push' `
            -UserMessage "正在连接 GitHub 并开始第 $AttemptNum 次上传..."

        while (-not $proc.HasExited) {
            Start-Sleep -Milliseconds 600
            $line = $null
            while ($logQueue.TryDequeue([ref]$line)) {
                $allLines.Add($line)

                # Parse percentage from git progress lines (Writing/Compressing/Counting)
                if ($line -match '(\d{1,3})%') {
                    $pct = [int]$Matches[1]
                    if ($pct -ne $currentPercent) {
                        $currentPercent = $pct
                        $lastProgressAt = Get-Date
                    }
                } elseif ($line -match 'Counting|Compressing|Delta|Enumerating|To https?://|To git@') {
                    $lastProgressAt = Get-Date
                }

                $spd = Parse-SpeedKBps -Line $line
                if ($null -ne $spd) {
                    $currentSpeedKBps = $spd.KBps
                    $currentSpeedText = $spd.Text
                    if ($currentSpeedKBps -lt $MinSpeedKBps) {
                        if ($null -eq $lowSpeedSince) { $lowSpeedSince = Get-Date }
                    } else {
                        $lowSpeedSince = $null
                        $lastProgressAt = Get-Date
                    }
                }
            }

            $now = Get-Date
            if (($now - $lastHeartbeatAt).TotalSeconds -ge 8) {
                $lastHeartbeatAt = $now
                Write-Status -State 'uploading' -Attempt $AttemptNum -Percent $currentPercent -SpeedText $currentSpeedText `
                    -SpeedKBps $currentSpeedKBps -Phase 'push' `
                    -UserMessage ("上传进行中：进度 {0}%，当前速度 {1}" -f $currentPercent, $currentSpeedText)
            }

            $stalledSec = ($now - $lastProgressAt).TotalSeconds
            $lowSec = if ($null -ne $lowSpeedSince) { ($now - $lowSpeedSince).TotalSeconds } else { 0 }

            if ($stalledSec -ge $StallSeconds) {
                $stalledReason = "连续 $([int]$stalledSec) 秒无上传进展（网络卡顿或连接阻塞）"
                try { $proc.Kill() } catch {}
                break
            }
            if ($lowSec -ge $StallSeconds) {
                $stalledReason = "上传速度持续过慢（低于 $MinSpeedKBps KiB/s 已达 $([int]$lowSec) 秒）"
                try { $proc.Kill() } catch {}
                break
            }
        }

        try { $proc.WaitForExit(3000) | Out-Null } catch {}

        # Drain remaining lines
        $rem = $null
        while ($logQueue.TryDequeue([ref]$rem)) { $allLines.Add($rem) }

        $joinedLog = ($allLines -join "`n")
        $exitCode = if ($stalledReason) { -999 } else { $proc.ExitCode }

        return [pscustomobject]@{
            Success       = ($exitCode -eq 0 -and -not $stalledReason)
            ExitCode      = $exitCode
            Stalled       = (-not [string]::IsNullOrEmpty($stalledReason))
            StalledReason = $stalledReason
            Percent       = if ($exitCode -eq 0) { 100 } else { $currentPercent }
            SpeedText     = $currentSpeedText
            SpeedKBps     = $currentSpeedKBps
            Log           = $joinedLog
        }
    } finally {
        Unregister-Event -SubscriptionId $errSub.Id -ErrorAction SilentlyContinue
        Unregister-Event -SubscriptionId $outSub.Id -ErrorAction SilentlyContinue
        if ($proc -and -not $proc.HasExited) {
            try { $proc.Kill() } catch {}
        }
        if ($proc) { $proc.Dispose() }
    }
}

# ---------------- Main Execution ----------------

if (-not (Test-Path $RepoPath)) {
    Write-Status -State 'failed' -Attempt 0 -Percent 0 -SpeedText '0 KiB/s' -SpeedKBps 0 -Phase 'preflight' `
        -UserMessage "找不到项目文件夹：$RepoPath" `
        -Suggestions @('请确认项目路径是否正确后再试。')
    exit 1
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Status -State 'failed' -Attempt 0 -Percent 0 -SpeedText '0 KiB/s' -SpeedKBps 0 -Phase 'preflight' `
        -UserMessage '当前电脑还没有安装 Git，无法执行上传。' `
        -Suggestions @('请运行 winget install -e --id Git.Git 安装后再试。')
    exit 1
}

if (-not $ReleaseOnly) {
    # Step 0: Preflight checks (NEVER auto-commit!)
    $remoteUrl = (& git -C $RepoPath remote get-url $Remote 2>$null)
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($remoteUrl)) {
        Write-Status -State 'failed' -Attempt 0 -Percent 0 -SpeedText '0 KiB/s' -SpeedKBps 0 -Phase 'preflight' `
            -UserMessage "尚未关联 GitHub 远程仓库（$Remote）。" `
            -Suggestions @('请先在 GitHub 建好空仓库并关联地址，或用 GitHub CLI 自动创建仓库。')
        exit 1
    }

    if ([string]::IsNullOrWhiteSpace($Branch)) {
        $Branch = (& git -C $RepoPath rev-parse --abbrev-ref HEAD 2>$null).Trim()
        if ([string]::IsNullOrWhiteSpace($Branch) -or $Branch -eq 'HEAD') { $Branch = 'main' }
    }

    & git -C $RepoPath rev-parse --verify HEAD 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Status -State 'failed' -Attempt 0 -Percent 0 -SpeedText '0 KiB/s' -SpeedKBps 0 -Phase 'preflight' `
            -UserMessage '项目里还没有任何【版本存档点（commit）】，GitHub 无法上传空历史。' `
            -Suggestions @('请先向用户确认是否保留一次初始版本存档点（commit），用户同意后再重新上传。')
        exit 1
    }

    # Check oversized tracked files (>50MB warning, >95MB block)
    $largeFiles = Find-OversizedTrackedFiles -PathToRepo $RepoPath -LimitMB 50
    $hugeFiles = @($largeFiles | Where-Object { $_.SizeMB -ge 95 })
    if ($hugeFiles.Count -gt 0) {
        $names = ($hugeFiles | ForEach-Object { "$($_.File) ($($_.SizeMB) MB)" }) -join ', '
        Write-Status -State 'failed' -Attempt 0 -Percent 0 -SpeedText '0 KiB/s' -SpeedKBps 0 -Phase 'preflight' `
            -UserMessage "检测到超大文件被纳入了 Git 跟踪（$names），超过 GitHub 单文件限制，已提前终止避免卡死。" `
            -Suggestions @(
                '把 .exe、node_modules、dist、release 加入 .gitignore 并从 Git 暂存移除。',
                '.exe 安装包请使用 GitHub Release 附件上传（支持最大 2GB）。'
            )
        exit 2
    }

    $lastResult = $null
    $bestProxyArgs = @()

    for ($attempt = 1; $attempt -le $MaxRetries; $attempt++) {
        $configs = @()
        if ($attempt -eq 1) {
            $configs = @()
        } elseif ($attempt -eq 2) {
            # Self-healing Step 2: Diagnose Windows system proxy vs stale git proxy
            $sysProxy = Get-WindowsSystemProxy
            $gitProxy = (& git -C $RepoPath config --get http.proxy 2>$null)
            if ($sysProxy -and (Test-ProxyEndpoint -ProxyUrl $sysProxy)) {
                $bestProxyArgs = @("http.proxy=$sysProxy", "https.proxy=$sysProxy")
                Write-Status -State 'healing' -Attempt $attempt -Percent 0 -SpeedText '排障中' -SpeedKBps 0 -Phase 'heal-proxy' `
                    -UserMessage "检测到上传缓慢/卡顿，正在自动同步 Windows 系统代理（$sysProxy）并重试..."
            } elseif ($gitProxy -and -not (Test-ProxyEndpoint -ProxyUrl $gitProxy)) {
                $bestProxyArgs = @('http.proxy=', 'https.proxy=')
                Write-Status -State 'healing' -Attempt $attempt -Percent 0 -SpeedText '排障中' -SpeedKBps 0 -Phase 'heal-proxy' `
                    -UserMessage '检测到 Git 配置了失效代理，正在临时改用直连模式重试...'
            } else {
                $bestProxyArgs = @('http.version=HTTP/1.1')
                Write-Status -State 'healing' -Attempt $attempt -Percent 0 -SpeedText '排障中' -SpeedKBps 0 -Phase 'heal-http11' `
                    -UserMessage '正在切换 HTTP/1.1 兼容模式并重试上传...'
            }
            $configs = $bestProxyArgs
        } else {
            # Self-healing Step 3: HTTP/1.1 + large postBuffer + uncompressed pack retry
            $configs = @() + $bestProxyArgs + @(
                'http.version=HTTP/1.1',
                'http.postBuffer=524288000',
                'core.compression=0'
            )
            Write-Status -State 'healing' -Attempt $attempt -Percent 0 -SpeedText '排障中' -SpeedKBps 0 -Phase 'heal-buffer' `
                -UserMessage '正在执行第 3 步自愈修复（HTTP/1.1 + 调大传输缓冲）并进行最后一次尝试...'
        }

        $lastResult = Invoke-MonitoredGitPush -PathToRepo $RepoPath -ExtraGitConfigs $configs `
            -RemoteName $Remote -BranchName $Branch -AttemptNum $attempt

        if ($lastResult.Success) {
            Write-Status -State 'completed' -Attempt $attempt -Percent 100 `
                -SpeedText $(if ($lastResult.SpeedText -and $lastResult.SpeedText -ne '连接中...') { $lastResult.SpeedText } else { '已完成' }) `
                -SpeedKBps $lastResult.SpeedKBps -Phase 'done' `
                -UserMessage "源码已成功上传到 GitHub（分支：$Branch）！"
            break
        }

        # Check non-recoverable errors -> immediate clean abort!
        if ($lastResult.Log -match 'Authentication failed|Permission denied|403|could not read Username|terminal prompts disabled') {
            Write-Status -State 'failed' -Attempt $attempt -Percent $lastResult.Percent -SpeedText '0 KiB/s' -SpeedKBps 0 -Phase 'auth-error' `
                -UserMessage 'GitHub 账号登录认证未通过，已及时终止上传任务。' `
                -Suggestions @(
                    '请在 PowerShell 运行 gh auth login 用浏览器完成一键授权登录，然后再让我重新上传。',
                    '确认你对该 GitHub 仓库拥有写入权限。'
                )
            exit 3
        }

        if ($lastResult.Log -match 'exceeds GitHub''s file size limit|GH001') {
            Write-Status -State 'failed' -Attempt $attempt -Percent $lastResult.Percent -SpeedText '0 KiB/s' -SpeedKBps 0 -Phase 'large-file' `
                -UserMessage 'GitHub 拒收了超过 100MB 的历史大文件，已立即终止上传。' `
                -Suggestions @(
                    '请把 .exe 安装包或大体积缓存移出 Git 历史并补全 .gitignore。',
                    '.exe 安装包改用 GitHub Release 上传。'
                )
            exit 2
        }

        if ($lastResult.Log -match 'does not support this repository''s hash algorithm') {
            Write-Status -State 'failed' -Attempt $attempt -Percent $lastResult.Percent -SpeedText '0 KiB/s' -SpeedKBps 0 -Phase 'hash-mismatch' `
                -UserMessage '本地仓库与 GitHub 远程仓库的哈希算法不一致（例如远程为 SHA-256 而本地为 SHA-1），已及时终止上传。' `
                -Suggestions @(
                    '如果远程仓库是空的，可用 git init --object-format=sha256（或与远程一致的格式）重建本地仓库后再推送。'
                )
            exit 4
        }

        if ($lastResult.Log -match 'non-fast-forward|fetch first|rejected') {
            Write-Status -State 'failed' -Attempt $attempt -Percent $lastResult.Percent -SpeedText '0 KiB/s' -SpeedKBps 0 -Phase 'conflict' `
                -UserMessage 'GitHub 云端仓库里有本地还没有的新文件（例如自动生成的 README），需要先同步合并后再传，已安全停止。' `
                -Suggestions @(
                    '可以让我帮你安全拉取云端更改（git pull --rebase）后再重新上传。'
                )
            exit 4
        }

        if ($attempt -eq $MaxRetries) {
            $reason = if ($lastResult.Stalled) { $lastResult.StalledReason } else { '连接 GitHub 超时或网络被重置' }
            Write-Status -State 'failed' -Attempt $attempt -Percent $lastResult.Percent -SpeedText '0 KiB/s' -SpeedKBps 0 -Phase 'aborted' `
                -UserMessage "经过 $MaxRetries 轮自动排障后仍无法稳定上传（原因：$reason），已及时结束上传任务，避免你一直干等。" `
                -Suggestions @(
                    '检查你的网络或加速代理是否开启并能正常打开 github.com，随后让我再试一次。',
                    '也可以改用 GitHub Desktop 桌面客户端手动上传，你的本地源码与安装包全部完好无损。'
                )
            exit 5
        }
    }
}

# Optional: Upload .exe installer to GitHub Release via gh CLI
if (-not [string]::IsNullOrWhiteSpace($ReleaseTag) -and -not [string]::IsNullOrWhiteSpace($ReleaseAsset)) {
    if (-not (Test-Path $ReleaseAsset)) {
        Write-Status -State 'failed' -Attempt 1 -Percent 100 -SpeedText '0 KiB/s' -SpeedKBps 0 -Phase 'release' `
            -UserMessage "找不到要上传到 GitHub Release 的安装包文件：$ReleaseAsset"
        exit 6
    }
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
        Write-Status -State 'failed' -Attempt 1 -Percent 100 -SpeedText '0 KiB/s' -SpeedKBps 0 -Phase 'release' `
            -UserMessage '未检测到 GitHub CLI（gh），无法自动上传 .exe 到 GitHub Release。' `
            -Suggestions @(
                '运行 winget install -e --id GitHub.cli 并 gh auth login 后再试，或直接在 GitHub 网页的 Releases 页面手动拖入 .exe 文件。'
            )
        exit 6
    }

    $assetSizeMB = [math]::Round((Get-Item $ReleaseAsset).Length / 1MB, 1)
    Write-Status -State 'uploading-release' -Attempt 1 -Percent 50 -SpeedText "上传安装包 ($assetSizeMB MB)" -SpeedKBps 0 -Phase 'release' `
        -UserMessage "正在把 .exe 安装包（$assetSizeMB MB）上传到 GitHub Release（标签：$ReleaseTag）..."

    Push-Location $RepoPath
    try {
        & gh release view $ReleaseTag 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) {
            & gh release upload $ReleaseTag $ReleaseAsset --clobber 2>&1 | Out-Null
        } else {
            & gh release create $ReleaseTag $ReleaseAsset --title "WinForge 发布版本 $ReleaseTag" --notes "包含 Windows 中文安装向导 .exe 安装包。" 2>&1 | Out-Null
        }
        if ($LASTEXITCODE -eq 0) {
            Write-Status -State 'completed' -Attempt 1 -Percent 100 -SpeedText '已完成' -SpeedKBps 0 -Phase 'release-done' `
                -UserMessage "GitHub Release 安装包（$ReleaseTag）上传成功！"
        } else {
            Write-Status -State 'failed' -Attempt 1 -Percent 50 -SpeedText '0 KiB/s' -SpeedKBps 0 -Phase 'release-failed' `
                -UserMessage 'GitHub Release 安装包上传失败（可能是网络超时或 gh 未登录），已及时结束。' `
                -Suggestions @('可先确认 gh auth status 已登录，或直接在 GitHub 仓库网页的 Releases 页面拖入该 .exe 文件。')
            exit 7
        }
    } finally {
        Pop-Location
    }
}

exit 0
