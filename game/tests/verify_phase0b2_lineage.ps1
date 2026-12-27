param(
    [string]$Git = 'git',
    [string]$Repository = (Join-Path $PSScriptRoot '..')
)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path -LiteralPath $Repository).Path
$accepted = '32a79aca6ef52293c770f057f06fb8e7dc7407a0'
$baseline = 'cf65261bf8f359dd2b70881f1074e1dc19f9c3b6'
function Invoke-CheckedGit([string[]]$GitArgs) {
    $result = & $Git -c "safe.directory=$repo" -C $repo @GitArgs
    if ($LASTEXITCODE -ne 0) { throw "Lineage gate failed: $GitArgs" }
    return $result
}
$head = Invoke-CheckedGit @('rev-parse', 'HEAD')
$tag = Invoke-CheckedGit @('rev-parse', 'checkpoint-phase0b1-accepted^{commit}')
if ($tag -ne $accepted) { throw 'Wrong accepted checkpoint tag' }
if ($head -ne $accepted) {
    $parent = Invoke-CheckedGit @('rev-parse', 'HEAD^')
    if ($parent -ne $accepted) { throw 'Candidate must directly descend from accepted Phase 0B.1' }
}
Invoke-CheckedGit @('merge-base', '--is-ancestor', $baseline, 'HEAD')
Invoke-CheckedGit @('merge-base', '--is-ancestor', $accepted, 'HEAD')
Write-Output "LINEAGE HEAD=$head accepted=$accepted baseline=$baseline PASS"
