# Obstacles and stage planning

Contents: what makes it feel like a classic obby, the obstacle list, planning the stages, example plans,
adding a new obstacle.

## What makes it feel like a classic obby

- **One clear idea per stage.** A stage is a single obstacle that takes 5 to 10 seconds, then a checkpoint.
  Players get a new idea and a small win every few seconds, and a mistake never costs much.
- **It floats in open sky and winds upward.** Every few stages the course turns right and climbs, so players
  slowly go up and around and can look down on the stages they've beaten. The builder does this for you.
- **Touching red or falling resets you at once.** There is no health bar and no partial damage.
- **Open on all sides.** Never box the course in with walls or ceilings. Single walls to go around are fine.
- **Walls too tall to climb.** Characters pull themselves up onto edges, so they can get on top of anything up to
  about 11 studs high. The builder makes its walls 16 studs tall; do the same for any wall you add yourself.
- **Clean, smooth, bright blocks.** No studs or busy textures. Each stage has one strong color and a lighter
  tone of it, so it stands apart from its neighbours.

## The obstacle list

Use the exact names in the build spec. Every obstacle takes a difficulty: 1 (easy), 2 (medium) or 3 (hard).
Harder means smaller platforms, bigger gaps, thinner beams and faster movement, always within what a default
character can do.

There are 103, in groups by what they feel like. The ones marked + live in `scripts/ObbyObstacles.luau`, the rest
in `scripts/ObbyBuilder.luau`; `scripts/make_build.py` finds them in either file.

### Platforms to jump across (34)

| Name | What the player does | Good from |
|---|---|---|
| `jumps` | Hops across floating platforms in a slight zigzag | Start |
| `ballJumps` | Hops across the tops of big balls | Start |
| `logHops` | Hops over a row of big round logs | Start |
| `hollowFrames` | Crosses square frames with holes in the middle | Start |
| `stripedSlabs` | Jumps slab to slab, each with a red strip | Start |
| `lilyPads` + | Hops across round pads, big and small | Start |
| `crossPads` + | Jumps across plus-shaped platforms | Start |
| `flowerPads` + | Hops from flower to flower | Start |
| `heartPads` + | Hops across heart-shaped platforms | Start |
| `pillPads` + | Hops rounded pads that point across, then along | Start |
| `checkerJumps` + | Jumps a checkerboard pattern with one tile, then two | Start |
| `tetrisPath` + | Jumps between block shapes like falling puzzle pieces | Start |
| `mushroomHops` + | Hops across mushroom caps at different heights | Start |
| `stepPyramids` + | Climbs over small pyramids and jumps to the next | Start |
| `tiltedSlabs` | Jumps across slabs that lean left and right in turn | Early |
| `lavaJumps` | Like `jumps`, with a red floor below | Early |
| `lavaStones` | Hops round stones across a red floor | Early |
| `palmTops` + | Jumps across the tops of palm trees | Early |
| `triangleJumps` + | Jumps triangles that point forward, then back | Early |
| `diamondPads` + | Climbs gently across diamond-shaped platforms | Early |
| `cupPlatforms` + | Lands in platforms with raised sides | Early |
| `caterpillar` + | Runs over a wiggly row of touching balls | Early |
| `tumbledCubes` + | Jumps across big cubes turned every way | Early |
| `scatteredPlanks` + | Hops planks lying at odd angles | Early |
| `donutRings` + | Runs around rings; one side is blocked from difficulty 2 | Early |
| `sideToSide` + | Jumps far left, then far right | Early |
| `chevronSteps` + | Hops up arrow-shaped steps | Early |
| `hoopRun` + | Jumps through big hoops (red at difficulty 3) | Early |
| `fadingJumps` | Jumps on glassy platforms that vanish after landing | Middle |
| `shrinkingPads` + | Jumps platforms that get smaller and smaller | Middle |
| `postHops` + | Hops across the tops of tall posts | Middle |
| `roofHops` + | Lands on the ridges of little roofs | Middle |
| `beamHops` + | Jumps from one short beam to the next | Middle |
| `dominoTops` + | Hops across the thin tops of giant dominoes | Late |

### Paths, beams and bridges (20)

