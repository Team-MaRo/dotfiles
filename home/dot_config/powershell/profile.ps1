$env:Path = "$HOME\.local\bin;$env:Path"

if (Get-Command mise -ErrorAction Ignore) {
    (&mise activate pwsh) | Out-String | Invoke-Expression
}
if (Get-Command starship -ErrorAction Ignore) {
    Invoke-Expression (&starship init powershell)
}
