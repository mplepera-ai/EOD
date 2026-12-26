param(
    [string]$Git = 'git',
    [string]$Repository = (Join-Path $PSScriptRoot '..')
)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path -LiteralPath $Repository).Path
$accepted = '16e3a38e8c6fc0ae968e0434229c09a1627b08a9'
$prior = '32a79aca6ef52293c770f057f06fb8e7dc7407a0'
function Invoke-CheckedGit([string[]]$GitArgs) {
    $result = & $Git -c "safe.directory=$repo" -C $repo @GitArgs
    if ($LASTEXITCODE -ne 0) { throw "Phase 0B.3 lineage gate failed: $GitArgs" }
    return $result
}
$head = Invoke-CheckedGit @('rev-parse', 'HEAD')
$tag = Invoke-CheckedGit @('rev-parse', 'checkpoint-phase0b2-accepted^{commit}')
if ($tag -ne $accepted) { throw 'Wrong accepted Phase 0B.2 tag' }
if ($head -ne $accepted) {
    $parent = Invoke-CheckedGit @('rev-parse', 'HEAD^')
    if ($parent -ne $accepted) { throw 'Candidate must directly descend from accepted Phase 0B.2' }
}
Invoke-CheckedGit @('merge-base', '--is-ancestor', $prior, 'HEAD')
Invoke-CheckedGit @('merge-base', '--is-ancestor', $accepted, 'HEAD')
$protected = @('ai/humans/utility_selector.gd', 'ai/humans/action_context.gd', 'simulation/humans/human_config.gd', 'simulation/humans/human_maintenance.gd', 'core/numeric/fixed_point.gd', 'persistence/codecs/canonical_json.gd', 'events/event_ledger.gd', 'tests/phase0b1.gd', 'tests/phase0b2.gd')
foreach ($path in $protected) {
    $change = Invoke-CheckedGit @('diff', $accepted, '--', $path)
    if ($change) { throw "Protected accepted file changed: $path" }
}
Write-Output "LINEAGE HEAD=$head accepted=$accepted prior=$prior PASS; M.1 and protected files unchanged"
