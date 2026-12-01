# FoldDesk: get a Windows PC ready to be controlled from the phone.
#
#   irm https://raw.githubusercontent.com/Terry7788/FoldDesk/folddesk/folddesk/install/windows.ps1 | iex
#
# It installs the official RustDesk with winget (Microsoft's package manager, part of Windows 10 and 11), opens
# it, and tells you what to set. It changes no settings, sends nothing anywhere, and installs nothing else.
# There is no screen helper for Windows yet, so the picture keeps its black bars.
$ErrorActionPreference = 'Stop'

$exe = Join-Path $env:ProgramFiles 'RustDesk\rustdesk.exe'
if (Test-Path $exe) {
    Write-Host 'RustDesk is already installed.'
} elseif (Get-Command winget -ErrorAction SilentlyContinue) {
    Write-Host 'Installing RustDesk with winget. Windows will ask for permission.'
    winget install --id RustDesk.RustDesk --exact --accept-source-agreements --accept-package-agreements
} else {
    Write-Host 'winget is not available on this PC. Opening the RustDesk download page instead.'
    Start-Process 'https://github.com/rustdesk/rustdesk/releases/latest'
    return
}

if (Test-Path $exe) { Start-Process $exe }

Write-Host ''
Write-Host 'RustDesk is open. In it, once:'
Write-Host '  - Settings > Security: unlock, then set a permanent password. Use a long one nobody could guess.'
Write-Host '  - Note the ID shown on the main window. That ID and the password are what you type into FoldDesk.'
