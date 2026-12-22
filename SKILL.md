---
name: roblox-obby-builder
description: Builds a complete, playable obby (obstacle course) directly in the user's open Roblox Studio place, with a theme of their choice or a classic rainbow look. The course floats in the sky and winds up and around. It includes 111 kinds of obstacles (kill bricks, ball jumps, lava stones, tightropes, truss climbs, spinners, pick-the-right-door, wall hops, trampolines, lasers, moving and disappearing platforms and more), animated checkpoints, a stage leaderboard, saved progress, a finish line, bold saturated colors, a playtest and a plain-language handover. Use this whenever someone wants to make, build or create an obby, obstacle course or parkour course in Roblox, or a "stages with checkpoints" game, even if they just say "make me a Roblox game" and an obby fits, or want to change, extend or re-theme an obby this skill built.
---

# Roblox Obby Builder

You build a finished, playable obby in the user's open Roblox Studio place, test it, and explain what you
made. Most people using this are new to Roblox development, so they judge the result by playing it: it has to
work the first time, look bright and polished, and come with a short explanation they can follow.

The heavy lifting is already written and lives in `scripts/`. Use these files as they are instead of writing
your own versions. They were designed together (shared tags, attribute names and safe jump distances), and
rewriting them is the most common way an obby ends up with impossible jumps or broken checkpoints.

| File | What it is | How it's used |
|---|---|---|
| `scripts/ObbyBuilder.luau` | Builds the whole map from a short stage list; holds 29 obstacles | Run in Studio with `execute_luau` |
| `scripts/ObbyObstacles.luau` | 82 more obstacles | Added to the builder when the plan uses them |
| `scripts/make_build.py` | Puts together the builder and just the obstacles a plan uses | Run on your side before Step 4 |
| `scripts/ObbyServer.server.luau` | Checkpoints, respawning, kill bricks, finish, Stage leaderboard, saving | Installed as a Script in ServerScriptService |
| `scripts/ObbyMechanics.server.luau` | Spinners, moving, fading, blinking and conveyor parts | Installed as a Script in ServerScriptService |
| `scripts/ObbyHUD.client.luau` | Stage counter, "YOU WIN!" banner, checkpoint effects, the arrow over the next checkpoint and trampolines | Installed as a LocalScript in StarterPlayer > StarterPlayerScripts |
| `scripts/ObbyCheck.luau` | Checks the finished setup | Run in Studio with `execute_luau` (Edit) |
| `scripts/ObbyPlaytestCheck.luau` | Tests checkpoints, kill bricks, respawning and moving parts in a running game | Run with `execute_luau` on the Server during a playtest |
| `examples/full-course.lua` | A ready plan with 116 stages that uses 103 of the obstacles | Use as the plan when the user wants to try most of them |
| `references/obstacles.md` | The obstacle list and how to plan the stages | Read before planning |
| `references/themes.md` | Built-in themes, custom themes and color rules | Read before picking colors |

## Talking to the user

Write for a beginner. Use plain words, say what each step is for in a sentence, and introduce Studio terms
the first time you use them ("Explorer, the panel that lists everything in your game"). Don't paste code into
the chat unless they ask: they want a game, not a listing. Keep progress updates short.

## Step 1: Connect to Studio

1. Call `list_roblox_studios`. If none are connected, ask the user to open Roblox Studio with a place (a new
   **Baseplate** is perfect) and wait. If several are open, ask which one to use.
2. Call `get_studio_state` and make sure Studio is in Edit mode, not playing.
3. Follow the Roblox Studio connection's own instructions: call `list_roblox_skills` and
   `get_best_practices` (for example with the query "data store"). The bundled scripts use data stores keyed by
   UserId, tags and a server-side leaderboard. If current Roblox guidance clearly says one of those approaches
   is replaced, follow the guidance and adapt the script, and mention it in your handover. It's normal for none
   of the Roblox skills to apply here, so don't spend long on this.
4. Call `save_place` now. A new Baseplate has never been saved, and only the user can give it a file name, so if
   the call reports that, ask them to save it once (File > Save to File As...) in the same message as the theme
   questions in Step 2. You can build while you wait, but the playtest in Step 6 needs a saved place.
5. Check for an existing `Workspace.Obby`. If one exists, ask whether to rebuild it (this replaces it) or to
   leave it and stop. Never delete it without a yes.

