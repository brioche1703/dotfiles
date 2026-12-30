Invoke-Expression (& starship init powershell)
Invoke-Expression (& { (zoxide init powershell | Out-String) })

Set-PSReadLineOption -EditMode Vi
Set-PSReadLineOption -ViModeIndicator Cursor

try {
    Set-PSReadLineOption -PredictionSource History
    Set-PSReadLineOption -PredictionViewStyle ListView
}
catch {
    # Some redirected or non-interactive hosts do not support prediction rendering.
}
Set-PSReadLineOption -HistorySearchCursorMovesToEnd

Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward

Set-Alias grep rg
Set-Alias cat bat

Set-PSReadLineOption -BellStyle None

function ll { Get-ChildItem -Force }

function c { Clear-Host }
function .. { Set-Location .. }
function ... { Set-Location ../.. }

Set-Alias -Name g -Value git
Set-Alias -Name vim -Value nvim
