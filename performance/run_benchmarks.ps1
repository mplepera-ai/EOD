param(
    [Parameter(Mandatory=$true)][string]$Godot,
    [Parameter(Mandatory=$true)][string]$OutputDirectory,
    [Parameter(Mandatory=$true)][string]$RuntimeRoot,
    [Parameter(Mandatory=$true)][string]$CertificateBundle,
    [string[]]$Profiles = @('A','B','C','D'),
    [switch]$Smoke
)
$ErrorActionPreference = 'Stop'
$repository = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$engine = (Resolve-Path -LiteralPath $Godot).Path
if ((& $engine --version) -ne '4.7.2.stable.official.ed1daf0bf') { throw 'Wrong Godot build' }
New-Item -ItemType Directory -Force $OutputDirectory,$RuntimeRoot | Out-Null
$outputPath = (Resolve-Path -LiteralPath $OutputDirectory).Path
$runtimePath = (Resolve-Path -LiteralPath $RuntimeRoot).Path
$priorRoaming = $env:APPDATA
$priorLocal = $env:LOCALAPPDATA
$override = Join-Path $repository 'override.cfg'
$created = $false
try {
    $env:APPDATA = Join-Path $runtimePath 'roaming'
    $env:LOCALAPPDATA = Join-Path $runtimePath 'local'
    New-Item -ItemType Directory -Force $env:APPDATA,$env:LOCALAPPDATA | Out-Null
    if (Test-Path -LiteralPath $override) { throw 'Refusing to overwrite override.cfg' }
    $certificate = (Resolve-Path -LiteralPath $CertificateBundle).Path.Replace('\','/')
    if ($certificate.Contains('"')) { throw 'Invalid certificate path' }
    "[network]`ntls/certificate_bundle_override=`"$certificate`"" | Set-Content -LiteralPath $override -Encoding utf8
    $created = $true
    $durations = @{A=60;B=180;C=600;D=60}
    foreach ($profile in $Profiles) {
        if (-not $durations.ContainsKey($profile)) { throw 'Unknown profile' }
        $stdout = Join-Path $outputPath "$profile-stdout.txt"
        $stderr = Join-Path $outputPath "$profile-stderr.txt"
        $arguments = @('--path', ('"'+$repository+'"'), 'res://performance/benchmark.tscn', '--rendering-method','mobile','--','--profile',$profile,'--output',('"'+$outputPath+'"'))
        if ($Smoke) { $arguments += '--smoke' }
        $start = [DateTime]::UtcNow
		$arguments += @('--launch-unix-ms', [string][DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds())
        $process = Start-Process -FilePath $engine -ArgumentList $arguments -WindowStyle Hidden -PassThru -RedirectStandardOutput $stdout -RedirectStandardError $stderr
        $telemetry = [System.Collections.Generic.List[object]]::new()
        $limit = if ($Smoke) { 30 } else { $durations[$profile] + 90 }
        while (-not $process.WaitForExit(5000)) {
            $seconds = ([DateTime]::UtcNow - $start).TotalSeconds
            if ($seconds -gt $limit) { $process.Kill(); throw "Profile $profile timed out" }
            $process.Refresh()
            if ($telemetry.Count -lt 150) { $telemetry.Add(@{seconds=$seconds;working_set_bytes=$process.WorkingSet64;private_bytes=$process.PrivateMemorySize64}) }
        }
        $process.WaitForExit()
        $telemetry | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $outputPath "$profile-process-memory.json") -Encoding utf8
        $text = (Get-Content -Raw $stdout) + (Get-Content -Raw $stderr -ErrorAction SilentlyContinue)
        Write-Output $text
        if ($process.ExitCode -ne 0 -or $text -notmatch "BENCH_COMPLETE profile=$profile" -or $text -match '(ERROR:|SCRIPT ERROR:|WARNING:)') { throw "Profile $profile failed" }
        $result = Get-Content -Raw (Join-Path $outputPath "$profile.json") | ConvertFrom-Json
        if (-not $Smoke -and $result.elapsed_seconds -lt $durations[$profile]) { throw 'Profile too short' }
        if ($result.frame_ms.dropped -ne 0 -or $result.authoritative_population -ne 40 -or $result.hardware.rendering_method -ne 'mobile' -or -not $result.control_without_spike_snapshot_equal) { throw 'Benchmark integrity failure' }
    }
} finally {
    $env:APPDATA = $priorRoaming
    $env:LOCALAPPDATA = $priorLocal
    if ($created) { Remove-Item -LiteralPath $override }
}
