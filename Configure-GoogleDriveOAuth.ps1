# Configure or validate the private Google Drive OAuth desktop client.
# No credential values are printed. The generated ApiKeys.cs is ignored by Git.
[CmdletBinding()]
param(
    [string]$ApiKeysPath = (Join-Path $PSScriptRoot 'KeeAnywhere\ApiKeys.cs'),
    [string]$ClientJson
)
$ErrorActionPreference = 'Stop'
function Test-GoogleClient([string]$id, [string]$secret) {
    return ($id -cmatch '^[A-Za-z0-9_-]+\.apps\.googleusercontent\.com$' -and
            $secret -cmatch '^[A-Za-z0-9_-]+$' -and
            $secret -notmatch '^(dummy|placeholder|your[_-].*)$')
}
function Get-KeyPattern([string]$name) {
    return '(?m)^([ \t]*internal[ \t]+const[ \t]+string[ \t]+' + [regex]::Escape($name) + '[ \t]*=[ \t]*")([^"\r\n]*)("[ \t]*;)'
}
function Read-Key([string]$source, [string]$name) {
    $matches = [regex]::Matches($source, (Get-KeyPattern $name))
    if ($matches.Count -ne 1) { throw "Missing or ambiguous $name declaration in ApiKeys.cs." }
    return $matches[0].Groups[2].Value
}
try {
    if ($ClientJson) {
        # Google Cloud downloaded Desktop app JSON; reject web application credentials.
        try {
            $config = Get-Content -LiteralPath $ClientJson -Raw | ConvertFrom-Json
            $id = [string]$config.installed.client_id
            $secret = [string]$config.installed.client_secret
        } catch { throw 'Unable to read Google OAuth desktop-client JSON.' }
        if (-not (Test-GoogleClient $id $secret)) { throw 'Google OAuth JSON must contain valid-shaped installed client_id and client_secret values.' }
        $source = if (Test-Path -LiteralPath $ApiKeysPath -PathType Leaf) {
            [IO.File]::ReadAllText([IO.Path]::GetFullPath($ApiKeysPath))
        } else {
            [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'KeeAnywhere\ApiKeys.Template.cs'))
        }
        # Check exact declarations before replacing. Only Google Drive values are changed.
        $null = Read-Key $source 'GoogleDriveClientId'
        $null = Read-Key $source 'GoogleDriveClientSecret'
        $source = [regex]::Replace($source, (Get-KeyPattern 'GoogleDriveClientId'), [Text.RegularExpressions.MatchEvaluator]{ param($m) $m.Groups[1].Value + $id + $m.Groups[3].Value })
        $source = [regex]::Replace($source, (Get-KeyPattern 'GoogleDriveClientSecret'), [Text.RegularExpressions.MatchEvaluator]{ param($m) $m.Groups[1].Value + $secret + $m.Groups[3].Value })
        [IO.File]::WriteAllText([IO.Path]::GetFullPath($ApiKeysPath), $source, (New-Object System.Text.UTF8Encoding($true)))
    }
    if (-not (Test-Path -LiteralPath $ApiKeysPath -PathType Leaf)) { throw 'ApiKeys.cs is missing. Configure a private Google OAuth desktop client first.' }
    $source = [IO.File]::ReadAllText([IO.Path]::GetFullPath($ApiKeysPath))
    $id = Read-Key $source 'GoogleDriveClientId'
    $secret = Read-Key $source 'GoogleDriveClientSecret'
    if (-not (Test-GoogleClient $id $secret)) { throw 'Google OAuth client is missing or still a placeholder. Configure a private desktop client before building for use.' }
    Write-Host 'Google OAuth configuration format OK (not an online authentication test).'
    exit 0
} catch {
    # Do not include parser input, JSON contents or credential values in output.
    Write-Error ("Google OAuth configuration validation failed. " + $_.Exception.Message) -ErrorAction Continue
    exit 1
}
