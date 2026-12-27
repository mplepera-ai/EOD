param(
    [Parameter(Mandatory = $true)][string]$Godot,
    [string]$RuntimeRoot = (Join-Path $PSScriptRoot '..\.test-runtime'),
    [string]$CertificateBundle = '',
    [string]$Log = (Join-Path $PSScriptRoot '..\docs\baselines\test-output.txt')
)
$ErrorActionPreference = 'Stop'
$repository = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$engine = (Resolve-Path -LiteralPath $Godot).Path
$version = & $engine --version
if ($version -ne '4.7.2.stable.official.ed1daf0bf') { throw "Wrong engine build: $version" }
New-Item -ItemType Directory -Force $RuntimeRoot | Out-Null
$runtime = (Resolve-Path -LiteralPath $RuntimeRoot).Path
$previousAppData = $env:APPDATA
$previousLocalAppData = $env:LOCALAPPDATA
$override = Join-Path $repository 'override.cfg'
$createdOverride = $false
try {
    $env:APPDATA = Join-Path $runtime 'roaming'
    $env:LOCALAPPDATA = Join-Path $runtime 'local'
    New-Item -ItemType Directory -Force $env:APPDATA, $env:LOCALAPPDATA | Out-Null
    if ($CertificateBundle) {
        if (Test-Path -LiteralPath $override) { throw 'Refusing to overwrite existing override.cfg' }
        $certificate = (Resolve-Path -LiteralPath $CertificateBundle).Path.Replace('\', '/')
        if ($certificate.Contains('"')) { throw 'Invalid certificate path' }
        @"
[network]
tls/certificate_bundle_override="$certificate"
"@ | Set-Content -LiteralPath $override -Encoding utf8
        $createdOverride = $true
    }
    $output = & $engine --headless --path $repository --script res://tests/run.gd --quit-after 600 2>&1
    $exitCode = $LASTEXITCODE
    $output | Set-Content -LiteralPath $Log -Encoding utf8
    $output | ForEach-Object { Write-Output $_ }
    $text = $output -join "`n"
    if ($exitCode -ne 0 -or $text -notmatch 'SUMMARY groups=\d+ checks=\d+ failures=0' -or $text -match '(?m)(ERROR:|SCRIPT ERROR:|WARNING:|FAIL[: ])') {
        throw "Headless verification failed (exit $exitCode); inspect $Log"
    }
} finally {
    $env:APPDATA = $previousAppData
    $env:LOCALAPPDATA = $previousLocalAppData
    if ($createdOverride) { Remove-Item -LiteralPath $override }
}
