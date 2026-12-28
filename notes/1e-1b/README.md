# Village Life and Daily Routines · 1E.1b

**First play** · [Windows guide](PLAY.md). Save the comparison and findings for after your first run.

```bash
godot --path game --rendering-method mobile --resolution 1280x720 res://preview/village_life.tscn
```

Open `game/project.godot` with Godot 4.7.2. Select **res://preview/village_life.tscn** and press **F6**. The benchmark remains the project default. Touch and Discovery still plays separately. Each has its own development checkpoint.

![Opening household work at the island camera](evidence/pics/render-normal/chores.png)

[Uncut two-minute comparison](evidence/comparison.mp4) · [Findings](verification.md) · [Activity tables](activity.md) · [Design decision](rules.md) · [File changes](changes.md) · [Reproduce](reproduce.md) · [Independent audit](Claude_Audit.md)

## Follow a person

On a second run, watch the northwest table. At five seconds Villager 6 has crossed the upper path with a cloth. Villager 13 will use that extra place. Neighbors can speak without reporting anything unusual. On a separate run try Rain at West Ridge and compare who noticed, who heard about it and what they made of it.

| Ordinary work | A local response |
|---|---|
| ![Two pairs and a table](evidence/pics/close/neighbors.png) | ![Water from the pond](evidence/pics/close/carrying.png) |
| ![Meal](evidence/pics/close/meal.png) | ![Working the row end](evidence/pics/close/crop.png) |

These four views use extra zoom. The comparison video keeps the original camera. This is a draft for independent review and owner playtesting. Long saves still have a finite history budget.
