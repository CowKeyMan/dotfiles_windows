Set-PSReadLineOption -Colors @{
  Parameter = "White"
  Operator = "White"
}

$VCFolderCommunity = 'C:\Program Files\Microsoft Visual Studio\18\Community'
$VCFolderProfessional = 'C:\Program Files\Microsoft Visual Studio\18\Professional'
if (Test-Path -Path $VCFolderCommunity) {
Import-Module "C:\Program Files\Microsoft Visual Studio\18\Community\Common7\Tools\Microsoft.VisualStudio.DevShell.dll"
Enter-VsDevShell -VsInstallPath "C:\Program Files\Microsoft Visual Studio\18\Community" -SkipAutomaticLocation -Arch amd64
} elseif (Test-Path -Path $VCFolderProfessional) {
Import-Module "C:\Program Files\Microsoft Visual Studio\18\Professional\Common7\Tools\Microsoft.VisualStudio.DevShell.dll"
Enter-VsDevShell -VsInstallPath "C:\Program Files\Microsoft Visual Studio\18\Professional" -SkipAutomaticLocation -Arch amd64
}

Set-PSReadlineOption -EditMode Vi

# Aliases
function gits { git status @args }
function vim { nvim @args }
function d { cd ~/Desktop }
function ex { explorer.exe .}

Set-PSReadlineKeyHandler -Key Tab -Function MenuComplete

$env:CXX = "clang++.exe"
$env:CC = "clang.exe"

(&mise activate pwsh) | Out-String | Invoke-Expression
Invoke-Expression  (&task --completion powershell | Out-String)

# [System.Console]::OutputEncoding = [System.Text.Encoding]::Unicode

if ($PWD.Path -eq "$env:SystemRoot\System32") {
    Set-Location $HOME
}

Set-Variable -Name MaximumHistoryCount -Value 30000

Set-PSReadLineOption –HistoryNoDuplicates:$True
Set-PSReadLineOption -ViModeIndicator:Cursor

# Fzf
# Set-PSReadLineKeyHandler -Chord Ctrl+r -ScriptBlock {
#     $command = Get-Content (Get-PSReadlineOption).HistorySavePath | ForEach-Object -Begin { $hash = @{} } -Process { if (!$hash[$_]) { $hash[$_] = $true; $_ } } | fzf --tac
#     [Microsoft.PowerShell.PSConsoleReadLine]::Insert($command)
# }

Set-PSReadLineKeyHandler -Chord Ctrl+r -ScriptBlock {
    $history = Get-Content (Get-PSReadlineOption).HistorySavePath
    if ($history) {
        [array]::Reverse($history)
        $unique = $history | Select-Object -Unique
        [array]::Reverse($unique)
        
        # Adding --scheme=history ensures recent matches stay closest to your cursor
        $command = $unique | fzf --tac --no-sort
        if ($command) {
          [Microsoft.PowerShell.PSConsoleReadLine]::Insert($command)
        }
    }
}

function Invoke-LastCommand {
  $lastCmd = Get-History |
    Where-Object { $_.CommandLine -ne 'k' -and $_.CommandLine -notlike 'Invoke-LastCommand*' } |
    Select-Object -Last 1 |
    Select-Object - ExpandProperty CommandLine
  if ($lastCmd) {
    Write-Host "Running: $lastCmd" -ForegroundColor Cyan
    Invoke-Expression $lastCmd
    $historyPath = (Get-PSReadLineOption).HistorySavePath
    Add-Content -Path $hidtoryPath -Value $lastCmd
  }
}
Set-Alias -Name k -Value Invoke-LastCommand

Set-PSReadLineKeyHandler -Chord 'Ctrl+Spacebar' -Function Complete

if (Test-Path -Path $HOME/profile_extras.ps1) {
  . $HOME/profile_extras.ps1
}

$env:UV_EXCLUDE_NEWER = (Get-Date).ToUniversalTime().AddMonths(-1).ToString('yyyy-MM-ddTHH:mm:ssZ')

# Note: To set global env variables, use the setup_env_variables script
