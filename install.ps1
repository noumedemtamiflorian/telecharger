$ErrorActionPreference = "Stop"

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
} catch {}
try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
} catch {}

$RepoRawBase = "https://raw.githubusercontent.com/noumedemtamiflorian/telecharger/main"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Refresh-Path {
    $machinePath = [Environment]::GetEnvironmentVariable("Path", "Machine")
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $parts = @()
    if ($machinePath) { $parts += $machinePath }
    if ($userPath) { $parts += $userPath }
    if ($parts.Count -gt 0) {
        $env:Path = ($parts -join ";")
    }
}

function Find-GitBash {
    $candidates = @(
        (Join-Path $env:ProgramFiles "Git\bin\bash.exe"),
        (Join-Path ${env:ProgramFiles(x86)} "Git\bin\bash.exe"),
        (Join-Path $env:LOCALAPPDATA "Programs\Git\bin\bash.exe"),
        (Join-Path $env:USERPROFILE "scoop\apps\git\current\bin\bash.exe")
    )
    if ($env:ChocolateyInstall) {
        $candidates += (Join-Path $env:ChocolateyInstall "lib\git\tools\bin\bash.exe")
    }
    foreach ($c in $candidates) {
        if ($c -and (Test-Path -LiteralPath $c)) {
            return $c
        }
    }

    $gitCmd = Get-Command git.exe -ErrorAction SilentlyContinue
    if ($gitCmd) {
        $gitDir = Split-Path -Parent $gitCmd.Source
        foreach ($rel in @("bash.exe", "..\bin\bash.exe", "..\..\bin\bash.exe")) {
            $p = [System.IO.Path]::GetFullPath((Join-Path $gitDir $rel))
            if (Test-Path -LiteralPath $p) {
                return $p
            }
        }
    }

    $bashCmds = Get-Command bash.exe -All -ErrorAction SilentlyContinue
    foreach ($b in $bashCmds) {
        $src = $b.Source
        if ($src -and ($src -notmatch '\\Windows\\System32\\bash\.exe$') -and ($src -notmatch '\\WindowsApps\\bash\.exe$')) {
            if (Test-Path -LiteralPath $src) {
                return $src
            }
        }
    }

    return $null
}

function Find-Python3 {
    foreach ($cand in @("python", "python3")) {
        $cmd = Get-Command $cand -ErrorAction SilentlyContinue
        if (-not $cmd) { continue }
        if ($cmd.Source -match '\\WindowsApps\\') {
            # L'alias Microsoft Store peut echouer si Python n'est pas installe ; on teste reellement
        }
        try {
            & $cmd.Source -c "import sys; assert sys.version_info[0] >= 3" *> $null
            if ($LASTEXITCODE -eq 0) {
                return $cmd.Source
            }
        } catch {}
    }
    return $null
}

