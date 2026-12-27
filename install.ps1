$ErrorActionPreference = "Stop"

$Version = if ($env:DNSHE_VERSION) { $env:DNSHE_VERSION } else { "v1.0.0" }
$BaseUrl = "https://github.com/jdjdhdh82727/dnshe-tool-node/releases/download/$Version"

$ProcArch = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString().ToLower()
switch ($ProcArch) {
  "arm64" { $Asset = "dnshe-tool-windows-arm64.exe" }
  "x64"   { $Asset = "dnshe-tool-windows-amd64.exe" }
  "amd64" { $Asset = "dnshe-tool-windows-amd64.exe" }
  default { throw "Unsupported Windows architecture: $ProcArch" }
}

$Url = "$BaseUrl/$Asset"
$InstallDir = Join-Path $env:LOCALAPPDATA "Programs\dnshe-tool"
$DestPath = Join-Path $InstallDir "dnshe-tool.exe"
$TmpPath = Join-Path $env:TEMP "$Asset.$PID.tmp"

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null

Write-Host "Downloading $Asset from $Url..."
if (Get-Command curl.exe -ErrorAction SilentlyContinue) {
  & curl.exe -fsSL $Url -o $TmpPath
} else {
  Invoke-WebRequest -Uri $Url -OutFile $TmpPath
}

Move-Item -Path $TmpPath -Destination $DestPath -Force

$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
$PathParts = if ($UserPath) { $UserPath -split ";" } else { @() }
if ($PathParts -notcontains $InstallDir) {
  $NewPath = (@($PathParts + $InstallDir) | Where-Object { $_ }) -join ";"
  [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
  $env:Path = "$env:Path;$InstallDir"
  Write-Host "Added $InstallDir to User PATH."
}

Write-Host "Installed successfully to $DestPath"
& $DestPath --version
