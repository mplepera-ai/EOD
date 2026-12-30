# Independent check of the three files exported by test_routes.gd.
param([string]$Directory = $PSScriptRoot)
$ErrorActionPreference = 'Stop'
$traces = Get-Content -LiteralPath "$Directory/trace.json" -Raw | ConvertFrom-Json
$samples = Get-Content -LiteralPath "$Directory/exposure.json" -Raw | ConvertFrom-Json
$rows = @(Import-Csv -LiteralPath "$Directory/routes.csv")
if ($rows.Count -ne 204) { throw 'Expected twelve complete trials' }
$expect = @{
    dry = @(54,3,4); wet = @(0,0,5); crosswind = @(51,3,3); no_fuel = @(0,0,5)
    rain_after = @(1,0,2); failed_cast = @(0,0,5); lightning = @(54,3,3)
    suppression = @(1,0,3); damp = @(33,3,4); damp_bolt = @(33,3,3)
    edge = @(3,0,4); quiet = @(0,0,5)
}
$seen = 0
$total = 0
foreach ($route in ($expect.Keys | Sort-Object)) {
    $run = $traces.$route
    $trial = @($rows | Where-Object { $_.route -eq $route })
    if ($trial.Count -ne 17 -or $run.tick_sha256.Count -ne 17) { throw "$route incomplete" }
    $used = 0
    $power = 5
    $lastID = 0
    for ($t = 0; $t -le 16; $t++) {
        $row = $trial[$t]
        if ($t) { $used += [int]$trial[$t-1].lit }
        foreach ($cmd in $run.commands) {
            if ($cmd.tick -ne $t) { continue }
            $key = [string]$cmd.id
            $receipt = $run.receipts.$key
            if ($receipt.before -ne $power -or $cmd.id -le $lastID -or $receipt.quote.id -ne $cmd.id) {
                throw "$route at $t, mismatched receipt"
            }
            $lastID = $cmd.id
            $power -= $cmd.cost
            if ($receipt.after -ne $power -or $power -lt 0) { throw "$route at $t, wrong balance" }
        }
        if ([int]$row.tick -ne $t -or [int]$row.spent_fuel -ne $used -or [int]$row.reserve -ne $power) {
            throw "$route at $t, accounting divergence"
        }
    }
    $final = $trial[-1]
    if ($used -ne $expect[$route][0] -or [int]$final.cottage_heat -ne $expect[$route][1] -or
        $power -ne $expect[$route][2] -or [int]$final.lit -ne 0 -or
        $run.events.Count -ne [int]$final.events -or $run.rolls.Count -ne [int]$final.draws -or
        $run.commands.Count -ne [int]$final.accepted -or
        @($run.receipts.PSObject.Properties).Count -ne $run.commands.Count) { throw "$route final mismatch" }
    $id = 0
    $tick = 0
    foreach ($event in $run.events) {
        $id++
        if ($event.id -ne $id -or $event.parent -ge $id -or $event.wind_event -ge $id -or
            $event.view.tick -lt $tick -or $event.cell -notin (0..44) -or
            $event.view.x_cm -ne 50+100*($event.cell%9) -or
            $event.view.z_cm -ne 50+100*[math]::Floor($event.cell/9)) { throw "$route event $id" }
        $tick = $event.view.tick
    }
    foreach ($item in $samples.$route) {
        $total++
        $v = $item.graphics
        $d = [math]::Abs(550-$v.x_cm)+[math]::Abs(350-$v.z_cm)
        $quality = [math]::Max(0,8000-20*$d)
        if ($item.outdoors.quality_bps -ne $quality -or
            $item.indoors.quality_bps -or $item.distant.quality_bps -or
            @($item.indoors.perceived_facts.PSObject.Properties).Count -or
            @($item.distant.perceived_facts.PSObject.Properties).Count) { throw "$route sight mismatch" }
        $facts = $item.outdoors.perceived_facts
        if ($quality) {
            $seen++
            if (@($facts.PSObject.Properties).Count -ne 4 -or $facts.stage -ne $v.stage -or
                $facts.x_cm -ne $v.x_cm -or $facts.z_cm -ne $v.z_cm -or
                $facts.intensity_pct -ne $v.intensity_pct) { throw "$route fact mismatch" }
        } elseif (@($facts.PSObject.Properties).Count) { throw "$route beyond horizon" }
    }
    "$route ticks=17 fuel=$used heat=$($final.cottage_heat) reserve=$power events=$id draws=$($final.draws)"
}
foreach ($pair in @('dry lightning','damp damp_bolt')) {
    $a,$b = $pair.Split(' ')
    if ($traces.$a.rng -ne $traces.$b.rng -or
        (ConvertTo-Json $traces.$a.rolls -Compress) -ne (ConvertTo-Json $traces.$b.rolls -Compress)) {
        throw "$pair ignition/spread stream mismatch"
    }
}
"PASS 204 boundaries, paired ignition streams, $total G/V samples, $seen visible outdoors, 0 indoors or distant"
