# Village Life · desktop owner playtest

Use a fresh copy of the project and official Godot 4.7.2 stable. In Windows PowerShell, from the folder containing `game`, launch a non-portable editor with isolated application data. Adjust the executable location.

```powershell
$play = Join-Path $env:TEMP ("EOD-" + [guid]::NewGuid())
$env:APPDATA = Join-Path $play "Roaming"
$env:LOCALAPPDATA = Join-Path $play "Local"
New-Item -ItemType Directory -Path $env:APPDATA,$env:LOCALAPPDATA | Out-Null
& "C:\Godot\Godot_v4.7.2-stable_win64.exe" --editor --path (Resolve-Path .\game).Path
```

Open **res://preview/village_life.tscn** and press **F6**. F5 starts the separate benchmark. Use the top left controls to pause or resume at 1×. Tap a person, use **Next** for a group and **More** for a long card. **?** offers larger text and replay.

**Try it first without hints.** Pick someone, read their card, follow a link and return. What do you know about their needs and their assignment? What are you guessing? Record any surprises in your own words before following the examples below.

## Guided checks · spoilers

1. Restart and pause in the first few seconds. Find **Alder** by the northwest home. Open **Why?**. Only setting a place was offered. Hunger was low. Keep the reason open and resume. Watch for the place at 7 seconds and Holly using it at 20. Pause, follow **View Holly** and go **Back**. Who actually ate?
2. Restart with no powers. Pause with **42 s left** in the dry spell (24 seconds elapsed). Before reading anyone else, find **Juniper** near the northwest field. Read every page. Visit **Why? → Back** and **Beliefs → Back**. The first card should already say Juniper saw wilting crops at West Ridge. Check that the same observation stays on the card while paused.
3. Still paused, find **Sage** in the northeast. Read **Why?**. No task was offered. Does the page leave the reason open? Try larger text and check for anything you cannot reach.

For a report, include the build, display size, text setting, villager, time left and exact taps. A screenshot before and after Back helps. Human comprehension, Windows behavior and device testing remain open.
