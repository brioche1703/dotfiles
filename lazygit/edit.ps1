param([Parameter(Mandatory, Position=0)][string]$FileName)
$ErrorActionPreference = 'Stop'
$path = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($FileName)
if ($env:NVIM -and $env:NVIM_LAZYGIT_WIN) {
    $win = [int]$env:NVIM_LAZYGIT_WIN
    $encoded = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($path))
    nvim --headless -u NONE -i NONE --server $env:NVIM --remote-send "<C-\><C-N><Cmd>lua require([[brioche1703.plugins.git]]).return_to_editor($win, '$encoded')<CR>"
    exit $LASTEXITCODE
} else {
    nvim $path
}
