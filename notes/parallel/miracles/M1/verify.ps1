# Run from the repository root. Profiles and evidence are private to this run.
param(
    [Parameter(Mandatory = $true)][string]$Godot,
    [switch]$Film,
    [switch]$Regression
)
$ErrorActionPreference = 'Stop'
$Godot = (Resolve-Path -LiteralPath $Godot).Path
if ((& $Godot --version) -ne '4.7.2.stable.official.ed1daf0bf') { throw 'Wrong engine version' }
$repo = (Resolve-Path -LiteralPath "$PSScriptRoot/../../../..").Path
$game = "$repo/game"
$lab = 'res://prototypes/eod_miracles'
$work = Join-Path ([IO.Path]::GetTempPath()) ("EOD-M1-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Path $work | Out-Null
Write-Host "Disposable profiles and results in $work"
$oldRoaming = $env:APPDATA
$oldLocal = $env:LOCALAPPDATA
$utf8 = New-Object System.Text.UTF8Encoding($false)

function Invoke-MiracleCheck([string]$Name, [string[]]$Options, [string]$Expected, [string]$HomeName = $Name) {
    $env:APPDATA = "$work/$HomeName/roaming"
    $env:LOCALAPPDATA = "$work/$HomeName/local"
    New-Item -ItemType Directory -Force $env:APPDATA, $env:LOCALAPPDATA | Out-Null
    $ErrorActionPreference = 'Continue'
    $output = & $Godot --path $game @Options 2>&1
    $code = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    $lines = @($output | ForEach-Object { $_.ToString() })
    $text = ($lines -join "`n") + "`nexit=$code`n"
    [IO.File]::WriteAllText("$work/$Name.txt",$text,$utf8)
    if ($code -ne 0 -or $text -match 'ERROR:|WARNING:|FAIL[: ]' -or $text -notmatch $Expected) {
        throw "Unexpected $Name result. See $work/$Name.txt"
    }
    Write-Host "$Name exit=$code" ($lines | Select-String -Pattern $Expected | Select-Object -Last 1)
}
try {
    foreach ($name in 'hand','stone','lab','lab-repeat') {
        $script = $name.Split('-')[0]
        Invoke-MiracleCheck $name @('--headless','--script',"$lab/test_$script.gd",'--quit-after','600') 'M1_.*checks=\d+ failures=0'
    }
    if ((Get-FileHash "$work/lab.txt").Hash -ne (Get-FileHash "$work/lab-repeat.txt").Hash) {
        throw 'Fresh-process replay mismatch'
    }
    Write-Host 'Fresh-process traces match'
    if ($Regression) {
        foreach ($name in 'preview/test_miracle','tests/dry_spell','tests/decision_commit','tests/powers','tests/power_input','tests/witnesses') {
            Invoke-MiracleCheck $name.Split('/')[1] @('--headless','--script',"res://$name.gd",'--quit-after','600') 'checks=\d+ failures=0'
        }
        Invoke-MiracleCheck 'village' @('--headless','-s',"$repo/notes/1e-1b/logic.gd") 'LOGIC_OK 258'
        Invoke-MiracleCheck 'book' @('--headless','-s',"$repo/notes/1e-2/logic.gd") 'WHY_OK 127'
        foreach ($tick in '12','24','96') {
            foreach ($mode in 'write','read') {
                Invoke-MiracleCheck "offers-$tick-$mode" @('--headless','-s',"$repo/notes/1e-2/offers.gd",'--',$tick,$mode) "OFFERS_OK $tick $mode" "pair-$tick"
            }
        }
    }
    if ($Film) {
        New-Item -ItemType Directory "$work/frames" | Out-Null
        Invoke-MiracleCheck 'film' @('--rendering-method','mobile','--resolution','1440x810','--script',"$lab/test_lab.gd",'--quit-after','650','--',"$work/frames") 'M1_LAB checks=198 failures=0'
    }
} finally {
    $env:APPDATA = $oldRoaming
    $env:LOCALAPPDATA = $oldLocal
}