function Install-WingetPkg {
    param(
        [Parameter(Mandatory = $true)][string]$Id,
        [Parameter(Mandatory = $true)][string]$Label
    )
    Write-Host "Installation de $Label ($Id)..." -ForegroundColor Cyan
    try {
        & winget install -e --id $Id --accept-package-agreements --accept-source-agreements
    } catch {
        Write-Host "Avertissement lors de l'installation de $Label : $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

function Get-RepoTextFile {
    param(
        [Parameter(Mandatory = $true)][string]$FileName
    )
    if ($PSScriptRoot) {
        $localPath = Join-Path $PSScriptRoot $FileName
        if (Test-Path -LiteralPath $localPath) {
            return [System.IO.File]::ReadAllText($localPath, [System.Text.Encoding]::UTF8)
        }
    }
    $url = "$RepoRawBase/$FileName"
    $tmp = [System.IO.Path]::GetTempFileName()
    try {
        Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $tmp
        return [System.IO.File]::ReadAllText($tmp, [System.Text.Encoding]::UTF8)
    } finally {
        if (Test-Path -LiteralPath $tmp) {
            Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
        }
    }
}

Write-Host "=== Installation de telecharger pour Windows ===" -ForegroundColor Cyan

$wingetCmd = Get-Command winget.exe -ErrorAction SilentlyContinue
$depsInstalled = $false

$gitBash = Find-GitBash
if (-not $gitBash) {
    Write-Host "Git Bash est absent. Tentative d'installation de Git for Windows..." -ForegroundColor Yellow
    if ($wingetCmd) {
        Install-WingetPkg -Id "Git.Git" -Label "Git for Windows"
        Refresh-Path
        $depsInstalled = $true
        $gitBash = Find-GitBash
    }
    if (-not $gitBash) {
        Write-Host ""
        Write-Host "Impossible de trouver ou d'installer Git Bash automatiquement." -ForegroundColor Red
        Write-Host "Installe Git for Windows depuis : https://git-scm.com/download/win" -ForegroundColor Yellow
        Write-Host "Puis relance ce script d'installation." -ForegroundColor Yellow
        return
    }
}
Write-Host "[OK] Git Bash detecte : $gitBash" -ForegroundColor Green

$pyExe = Find-Python3
$hasFfmpeg = [bool](Get-Command ffmpeg.exe -ErrorAction SilentlyContinue)
$hasYtdlp = [bool](Get-Command yt-dlp.exe -ErrorAction SilentlyContinue)
$hasAria2 = [bool](Get-Command aria2c.exe -ErrorAction SilentlyContinue)

if ($wingetCmd) {
    if (-not $pyExe) {
        Install-WingetPkg -Id "Python.Python.3.12" -Label "Python 3.12"
        $depsInstalled = $true
    }
    if (-not $hasFfmpeg) {
        Install-WingetPkg -Id "Gyan.FFmpeg" -Label "FFmpeg"
        $depsInstalled = $true
    }
    if (-not $hasYtdlp) {
        Install-WingetPkg -Id "yt-dlp.yt-dlp" -Label "yt-dlp"
        $depsInstalled = $true
    }
    if (-not $hasAria2) {
        Install-WingetPkg -Id "aria2.aria2" -Label "aria2"
        $depsInstalled = $true
    }
    if ($depsInstalled) {
        Refresh-Path
        $pyExe = Find-Python3
    }
} else {
    $missing = @()
    if (-not $pyExe) { $missing += "python" }
    if (-not $hasFfmpeg) { $missing += "ffmpeg" }
    if (-not $hasYtdlp) { $missing += "yt-dlp" }
    if ($missing.Count -gt 0) {
        Write-Host "winget introuvable. Pense a installer manuellement : $($missing -join ', ')" -ForegroundColor Yellow
    }
}

if ($pyExe) {
    $hasCurlCffi = $false
    try {
        & $pyExe -c "import curl_cffi" *> $null
        if ($LASTEXITCODE -eq 0) { $hasCurlCffi = $true }
    } catch {}
    if (-not $hasCurlCffi) {
        Write-Host "Installation de curl_cffi (optionnel, utile pour sites proteges)..." -ForegroundColor Cyan
        try {
            & $pyExe -m pip install --upgrade curl_cffi *> $null
        } catch {}
    }
}

$binDir = Join-Path $env:USERPROFILE ".local\bin"
if (-not (Test-Path -LiteralPath $binDir)) {
    New-Item -ItemType Directory -Path $binDir -Force | Out-Null
}

$telechargerDest = Join-Path $binDir "telecharger"
$telechargerCmdDest = Join-Path $binDir "telecharger.cmd"

Write-Host "Telechargement et installation dans $binDir..." -ForegroundColor Cyan
$telechargerText = (Get-RepoTextFile -FileName "telecharger") -replace "`r`n", "`n" -replace "`r", "`n"
[System.IO.File]::WriteAllText($telechargerDest, $telechargerText, $Utf8NoBom)

$cmdText = (Get-RepoTextFile -FileName "telecharger.cmd") -replace "`r`n", "`n" -replace "`r", "`n"
$cmdText = $cmdText -replace "`n", "`r`n"
[System.IO.File]::WriteAllText($telechargerCmdDest, $cmdText, $Utf8NoBom)

# Ajout idempotent au PATH utilisateur Windows
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
$normTarget = $binDir.TrimEnd('\')
$alreadyInUserPath = $false
if ($userPath) {
    foreach ($entry in ($userPath -split ';')) {
        if ($entry.Trim().TrimEnd('\') -ieq $normTarget) {
            $alreadyInUserPath = $true
            break
        }
    }
}
if (-not $alreadyInUserPath) {
    $newUserPath = if ([string]::IsNullOrWhiteSpace($userPath)) { $binDir } else { "$binDir;$userPath" }
    [Environment]::SetEnvironmentVariable("Path", $newUserPath, "User")
    Write-Host "[OK] Ajoute au PATH utilisateur Windows : $binDir" -ForegroundColor Green
}

$alreadyInSessionPath = $false
foreach ($entry in ($env:Path -split ';')) {
    if ($entry.Trim().TrimEnd('\') -ieq $normTarget) {
        $alreadyInSessionPath = $true
        break
    }
}
if (-not $alreadyInSessionPath) {
    $env:Path = "$binDir;$env:Path"
}

# Ajout au ~/.bashrc pour Git Bash egalement
$bashrcPath = Join-Path $env:USERPROFILE ".bashrc"
$exportLine = 'export PATH="$HOME/.local/bin:$PATH"'
$bashrcContent = ""
if (Test-Path -LiteralPath $bashrcPath) {
    $bashrcContent = [System.IO.File]::ReadAllText($bashrcPath, [System.Text.Encoding]::UTF8)
}
if ($bashrcContent -notmatch '\.local/bin') {
    $normalized = $bashrcContent -replace "`r`n", "`n"
    if ($normalized.Length -gt 0 -and -not $normalized.EndsWith("`n")) {
        $normalized += "`n"
    }
    $normalized += "$exportLine`n"
    [System.IO.File]::WriteAllText($bashrcPath, $normalized, $Utf8NoBom)
}

Write-Host ""
Write-Host "[OK] telecharger installe dans $binDir" -ForegroundColor Green
Write-Host "Lance maintenant dans PowerShell ou CMD : telecharger" -ForegroundColor Cyan
if ($depsInstalled) {
    Write-Host "Note : si une dependance vient d'etre installee et n'est pas reconnue, ferme puis rouvre PowerShell." -ForegroundColor Yellow
}
