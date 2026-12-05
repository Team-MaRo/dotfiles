$env:Path = "$HOME\.local\bin;$env:Path"

if (Get-Command starship -ErrorAction Ignore) {
    $env:STARSHIP_CONFIG = "$HOME\.config\starship-pwsh.toml"
    Invoke-Expression (&starship init powershell)
}
# After starship: mise wraps the prompt function it finds, and starship replaces it.
if (Get-Command mise -ErrorAction Ignore) {
    (&mise activate pwsh) | Out-String | Invoke-Expression
}
