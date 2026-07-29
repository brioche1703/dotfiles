$ErrorActionPreference = "Stop"

$dotfilesRoot = $PSScriptRoot
$nvimSource = Join-Path $dotfilesRoot "nvim"
$profileSource = Join-Path $dotfilesRoot "powershell\profile.ps1"
$weztermSource = Join-Path $dotfilesRoot "wezterm"

$nvimDestination = Join-Path $env:LOCALAPPDATA "nvim"
$profileDestination = $PROFILE
$weztermConfigRoot = Join-Path $HOME ".config"
$weztermDestination = Join-Path $weztermConfigRoot "wezterm"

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

# WezTerm configuration
if (-not (Test-Path $weztermConfigRoot)) {
    New-Item -ItemType Directory -Path $weztermConfigRoot -Force | Out-Null
}

if (Test-Path $weztermDestination) {
    $item = Get-Item $weztermDestination

    if ($item.LinkType -eq "Junction" -and
        $item.Target -contains $weztermSource) {
        Write-Host "WezTerm junction already exists."
    }
    else {
        $backup = "$weztermDestination.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Write-Host "Backing up existing WezTerm config to $backup"
        Move-Item $weztermDestination $backup
    }
}

if (-not (Test-Path $weztermDestination)) {
    New-Item `
        -ItemType Junction `
        -Path $weztermDestination `
        -Target $weztermSource | Out-Null

    Write-Host "Created WezTerm junction."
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

if (Test-Path $profileDestination) {
    $currentProfile = Get-Content -Path $profileDestination -Raw

    if ($currentProfile.Trim() -eq $loader.Trim()) {
        Write-Host "PowerShell profile loader already configured."
    }
    else {
        $profileBackup = "$profileDestination.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Write-Host "Backing up existing PowerShell profile to $profileBackup"
        Copy-Item -Path $profileDestination -Destination $profileBackup
        Set-Content -Path $profileDestination -Value $loader
        Write-Host "Configured PowerShell profile."
    }
}
else {
    Set-Content -Path $profileDestination -Value $loader
    Write-Host "Configured PowerShell profile."
}

Write-Host "Dotfiles installation complete."
