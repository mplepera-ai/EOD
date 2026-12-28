# Touch and Discovery · Play on Windows

Use the [pinned source ZIP](https://github.com/mplepera-ai/EOD/archive/b6a390bb585c551bb358aa936acfbbdf5c87a72f.zip) for [draft #14](https://github.com/mplepera-ai/EOD/pull/14). Sign in to GitHub if prompted. This is a source build for Godot 4.7.2 stable. No Android tools are needed.

1. Extract the ZIP into a fresh folder. Open its **game** folder.
2. For an isolated test, open **project.godot** in a text editor before importing. In the extracted copy only, replace `config/name="Echoes of Divinity Renderer Benchmark"` with a unique name like `config/name="EOD Play 14 First Try"`. Save without adding a .txt extension. This separates development saves from other copies. Otherwise leave F7 and F8 alone.
3. Open Godot, select **Import**, choose **game/project.godot**, and let the import finish.
4. In the FileSystem panel open **res://preview/touch_discovery.tscn**. Press **F6** (Run Current Scene). If you see a benchmark, use the editor’s Stop button and run the scene with F6. The default project launcher still opens the benchmark.
5. Start at 1280×720 or larger if convenient. Give the game window focus.

## Try this before reading the controls

Spend one minute on the island. What needs attention? Find out what one person is doing. Prepare some help, back out, then decide what you want to do. What changed? Where did you hesitate?

<details>
<summary>Controls and a second run</summary>

- Pause at top left. Click a villager, then use **Next** for crowded groups and **More** for longer cards. Click a field to check the soil.
- Choose **Rain**, click a field and read the preview. Try **Cancel** first. Repeat and use **Confirm** to spend reserve. Resume at **1×** if paused.
- Try Grow on a plot, Heal on a marked person, Sign on land or Move on a stone and its destination. Only confirmation commits the action.
- Drag empty ground to pan, scroll to zoom and right-drag to rotate. The compass opens camera controls. **?** has text and motion settings and Replay.
- Try a second run with no intervention. Compare what people do and what you can learn by inspecting them.

</details>

The game uses the same Focus development checkpoint as Sacred Focus. F7 saves and F8 restores when delivered to the game. Use the standalone game window if editor shortcuts intercept them. Long saves can take tens of seconds. The Focus rain test reached its decoded safety limit at tick 4224. This build has no player Resume menu.

Share what you noticed first, any accidental action, what you thought your intervention changed, and whether you wanted to play again. This is a desktop interface trial. [The separate 1D owner play sheet](Owner_Play_1D_3_3a.md) covers the earlier baseline.

[Illustrated guide, best read after the first try](https://github.com/mplepera-ai/EOD/blob/b6a390bb585c551bb358aa936acfbbdf5c87a72f/notes/1e-1/README.md)
