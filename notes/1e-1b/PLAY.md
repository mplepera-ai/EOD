# Village Life · Windows blind play

Use the standard **Godot 4.7.2 stable** Windows editor. Extract the ZIP first. Start the editor from PowerShell in the folder containing `game`. Replace the executable path below. Use a standard non-portable editor, without a self-contained marker. This directs the editor and game to a separate temporary user area for this play session. Keep this editor open for checkpoint tests.

```powershell
$godot = "C:\Godot\Godot_v4.7.2-stable_win64.exe"
$play = Join-Path $env:TEMP ("EOD-" + [guid]::NewGuid())
$env:APPDATA = Join-Path $play "Roaming"
$env:LOCALAPPDATA = Join-Path $play "Local"
New-Item -ItemType Directory -Path $env:APPDATA,$env:LOCALAPPDATA | Out-Null
& $godot --editor --path (Resolve-Path .\game).Path
```

1. Wait for the import to finish. Open **res://preview/village_life.tscn** in FileSystem. Press **F6** to play the current scene. F5 opens the benchmark.
2. Leave the controls alone for two minutes at 1×. Choose one person to follow with your eyes. Jot down what you notice before reading the rest of this guide.
3. Play freely. Try one intervention and watch for another two minutes.

### Tell us about that first run

- What did you see people doing before you touched the island?
- Which person did you follow? How did you recognize them again?
- What changed after you intervened? What is your best guess about why?
- When did the island seem hardest to read or least interesting?

### Controls for a second run

Click a person or plot. **Next** cycles nearby targets and **More** pages through text. Drag clear ground to pan, use the mouse wheel to zoom and right drag to turn. The compass has camera buttons. Pause, 1× and 4× are at top left. Choose a power, aim, then Confirm or Cancel. The question mark opens help, text size, reduced motion and Replay. Replay requires confirmation.

F7 saves and F8 restores the development checkpoint, both paused. Wait for completion. The Village Life slot is separate from Touch and Discovery. There is no auto-resume. Use short sessions for save tests. A long history can outgrow the safety limit after about half an hour. On refusal the earlier checkpoint stays in place. Close the editor and this PowerShell window when finished.
