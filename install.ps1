$ErrorActionPreference = 'Stop'

# Inherited by the PowerShell that chezmoi starts for its scripts. Without PowerShell 7 that is
# Windows PowerShell, whose default policy refuses script files.
$env:PSExecutionPolicyPreference = 'Bypass'

$repo = 'Team-MaRo/dotfiles'

$command = Get-Command chezmoi -ErrorAction SilentlyContinue
if ($command) {
    $chezmoi = $command.Source
} else {
    $binDir = Join-Path $HOME '.local\bin'
    $chezmoi = Join-Path $binDir 'chezmoi.exe'
    if (-not (Test-Path $chezmoi)) {
        Invoke-Expression "&{$(Invoke-RestMethod 'https://get.chezmoi.io/ps1')} -b '$binDir'"
    }
}

# Piped through `irm | iex` there is no checkout next to the script, so chezmoi clones the repo itself.
if ($PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot '.chezmoiroot'))) {
    & $chezmoi init --apply --source $PSScriptRoot @args
} else {
    & $chezmoi init --apply $repo @args
}
exit $LASTEXITCODE
