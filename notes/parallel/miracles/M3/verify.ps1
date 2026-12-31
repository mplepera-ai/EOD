# Windows PowerShell. Run with -Play for the storm only, -Film for Mobile evidence.
param(
    [Parameter(Mandatory=$true)][string]$Godot,
    [switch]$Play,
    [switch]$Film
)
$ErrorActionPreference = 'Stop'
$Godot = (Resolve-Path -LiteralPath $Godot).Path
if ((& $Godot --version) -ne '4.7.2.stable.official.ed1daf0bf') { throw 'Wrong engine build' }
$repo = (Resolve-Path -LiteralPath "$PSScriptRoot/../../../..").Path
$game = "$repo/game"
$storm = 'res://prototypes/eod_miracles/storm'
$work = Join-Path ([IO.Path]::GetTempPath()) ("EOD-M3-" + [Guid]::NewGuid())
$oldApp = $env:APPDATA
$oldLocal = $env:LOCALAPPDATA
$utf8 = New-Object System.Text.UTF8Encoding($false)
Write-Host "Temporary verification directory $work"

function New-StormProfile([string]$Label) {
    $env:APPDATA = "$work/$Label/roaming"
    $env:LOCALAPPDATA = "$work/$Label/local"
    New-Item -ItemType Directory -Force -Path $env:APPDATA,$env:LOCALAPPDATA | Out-Null
}
function Invoke-StormTrial([string]$Name,[string]$Driver,[string[]]$Inputs,[string]$Expected,[string]$Resolution = '') {
    New-StormProfile $Name
    $options = @('--headless')
    if ($Resolution) { $options = @('--rendering-method','mobile','--resolution',$Resolution) }
    $options += @('--path',$game,'--script',"$storm/test_$Driver.gd",'--quit-after','650')
    if ($Inputs.Count) { $options += @('--') + $Inputs }
    $ErrorActionPreference = 'Continue'
    $lines = & $Godot @options 2>&1
    $code = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    $text = ($lines -join "`n") + "`nexit=$code`n"
    [IO.File]::WriteAllText("$work/$Name.txt",$text,$utf8)
    if ($code -or $text -match 'ERROR:|WARNING:|FAIL[: ]' -or $text -notmatch $Expected) {
        throw "Unexpected result. Inspect $work/$Name.txt"
    }
    Write-Host "$Name exit=$code" ($lines | Select-String $Expected | Select-Object -Last 1)
}
try {
    if ($Play) {
        New-StormProfile 'play'
        & $Godot --path $game --rendering-method mobile --resolution 1440x810 "$storm/storm.tscn"
        if ($LASTEXITCODE) { throw "Scene exited $LASTEXITCODE" }
        return
    }
    Invoke-StormTrial 'model' 'storm' @() 'M3_STORM checks=5000 failures=0'
    foreach ($pass in 'a','b') {
        New-Item -ItemType Directory -Path "$work/export-$pass" | Out-Null
        Invoke-StormTrial "routes-$pass" 'routes' @("$work/export-$pass") 'M3_ROUTES checks=4044 failures=0'
        Invoke-StormTrial "scene-$pass" 'weather' @() 'M3_WEATHER checks=696 failures=0'
    }
    foreach ($file in 'export-?/routes.csv','export-?/trace.json','export-?/exposure.json','routes-?.txt','scene-?.txt') {
        $left = Get-FileHash -LiteralPath "$work/$($file.Replace('?','a'))"
        $right = Get-FileHash -LiteralPath "$work/$($file.Replace('?','b'))"
        if ($left.Hash -ne $right.Hash) { throw "Fresh runs differ for $file" }
        Write-Host "MATCH $file $($left.Hash)"
    }
    & "$PSScriptRoot/check-exports.ps1" "$work/export-a"
    if ($Film) {
        New-Item -ItemType Directory -Path "$work/small","$work/frames" | Out-Null
        Invoke-StormTrial 'small' 'weather' @('stills',"$work/small") 'M3_WEATHER checks=24 failures=0' '960x540'
        Invoke-StormTrial 'film' 'weather' @('film',"$work/frames") 'M3_WEATHER checks=355 failures=0' '1440x810'
    }
} finally {
    $env:APPDATA = $oldApp
    $env:LOCALAPPDATA = $oldLocal
}