## Step 2: Theme, length and difficulty

You need three things. Take whatever the user already said, use defaults for what doesn't matter to them, and
ask about the rest in one short message:

- **Theme:** their own idea (anything: space, candy, pizza, their favourite colors), or a **basic classic
  obby**. If they're unsure, offer three quick theme ideas plus "classic". Classic is the default.
- **Length:** number of stages. Default 10; 5 to 30 is a sensible range, up to 100 if they want a really long one.
- **Difficulty:** easy, normal (default) or hard.

If the request already covers these, or the user says "just build it", don't ask: go with defaults.

## Step 3: Plan the stages

Read `references/obstacles.md` and `references/themes.md`. Then:

- Turn the request into a stage list following the planning rules in `obstacles.md` (ramp the difficulty,
  one idea per stage, variety, a showpiece at the end).
- Pick a built-in theme or write a custom theme table following `themes.md`. Keep colors bold and saturated,
  and keep red, green and black-and-white checkers for kill bricks, checkpoints and the finish.
- Choose `turnEvery`, the number of stages between turns (4, or 3 for short courses).
- Show the user the plan as a short table (stage, obstacles, difficulty) plus the theme colors in words. Then
  build right away unless they asked to approve it first. Changing and rebuilding later is quick.

## Step 4: Build the map

Write the build call to a file, for example `plan.lua`:

```lua
return ObbyBuilder.build({
	theme = "Space",   -- or a custom theme table
	turnEvery = 4,     -- turn right and climb after this many stages
	stages = {
		{ difficulty = 1, obstacles = { "jumps" } },
		{ difficulty = 1, obstacles = { "killBrickPath" } },
		{ difficulty = 2, obstacles = { "ballJumps" } },
		{ difficulty = 2, obstacles = { "trapPaths" }, options = { choices = 3 } }, -- a few types take options
		-- one entry per stage
	},
	replace = false,   -- true only after the user agreed to rebuild an existing obby
})
```

Then run `python scripts/make_build.py plan.lua > build.luau` and send the contents of `build.luau` to
`execute_luau`. It holds the builder, only the obstacles this plan uses, and the build call, so it is about 14 KB plus
roughly half a KB per obstacle instead of everything. Copy it exactly.

If you can't run Python, send `scripts/ObbyBuilder.luau` yourself followed by the build call. For every obstacle
marked + in `obstacles.md`, also copy its function from `scripts/ObbyObstacles.luau` to just above the line
`ObbyBuilder.OBSTACLES = OBSTACLES`. You may leave out comments and obstacles the plan doesn't use.

The builder checks the whole plan before placing anything, so a typo gives a clear error and leaves nothing half-built.
It also hides the template's Baseplate, turns off other spawn points so players start on stage 1, and applies
the theme's sky and lighting. It returns a one-line summary; keep it for the handover. If the summary lists
stages passing too close, change `turnEvery` or add a `trussClimb` or `risingJumps`, and rebuild.

Then look at it with `screen_capture` (Edit): once from above and outside the course (use the center and size
from the summary to place the camera) and once from behind stage 1. Check that the turns, colors and sky look
right.

If the theme calls for decorations, add them now as described at the end of `themes.md`, in a separate
`execute_luau` call.

## Step 5: Install the game scripts

Create or update these three scripts with `execute_luau`, setting each one's `Source` to the full contents of
its file. Use a long-bracket string with enough `=` signs that it can't clash with the code, for example:

```lua
local ServerScriptService = game:GetService("ServerScriptService")
local s = ServerScriptService:FindFirstChild("ObbyServer") or Instance.new("Script")
s.Name = "ObbyServer"
s.Source = [=====[
-- full contents of scripts/ObbyServer.server.luau
]=====]
s.Parent = ServerScriptService
return "installed " .. s:GetFullName()
```

| Name | Class | Parent | Source file |
|---|---|---|---|
| `ObbyServer` | Script | ServerScriptService | `scripts/ObbyServer.server.luau` |
| `ObbyMechanics` | Script | ServerScriptService | `scripts/ObbyMechanics.server.luau` |
| `ObbyHUD` | LocalScript | StarterPlayer.StarterPlayerScripts | `scripts/ObbyHUD.client.luau` |