| Name | What the player does | Good from |
|---|---|---|
| `zigzagBeam` | Follows a thin beam around corners (red bumps from difficulty 2) | Start |
| `wallWeave` | Weaves left and right around walls on an open floor (red strips from difficulty 2) | Start |
| `hillRun` + | Runs up and down hills (red strips in the dips from difficulty 2) | Start |
| `curvyRoad` + | Follows a winding road, jumping red strips | Start |
| `pianoKeys` + | Runs down a keyboard, avoiding the red keys | Start |
| `hourglassPath` + | Runs a path that keeps going from wide to thin | Start |
| `slatBridge` + | Crosses a bridge of slats with some missing | Start |
| `ropeBridge` + | Crosses a sagging plank bridge with some missing | Start |
| `ringPipe` | Runs along a round pipe, jumping red rings | Early |
| `redPath` | Follows a winding path just above a red floor | Early |
| `brokenLanes` + | Changes lanes where the path breaks off; watch for dead ends | Early |
| `splitPath` + | Chooses between a beam with red bumps and small platforms | Early |
| `swissFloor` + | Crosses a floor full of big holes | Early |
| `crossBeams` + | Crosses beams laid in X shapes | Early |
| `tightrope` | Walks a long thin beam over a red floor | Middle |
| `wallLedge` | Edges past a big wall on a narrow ledge | Middle |
| `railSwitch` | Runs along three rails, hopping to the one the red gates leave open | Middle |
| `wireGrid` + | Walks a grid of thin beams around red blocks | Middle |
| `snakeBeam` + | Follows a thin beam that wiggles like a snake | Middle |
| `glassPath` + | Follows a path that is almost invisible | Middle |

### Pick the right way (5)

| Name | What the player does | Good from |
|---|---|---|
| `colorDoors` | Finds the one see-through door in each row that lets players through | Start |
| `safeTiles` | Picks the safe path between red tiles | Early |
| `honeycomb` + | Finds the safe way through hexagons, some of them red | Early |
| `glassBridge` + | Picks the glass tile that holds; the other one drops you | Middle |
| `conveyorSwitch` + | Finds the one belt out of three that goes forward | Middle |

### Climbs (18)

| Name | What the player does | Good from |
|---|---|---|
| `rainbowSteps` | Climbs wide steps, each a different color | Start |
| `curvedStairs` | Climbs a staircase that sweeps out to the side and back | Start |
| `tableHops` + | Climbs a row of big tables | Start |
| `rainbowSlide` + | Climbs steps, then runs down a slide past red blocks | Start |
| `boxHurdles` + | Jumps onto and over big boxes | Start |
| `risingJumps` | Jumps up a staircase of floating platforms | Early |
| `trussClimb` | Climbs a ladder-like truss | Early |
| `canyonSteps` + | Goes down into a red canyon and back up | Early |
| `twinLadders` + | Climbs two columns of steps, switching sides | Early |
| `cubePile` + | Climbs over a messy pile of cubes | Early |
| `giantSteps` + | Climbs steps almost as tall as a full jump | Early |
| `pipeClimb` + | Jumps up a stack of round pipes | Early |
| `wallHops` | Hops up small ledges sticking out of one big wall | Middle |
| `spiralTower` + | Goes up and around a pole | Middle |
| `towerWrap` + | Climbs blocks around the outside of a tower | Middle |
| `trussTower` + | Climbs a ladder, crosses a beam and climbs again | Middle |
| `trussHops` + | Jumps from the top of one tower onto the ladder of the next | Middle |
| `leapOfFaith` + | Climbs up, then drops onto a pad in a red square | Middle |

### Red to dodge (10)

| Name | What the player does | Good from |
|---|---|---|
| `killBrickPath` | Runs down a path, jumping red strips | Start |
| `redDots` + | Weaves between red dots on the floor | Start |
| `redHalves` + | Lands on the safe half of each slab | Start |
| `redCrosses` + | Jumps low red X shapes | Start |
| `redSquares` | Goes around a red middle, then lands inside a red rim | Early |
| `redTeeth` + | Weaves past red teeth on a path with red edges | Early |
| `redStairs` + | Climbs stairs where some steps are partly red | Early |
| `redPillars` | Weaves between tall red poles | Middle |
| `lowRedBars` + | Jumps the bars on the floor but not under the ones in the air | Middle |
| `redWindows` + | Jumps through openings in red walls | Middle |

### Moving parts (16)

