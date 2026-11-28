#requires -Version 5.1
<#
.SYNOPSIS
List or inspect bundled theme data without downloading or launching WinUtil.
#>
[CmdletBinding()]
param([ValidatePattern('^[a-z0-9]+(-[a-z0-9]+)*$')][string]$Name)

$ErrorActionPreference = 'Stop'
$designRoot = Join-Path $PSScriptRoot 'designs'
if ($Name) {
    $manifest = Join-Path (Join-Path $designRoot $Name) 'design.json'
    if (!(Test-Path -LiteralPath $manifest -PathType Leaf)) { throw "Unknown design: $Name" }
    $raw = Get-Content -LiteralPath $manifest -Raw -Encoding UTF8
    $design = $raw | ConvertFrom-Json
    if ($design.slug -cne $Name) { throw 'Design manifest name does not match its folder.' }
    $raw
    return
}
$designs = @(Get-ChildItem -LiteralPath $designRoot -Directory | Sort-Object Name | ForEach-Object {
    $manifest = Join-Path $_.FullName 'design.json'
    $design = Get-Content -LiteralPath $manifest -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($design.slug -cne $_.Name) { throw 'Design manifest name does not match its folder.' }
    [ordered]@{ slug = $design.slug; name = $design.name; tagline = $design.tagline }
})
$json = [ordered]@{ schemaVersion = 1; designs = $designs } | ConvertTo-Json -Depth 4
# Keep the exported JSON lossless when console encodings differ.
[regex]::Replace($json, '[^\x00-\x7F]', {
    param($match)
    '\u{0:x4}' -f [int][char]$match.Value[0]
})
