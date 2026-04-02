#Requires -Version 5.1
<#
.SYNOPSIS
  将 Git for Windows 的 cmd 目录加入当前用户的 PATH（持久化，新开终端生效）。
  若未安装 Git，请先安装: https://git-scm.com/download/win
#>

function Get-GitCmdDirectory {
  foreach ($reg in @(
      "HKLM:\SOFTWARE\GitForWindows",
      "HKLM:\SOFTWARE\WOW6432Node\GitForWindows"
    )) {
    $install = (Get-ItemProperty -Path $reg -ErrorAction SilentlyContinue).InstallPath
    if ($install) {
      $cmd = Join-Path $install "cmd"
      if (Test-Path (Join-Path $cmd "git.exe")) {
        return $cmd
      }
    }
  }
  foreach ($dir in @(
      "C:\Program Files\Git\cmd",
      "C:\Program Files (x86)\Git\cmd",
      "$env:LOCALAPPDATA\Programs\Git\cmd"
    )) {
    if (Test-Path (Join-Path $dir "git.exe")) {
      return $dir
    }
  }
  return $null
}

$gitCmd = Get-GitCmdDirectory
if (-not $gitCmd) {
  Write-Host "git.exe not found. Install Git for Windows, then run this script again." -ForegroundColor Red
  Write-Host "https://git-scm.com/download/win" -ForegroundColor Yellow
  exit 1
}

$gitCmd = (Resolve-Path $gitCmd).Path.TrimEnd("\")
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
$segments = @()
if ($userPath) {
  $segments = $userPath.Split(";") | ForEach-Object { $_.Trim() } | Where-Object { $_ }
}
$normalized = $gitCmd.ToLowerInvariant()
foreach ($s in $segments) {
  $trim = $s.TrimEnd("\")
  if ($trim.ToLowerInvariant() -eq $normalized) {
    Write-Host "Already in user PATH: $gitCmd" -ForegroundColor Green
    exit 0
  }
}

$newUserPath = if ($segments.Count -gt 0) {
  ($segments + $gitCmd) -join ";"
} else {
  $gitCmd
}
[Environment]::SetEnvironmentVariable("Path", $newUserPath, "User")

Write-Host "Added to user PATH: $gitCmd" -ForegroundColor Green
Write-Host "Restart Cursor / terminals, then run: git --version" -ForegroundColor Yellow