| Name | What the player does | Good from |
|---|---|---|
| `sideConveyor` + | Runs over belts that push sideways | Early |
| `trampolineHops` + | Bounces across gaps too wide to jump | Early |
| `bounceClimb` + | Bounces up to higher platforms | Early |
| `elevators` + | Rides platforms that go up and down | Early |
| `movingPlatform` | Rides a sliding platform across a gap | Middle |
| `conveyor` | Runs against a belt that pushes back | Middle |
| `crumbleBridge` + | Runs over a bridge that falls apart behind them | Middle |
| `crossTraffic` + | Jumps between platforms sliding left and right | Middle |
| `blinkPads` + | Jumps between platforms that take turns being there | Middle |
| `laserGates` + | Runs through red light walls while they are off | Middle |
| `slidingReds` + | Times a run past red blocks sliding side to side | Middle |
| `crusherRun` + | Runs under red blocks that slam down | Middle |
| `spinner` | Jumps a spinning red bar on a round floor (two bars at difficulty 3) | Late |
| `turntables` + | Crosses slowly spinning crosses | Late |
| `rollingReds` + | Jumps over red rollers coming toward them | Late |
| `spinnerAlley` + | Gets past three spinning red bars in a row | Late |

## Planning the stages

- **Ramp the difficulty.** Roughly the first third at difficulty 1, the middle third at 2, the last third
  at 3. For "easy", cap it at 2; for "hard", start at 2 and reach 3 by the middle.
- **One obstacle per stage.** Combine two only in the last few stages of a hard or long course.
- **Variety.** Never use the same obstacle twice while there are unused ones; with 103 to choose from, even a
  100-stage obby doesn't need repeats. Take each stage from a different group than the one before, and mix well-known
  ones with surprising ones instead of always starting from the top of the list.
- **Match the theme.** Pick shapes that suit it: `flowerPads`, `lilyPads` and `mushroomHops` for a garden,
  `palmTops` for an island, `pianoKeys` for music, `heartPads` for candy, `laserGates` and `blinkPads` for space.
- **Alternate the feel.** Follow a jumping stage with a balancing, dodging or climbing one.
- **Save the showpieces.** Put a "Late" obstacle or a big climb (`spiralTower`, `trussHops`) near the end, ideally one
  as the last stage.
- **Turns.** `turnEvery = 4` suits most courses; use 3 for short ones (8 stages or fewer), so they still turn
  at least twice.
- **Length.** Default 10 stages. Stages are short, so 20 to 30 is fine if the user wants a longer game, and more works
  too if they ask for it.

Example 10-stage plan (normal, `turnEvery = 4`):

| Stage | Difficulty | Obstacle |
|---|---|---|
| 1 | 1 | jumps |
| 2 | 1 | rainbowSteps |
| 3 | 1 | killBrickPath |
| 4 | 2 | ballJumps |
| 5 | 2 | colorDoors |
| 6 | 2 | redSquares |
| 7 | 2 | trussClimb |
| 8 | 3 | railSwitch |
| 9 | 3 | movingPlatform |
| 10 | 3 | spinner |

Example 8-stage plan (normal, `turnEvery = 3`): jumps 1, killBrickPath 1, rainbowSteps 1, zigzagBeam 2,
lavaStones 2, trussClimb 2, movingPlatform 3, spinner 3.

## If the user asks for an obstacle that isn't on the list

First see if an existing one is close enough ("lava parkour" is `lavaJumps`, a "ladder" is `trussClimb`,
"disappearing blocks" are `fadingJumps`). If it really is new, add a function to `OBSTACLES` in your copy of
the builder, following the same pattern: start at `b.cursor`, place parts with `b:at`, `b:disc`, `b:step` or
`b:kill`, and finish with `b:go` so `b.cursor` is at the far end.

- **Coordinates are local:** X is forward, Z is right. Use `b.frame:VectorToWorldSpace(...)` for any direction
  stored in an attribute, otherwise it points the wrong way after a turn.
- **Distances:** stay within `GAP` and `RISE` at the top of the builder. A full running jump covers 8.8 studs
  and most players hold the jump to the end, so make sure a jump over one hazard doesn't land on the next.
  Leave the first 10 studs after a gap free of red.
- **Moving parts:** use the tags the mechanics script knows (`Spinner`, `Mover`, `Fading`, `Conveyor`, `Blinker`, `Bouncer`), so no
  new script is needed.
- Red is only for things that reset the player. Test the new obstacle in the playtest.

When you use videos or other games for ideas, take the general idea only. Don't copy a specific game's
levels, artwork, name or layout.
