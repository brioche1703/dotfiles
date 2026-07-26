$ErrorActionPreference = "Stop"

$dotfilesRoot = $PSScriptRoot
$nvimSource = Join-Path $dotfilesRoot "nvim"
$profileSource = Join-Path $dotfilesRoot "powershell\profile.ps1"

$nvimDestination = Join-Path $env:LOCALAPPDATA "nvim"
$profileDestination = $PROFILE

Write-Host "Installing dotfiles from $dotfilesRoot"

# Neovim configuration
if (Test-Path $nvimDestination) {
    $item = Get-Item $nvimDestination

    if ($item.LinkType -eq "Junction" -and
        $item.Target -contains $nvimSource) {
        Write-Host "Neovim junction already exists."
    }
    else {
        $backup = "$nvimDestination.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Write-Host "Backing up existing Neovim config to $backup"
        Move-Item $nvimDestination $backup
    }
}

if (-not (Test-Path $nvimDestination)) {
    New-Item `
        -ItemType Junction `
        -Path $nvimDestination `
        -Target $nvimSource | Out-Null

    Write-Host "Created Neovim junction."
}

# PowerShell profile loader
$profileDirectory = Split-Path $profileDestination

if (-not (Test-Path $profileDirectory)) {
    New-Item -ItemType Directory -Path $profileDirectory -Force | Out-Null
}

$loader = @"
`$dotfilesProfile = "$profileSource"

if (Test-Path `$dotfilesProfile) {
    . `$dotfilesProfile
}
"@

Set-Content -Path $profileDestination -Value $loader

Write-Host "Configured PowerShell profile."
Write-Host "Dotfiles installation complete."
