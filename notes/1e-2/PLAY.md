# Why Villagers Act and Believe · Windows playtest

## Start a separate play session

Extract the project ZIP. Use the official Godot 4.7.2 stable standard Windows editor. Start a non-portable editor from PowerShell in the folder containing `game`. Change only the executable path to match your installation. This uses a temporary profile so a development checkpoint cannot overwrite your usual slot.

```powershell
$godot = "C:\Godot\Godot_v4.7.2-stable_win64.exe"
$play = Join-Path $env:TEMP ("EOD-" + [guid]::NewGuid())
$env:APPDATA = Join-Path $play "Roaming"
$env:LOCALAPPDATA = Join-Path $play "Local"
New-Item -ItemType Directory -Path $env:APPDATA,$env:LOCALAPPDATA | Out-Null
& $godot --editor --path (Resolve-Path .\game).Path
```

Open **res://preview/village_life.tscn**. Press **F6** to play this scene. F5 launches the separate renderer benchmark. Keep this editor open for checkpoint comparisons.

## First play · give the player only this section and setup

Watch the first five minutes at 1× without intervening. Try tapping someone who catches your eye. Use the top left buttons to pause, play at normal speed or speed up. Try rain on a field when you like. Use the compass to adjust the view. You can restart from **? → Replay → Restart now?**.

After play, ask the following questions without suggesting any names or answers. Record the person's words before offering the guided route.

1. Who stood out to you? What were they doing, and why?
2. Did anyone benefit from a neighbor's work? How did you find out?
3. How did someone come to believe something? What evidence did that person have? What stayed uncertain?
4. Were any trips rushed or departures unusually synchronized? Did visits feel different from one another?
5. Did you lose your place or mistake someone else's experience for theirs?

**Unbriefed responses are pending.** Keep the answers separate from the test route and developer notes. Note the build, screen size, comfort settings and any confusing taps.

---

## Guided route · spoilers

1. Restart. Pause during the first few seconds. Find **Alder** at the northwest home or its table. Click or tap a person. The ring marks your selection. **Next** cycles through a crowded group. **Why?** holds the original choice as time passes. **More** and **First** move through long pages. The close button leaves the notebook.
2. The first job is the only task offered to Alder. Alder’s hunger reads low. The record shows no meal offer and gives no reason for the allocation. Watch a place appear at about 7 seconds. Check the same page again after 20 seconds. **View Holly** opens the diner's own decision. **Back** or Escape returns. **Older** can recover prior decisions if the first one has already passed.
3. For the exact rain fixture, restart and pause with **46 s left** in the dry spell. Select **Rain**, tap West Ridge in the northwest and confirm. Resume at 1×. Around **10 s left**, look at Alder's **Beliefs → Memory**. Compare the report with **View Briar**. Back up and try **Levels**. Look for Dara's two memories using **Older** and **Newer**. Compare Elm's evidence. These examples depend on the timing and place of the cast.
4. On the same Rain route, try Holly’s latest memory and move back to the rain. Which observation prompted uncertainty? At 96 seconds (30 seconds after the drought), look for Fern’s **Why?** page. Conversation and prayer were both available. These scores describe the person’s actions. The household did not record the reason someone received a seat.
5. If a cairn appears, tap the stones. **Builders → Next** changes participant. Open the named builder's decision, then their memory. The public page only records participation. If someone is hard to reach, close the panel, zoom out with the compass controls and try again.
6. On a separate quiet restart, follow Juniper from 24 seconds. Compare pickup at 28, watering at 34 and the return. Try Rain on West Ridge at 25 or 29 on separate restarts. A load can be released or returned without watering anyone's crops.
7. The question mark also offers larger text and reduced motion. On narrow screens a shorter **View** can replace a name on the button. Read the account for the other person's name.

Reading leaves the clock under your control. Use Pause to take your time. F7 and F8 are development save and restore in the isolated profile. Wait for the completion notice. Restoring clears your notebook history. With no intervention the first refused save was at 35 min 24 s. With one West Ridge Rain at 20 s it was at 34 min 24 s. These examples depend on the recorded history. Other inputs can reach the decoded size limit earlier. At 4× these windows can be under nine minutes of real time. Keep playtests short. This is a Godot project for review.
