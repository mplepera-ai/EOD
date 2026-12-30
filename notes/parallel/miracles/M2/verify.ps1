# Windows PowerShell. Run with -Play for the grove only, -Film for Mobile evidence.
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
$grove = 'res://prototypes/eod_miracles/grove'
$work = Join-Path ([IO.Path]::GetTempPath()) ("EOD-M2-" + [Guid]::NewGuid())
$oldApp = $env:APPDATA
$oldLocal = $env:LOCALAPPDATA
$utf8 = New-Object System.Text.UTF8Encoding($false)
Write-Host "Temporary verification directory $work"

function New-GroveProfile([string]$Label) {
    $env:APPDATA = "$work/$Label/roaming"
    $env:LOCALAPPDATA = "$work/$Label/local"
    New-Item -ItemType Directory -Force -Path $env:APPDATA,$env:LOCALAPPDATA | Out-Null
}
function Invoke-GroveTrial([string]$Name,[string]$Driver,[string[]]$Inputs,[string]$Expected,[string]$Resolution = '') {
    New-GroveProfile $Name
    $options = @('--headless')
    if ($Resolution) { $options = @('--rendering-method','mobile','--resolution',$Resolution) }
    $options += @('--path',$game,'--script',"$grove/test_$Driver.gd",'--quit-after','650')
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
        New-GroveProfile 'play'
        & $Godot --path $game --rendering-method mobile --resolution 1440x810 "$grove/grove.tscn"
        if ($LASTEXITCODE) { throw "Scene exited $LASTEXITCODE" }
        return
    }
    Invoke-GroveTrial 'model' 'grove' @($work) 'M2_GROVE checks=712 failures=0'
    foreach ($pass in 'a','b') {
        Invoke-GroveTrial "write-$pass" 'replay' @('write',"$work/tape-$pass") 'M2_REPLAY write checks=251 failures=0'
        Invoke-GroveTrial "read-$pass" 'replay' @('read',"$work/tape-$pass") 'M2_REPLAY read checks=5410 failures=0'
        Invoke-GroveTrial "scene-$pass" 'season' @() 'M2_SEASON checks=190 failures=0'
    }
    foreach ($file in 'tape-?/grove.tape','write-?.txt','read-?.txt','scene-?.txt') {
        $left = Get-FileHash -LiteralPath "$work/$($file.Replace('?','a'))"
        $right = Get-FileHash -LiteralPath "$work/$($file.Replace('?','b'))"
        if ($left.Hash -ne $right.Hash) { throw "Fresh runs differ for $file" }
        Write-Host "MATCH $file $($left.Hash)"
    }
    if ($Film) {
        New-Item -ItemType Directory -Path "$work/small","$work/frames" | Out-Null
        Invoke-GroveTrial 'small' 'season' @('stills',"$work/small") 'M2_SEASON checks=20 failures=0' '960x540'
        Invoke-GroveTrial 'film' 'season' @('film',"$work/frames") 'M2_SEASON checks=383 failures=0' '1440x810'
    }
} finally {
    $env:APPDATA = $oldApp
    $env:LOCALAPPDATA = $oldLocal
}