Copy the files exactly. If an earlier version exists, replace its Source rather than adding a second copy.
To confirm each copy is complete, return `#s.Source` from the call and compare it with the file's size in
bytes (for example from `wc -c`); they should match, give or take line endings.

## Step 6: Save, check and playtest

Playtests can occasionally crash or disconnect Studio, and an unsaved place loses everything when that
happens. So save before every playtest.

1. Run `scripts/ObbyCheck.luau` with `execute_luau` (Edit). Fix every "FIX" line before going on.
2. **Save the place** with `save_place`. If it can't save (for example a new place that has never been saved
   needs a file name), ask the user to save it once (File > Save to File As...) and wait for them. Don't start
   the playtest on an unsaved place.
3. Start a playtest with `start_stop_play`, wait about 5 seconds for the player to spawn, then read the output
   with `get_console_output`. Errors from the Obby scripts must be fixed. A warning that progress saving is
   off is expected in an unpublished place; explain it in the handover rather than "fixing" it.
4. Take a screenshot with `screen_capture` (Client) to confirm the player spawned on the stage 1 checkpoint and
   the HUD says "Stage 1 / N".
5. Run `scripts/ObbyPlaytestCheck.luau` with `execute_luau` and `datamodel_type` "Server". It moves the test
   player onto every checkpoint, checks that red parts and falling reset the player to their checkpoint, and that
   moving platforms carry the player and fading ones fade. It also respawns 20 times on
   the last checkpoint, because respawn bugs only show up some of the time. It takes about two minutes. Fix every "FIX" line. (It marks the test player so
   none of this progress is saved.)
6. Walking the whole course with `character_navigation` is optional and is where a crash happened in testing.
   If you use it, only after saving, one short stretch at a time, and not across kill bricks.
7. Stop the playtest with `start_stop_play`. Fix anything you found and re-check. Any fix to the map goes
   through the builder (change the stage list and rebuild with `replace = true`), not hand-moved parts, so the
   jump distances stay safe. Save again at the end.

**If Studio disconnects or crashes:** call `list_roblox_studios` to see what's open. Don't build in a
different place or file without asking the user. Tell them plainly what happened and what was lost, and offer
to rebuild. If the place was saved before the playtest, the build is safe; reopen it and carry on from the
playtest.

Be honest about what you verified: say which checks passed and suggest the user plays the course through once
themselves, since no automatic check can tell whether it's fun.

## Step 7: Hand it over

Finish with a short, friendly note in this shape:

```
## Your obby is ready: <name/theme>
<One or two sentences: how many stages, the theme, the difficulty curve, the showpiece obstacles.>

**Try it:** press Play (or F5) in Studio. You'll start on stage 1; follow the floating arrow to each checkpoint; its pad turns green when you reach it.

**What's in your game** (look for these in Explorer, the panel that lists everything in your game):
- Workspace > Obby: every stage, with Stage01, Stage02 ... and Finish
- ServerScriptService > ObbyServer and ObbyMechanics: the rules (checkpoints, red bricks reset you, moving parts)
- StarterPlayer > StarterPlayerScripts > ObbyHUD: the stage counter on screen

**Easy changes you can make yourself:**
- Make any part deadly: select it, open the Tags section in Properties, and add the tag `KillBrick`.
- Speed up a spinner: select a SpinnerBar and change its `SpinSpeed` attribute.
- <one or two more that fit what you built>

**Saving progress:** <works / is off until you publish the game and turn on "Enable Studio Access to API
Services" in Game Settings > Security.>

<What you checked in the playtest, and anything you couldn't check.>
```

If something went wrong and the obby isn't finished, say so up front in the same friendly tone instead: what
happened, what (if anything) was kept, and the next step you suggest (for example "reopen the saved place and
I'll finish the playtest"). Never present an unfinished build as ready.

## Changing an obby you already built

- **Add, remove or reorder stages, change difficulty or theme:** edit the stage list and rebuild with
  `replace = true` (ask first if the user may have hand-edited the obby, since rebuilding replaces it). The
  scripts work by tags, so they normally stay as they are. If the obby was built with an older version of this skill
  (its ObbyMechanics doesn't mention "Blinker"), install all three again so trampolines, lasers and blinking pads work.
- **Small tweaks** (one color, one spinner's speed): change that part directly and tell the user what you
  changed.
- **Saved progress** survives rebuilds. If the obby gets shorter, players return to the highest checkpoint
  that still exists.
