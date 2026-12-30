[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateSet('Neovim','Lazygit','Git','PowerShell','Terminal','Herdr')]
    [string[]]$Only = @('Neovim','Lazygit','Git','PowerShell','Terminal','Herdr'),
    [string]$UserRoot = $HOME,
    [string]$LocalRoot = $env:LOCALAPPDATA,
    [string]$ProfilePath = $PROFILE.CurrentUserCurrentHost,
    [string]$TerminalPath = (Join-Path $LocalRoot 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'),
    [string]$RoamingRoot = $env:APPDATA
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$stamp = Get-Date -Format yyyyMMdd-HHmmss-ffff
$failed = @()

function Install-Entry($path, $kind, $value) {
    $parent = Split-Path -Parent $path
    $existing = if (Test-Path -LiteralPath $path) { Get-Item -LiteralPath $path -Force }
    if ($kind -eq 'Loader') {
        if ($existing -and (Get-Content -LiteralPath $path -Raw).Trim() -eq $value.Trim()) { return }
    } else {
        if (!(Test-Path -LiteralPath $value)) { throw "Missing source $value" }
        if ($existing -and $existing.LinkType -eq $kind -and $existing.Target -contains $value) { return }
    }
    if (!$PSCmdlet.ShouldProcess($path, "Install $kind with backup if needed")) { return }
    [void][IO.Directory]::CreateDirectory($parent)
    $tmp = "$path.new-$stamp"
    $backup = "$path.backup-$stamp"
    if ($kind -eq 'Loader') {
        [IO.File]::WriteAllText($tmp, $value, [Text.UTF8Encoding]::new($true))
    } else {
        New-Item -ItemType $kind -Path $tmp -Target $value | Out-Null
    }
    if ($existing) {
        Rename-Item -LiteralPath $path -NewName (Split-Path $backup -Leaf)
        Write-Host "Backup $backup"
    }
    try {
        Rename-Item -LiteralPath $tmp -NewName (Split-Path $path -Leaf)
    } catch {
        if ($existing) { Rename-Item -LiteralPath $backup -NewName (Split-Path $path -Leaf) }
        throw
    }
    Write-Host "Installed $path"
}

function Install-GitSettings {
    $file = Join-Path $UserRoot '.gitconfig'
    $source = (Join-Path $root 'git\.gitconfig').Replace('\','/')
    if (!(Test-Path -LiteralPath $source)) { throw "Missing $source" }
    if (Test-Path -LiteralPath $file) {
        $paths = @(git config --file $file --get-all include.path)
        if ($LASTEXITCODE -gt 1) { throw "Cannot read $file" }
        if ($paths -contains $source) { return }
    }
    if (!$PSCmdlet.ShouldProcess($file, "Include $source")) { return }
    if (Test-Path -LiteralPath $file) { Copy-Item -LiteralPath $file -Destination "$file.backup-$stamp" }
    git config --file $file --add include.path $source
    if ($LASTEXITCODE) { throw "Cannot update $file" }
}

foreach ($component in $Only) {
    try {
        switch ($component) {
            Neovim {
                if (!(Test-Path "$root\nvim\init.lua")) { throw 'Missing init.lua' }
                Install-Entry (Join-Path $LocalRoot nvim) Junction "$root\nvim"
            }
            Lazygit {
                if (!(Test-Path "$root\lazygit\config.yml")) { throw 'Missing config.yml' }
                $dir = Join-Path $LocalRoot 'lazygit'
                $state = Join-Path $dir 'state.yml'
                if ((Test-Path -LiteralPath $state) -and !(Test-Path "$root\lazygit\state.yml")) {
                    if ($PSCmdlet.ShouldProcess($state, 'Preserve local Lazygit state')) {
                        Copy-Item -LiteralPath $state -Destination "$root\lazygit\state.yml"
                    }
                }
                Install-Entry $dir Junction "$root\lazygit"
            }
            Git { Install-GitSettings }
            Herdr {
                Install-Entry (Join-Path $RoamingRoot 'herdr\config.toml') HardLink "$root\herdr\config.toml"
            }
            PowerShell {
                if ($PSVersionTable.PSVersion.Major -lt 7 -and !$PSBoundParameters.ContainsKey('ProfilePath')) {
                    throw 'Run this installer with PowerShell 7 to configure the profile.'
                }
                $source = "$root\powershell\profile.ps1"
                if (!(Test-Path -LiteralPath $source)) { throw "Missing $source" }
                $loader = @"
`$dotfilesProfile = '$($source.Replace("'","''"))'
if (Test-Path -LiteralPath `$dotfilesProfile) {
    . `$dotfilesProfile
}
"@
                Install-Entry $ProfilePath Loader $loader
            }
            Terminal {
                if (!(Test-Path -LiteralPath (Split-Path $TerminalPath -Parent))) {
                    Write-Warning 'Windows Terminal settings directory missing. Start Terminal once or specify -TerminalPath.'
                    continue
                }
                Install-Entry $TerminalPath SymbolicLink "$root\windows-terminal\settings.json"
            }
        }
    } catch {
        $failed += $component
        Write-Warning "$component - $_"
    }
}
if ($failed) { throw "Installation incomplete for $($failed -join ', ')" }
