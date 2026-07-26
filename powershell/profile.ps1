Invoke-Expression (&starship init powershell)
Set-PSReadLineOption -EditMode Vi
Invoke-Expression (& { (zoxide init powershell | Out-String) })

# Better history search
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle ListView

# Case-insensitive completion
Set-PSReadLineOption -HistorySearchCursorMovesToEnd

# Nice aliases
Set-Alias grep rg
Set-Alias cat bat

function c { Clear-Host }
function .. { Set-Location .. }
function ... { Set-Location ../.. }
