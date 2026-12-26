param(
    [Parameter(Mandatory = $true)][string]$Godot,
    [Parameter(Mandatory = $true)][string]$CaptureDirectory,
    [Parameter(Mandatory = $true)][string]$Log,
    [Parameter(Mandatory = $true)][string]$RuntimeRoot,
    [Parameter(Mandatory = $true)][string]$CertificateBundle
)
$ErrorActionPreference = 'Stop'
$repository = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$engine = (Resolve-Path -LiteralPath $Godot).Path
if ((& $engine --version) -ne '4.7.2.stable.official.ed1daf0bf') { throw 'Wrong engine build' }
New-Item -ItemType Directory -Force $RuntimeRoot | Out-Null
$runtime = (Resolve-Path -LiteralPath $RuntimeRoot).Path
$oldAppData = $env:APPDATA
$oldLocalAppData = $env:LOCALAPPDATA
$override = Join-Path $repository 'override.cfg'
$createdOverride = $false
try {
    $env:APPDATA = Join-Path $runtime 'roaming'
    $env:LOCALAPPDATA = Join-Path $runtime 'local'
    New-Item -ItemType Directory -Force $env:APPDATA, $env:LOCALAPPDATA | Out-Null
    if (Test-Path -LiteralPath $override) { throw 'Refusing to overwrite override.cfg' }
    $certificate = (Resolve-Path -LiteralPath $CertificateBundle).Path.Replace('\', '/')
    if ($certificate.Contains('"')) { throw 'Invalid certificate path' }
    @"
[network]
tls/certificate_bundle_override="$certificate"
"@ | Set-Content -LiteralPath $override -Encoding utf8
    $createdOverride = $true
    $imagePath = [System.IO.Path]::GetFullPath($CaptureDirectory)
    New-Item -ItemType Directory -Force $imagePath | Out-Null
    $stdout = Join-Path $runtime 'render-stdout.txt'
    $stderr = Join-Path $runtime 'render-stderr.txt'
    $arguments = @('--path', ('"' + $repository + '"'), '--script', 'res://tests/phase1a3_capture.gd', '--rendering-method', 'mobile', '--', ('"' + $imagePath + '"'))
    $process = Start-Process -FilePath $engine -ArgumentList $arguments -WindowStyle Hidden -PassThru -RedirectStandardOutput $stdout -RedirectStandardError $stderr
    if (-not $process.WaitForExit(180000)) { $process.Kill(); throw 'Render capture timed out' }
    $process.WaitForExit()
    $text = (Get-Content -Raw $stdout) + (Get-Content -Raw $stderr -ErrorAction SilentlyContinue)
    $text | Set-Content -LiteralPath $Log -Encoding utf8
    Write-Output $text
    if ($process.ExitCode -ne 0 -or $text -notmatch 'P1A3_INTERACTION failures=0' -or $text -match '(ERROR:|SCRIPT ERROR:|WARNING:|CAPTURE_FAILED)' -or -not (Test-Path -LiteralPath $imagePath)) { throw 'Rendered production scene verification failed' }
} finally {
    $env:APPDATA = $oldAppData
    $env:LOCALAPPDATA = $oldLocalAppData
    if ($createdOverride) { Remove-Item -LiteralPath $override }
}
