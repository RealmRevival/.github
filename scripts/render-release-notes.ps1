# SPDX-License-Identifier: AGPL-3.0-only
# Shared GitHub release notes renderer for Realm Revival game emulators.
# Groups commits since the previous v* tag by Conventional Commit type, resolves GitHub logins
# via `gh api` (falling back to author name), appends SHA256SUMS.txt and the compare link.
#
# Runs on Windows PowerShell 5.1 and PowerShell 7.
param(
    [Parameter(Mandatory = $true)][string]$Tag,
    [Parameter(Mandatory = $true)][string]$Repository,
    [Parameter(Mandatory = $true)][string[]]$HeaderLines,
    [Parameter(Mandatory = $true)][string]$Summary,
    [Parameter(Mandatory = $true)][string]$Output,
    [string]$PackageDir = '',
    [string[]]$ChecksumLines = @(),
    [string]$Head = 'HEAD',
    [hashtable]$AuthorAliases = @{},
    [switch]$RedactHexAddresses
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$previous = git describe --tags --match 'v[0-9]*' --abbrev=0 --always "$Head^"
if ($LASTEXITCODE -ne 0) { throw "Cannot inspect the parent of $Head." }
if ($previous -notmatch '^v') { $previous = $null }
$range = if ($previous) { "$previous..$Head" } else { $Head }
$log = @(git -c i18n.logOutputEncoding=UTF-8 log --no-merges '--format=%h%x1f%H%x1f%an%x1f%ae%x1f%s' $range)
if ($LASTEXITCODE -ne 0) { throw 'git log failed' }

$logins = @{}
function Resolve-Login([string]$sha, [string]$name, [string]$email) {
    if ($logins.ContainsKey($email)) { return $logins[$email] }
    $login = $null
    if ($email -match '^(?:\d+\+)?([^@]+)@users\.noreply\.github\.com$') {
        $login = $Matches[1]
    } else {
        try {
            $login = gh api "repos/$Repository/commits/$sha" --jq '.author.login' 2>$null
            if ($LASTEXITCODE -ne 0) { $login = $null }
        } catch { $login = $null }
    }
    $value = if ($login) { "@$login" } else { $name }
    $logins[$email] = $value
    return $value
}

$groups = [ordered]@{
    'Features'                  = New-Object System.Collections.Generic.List[string]
    'Bug Fixes'                 = New-Object System.Collections.Generic.List[string]
    'Refactoring & Performance' = New-Object System.Collections.Generic.List[string]
    'Docs, Tests & Tooling'     = New-Object System.Collections.Generic.List[string]
}
$commits = @()
$byName = @{}
foreach ($k in $AuthorAliases.Keys) { $byName[$k] = $AuthorAliases[$k] }

foreach ($line in $log) {
    $parts = $line -split [char]0x1f
    if ($parts.Count -ne 5) { continue }
    $short, $sha, $name, $email, $subject = $parts
    if ($subject -match '\[skip ci\]' -or $name -match '\[bot\]') { continue }
    if ($RedactHexAddresses) {
        $subject = $subject -replace '(?i)\b(?:0x00|FUN_00)[0-9a-f]{6}\b', '[address]'
    }
    $author = Resolve-Login $sha $name $email
    if ($author.StartsWith('@')) { $byName[$name] = $author }
    $commits += , @($short, $name, $author, $subject)
}

$count = $commits.Count
foreach ($commit in $commits) {
    $short, $name, $author, $subject = $commit
    if (!$author.StartsWith('@') -and $byName.ContainsKey($name)) { $author = $byName[$name] }
    $group = 'Docs, Tests & Tooling'
    $text = $subject
    if ($subject -match '^(\w+)(?:\(([^)]+)\))?!?:\s*(.+)$') {
        $kind = $Matches[1].ToLower()
        $text = if ($Matches[2]) { "**$($Matches[2])**: $($Matches[3])" } else { $Matches[3] }
        switch ($kind) {
            'feat' { $group = 'Features' }
            'fix'  { $group = 'Bug Fixes' }
            { $_ -in 'refactor', 'perf' } { $group = 'Refactoring & Performance' }
        }
    }
    $groups[$group].Add("- $text (``$short``, $author)")
}

$out = New-Object System.Collections.Generic.List[string]
foreach ($line in $HeaderLines) { $out.Add($line) }
$out.Add('')
$out.Add($Summary)
$out.Add('')
$out.Add($(if ($previous) { "### Changes since ``$previous`` ($count commits)" } else { "### Changes ($count commits)" }))
$out.Add('')
foreach ($entry in $groups.GetEnumerator()) {
    if ($entry.Value.Count -eq 0) { continue }
    $out.Add("#### $($entry.Key) ($($entry.Value.Count))")
    foreach ($bullet in $entry.Value) { $out.Add($bullet) }
    $out.Add('')
}

$sums = @($ChecksumLines | Where-Object { $_.Trim() })
if ($sums.Count -eq 0 -and $PackageDir) {
    $sumsPath = Join-Path $PackageDir 'SHA256SUMS.txt'
    if (Test-Path $sumsPath) {
        $sums = @(Get-Content -LiteralPath $sumsPath | Where-Object { $_.Trim() })
    }
}
if ($sums.Count -gt 0) {
    $out.Add('### Checksums')
    $out.Add('```text')
    foreach ($sum in $sums) { $out.Add($sum) }
    $out.Add('```')
    $out.Add('')
}

$out.Add($(if ($previous) {
    "**Full Changelog**: https://github.com/$Repository/compare/$previous...$Tag"
} else {
    "**Full Changelog**: https://github.com/$Repository/commits/$Tag"
}))

$directory = Split-Path -Parent $Output
if ($directory) { New-Item -ItemType Directory -Force $directory | Out-Null }
[System.IO.File]::WriteAllText($Output, ($out -join "`n") + "`n", (New-Object System.Text.UTF8Encoding $false))
Write-Host "Wrote $Output ($count commits since $(if ($previous) { $previous } else { 'the start' }))"
