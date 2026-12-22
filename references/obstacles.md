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

| Name | What the player does | Good from |
|---|---|---|
| `jumps` | Hops across floating platforms in a slight zigzag | Start |
| `rainbowSteps` | Climbs wide steps, each a different color | Start |
| `ballJumps` | Hops across the tops of big balls | Start |
| `killBrickPath` | Runs down a path, jumping red strips | Start |
| `hollowFrames` | Crosses square frames with holes in the middle | Start |
| `wallWeave` | Weaves left and right around walls on an open floor (red strips from difficulty 2) | Start |
| `zigzagBeam` | Follows a thin beam around corners (red bumps from difficulty 2) | Start |
| `stripedSlabs` | Jumps slab to slab, each with a red strip | Start |
| `colorDoors` | Finds the one see-through door in each row that lets players through | Start |
| `logHops` | Hops over a row of big round logs | Start |
| `curvedStairs` | Climbs a staircase that sweeps out to the side and back | Start |
| `tiltedSlabs` | Jumps across slabs that lean left and right in turn | Early |
| `redPath` | Follows a winding path just above a red floor | Early |
| `ringPipe` | Runs along a round pipe, jumping red rings | Early |
| `redSquares` | Goes around a red middle, then lands inside a red rim | Early |
| `risingJumps` | Jumps up a staircase of floating platforms | Early |
| `lavaStones` | Hops round stones across a red floor | Early |
| `safeTiles` | Picks the safe path between red tiles | Early |
| `lavaJumps` | Like `jumps`, with a red floor below | Early |
| `trussClimb` | Climbs a ladder-like truss | Early |
| `tightrope` | Walks a long thin beam over a red floor | Middle |
| `fadingJumps` | Jumps on glassy platforms that vanish after landing | Middle |
| `conveyor` | Runs against a belt that pushes back | Middle |
| `wallLedge` | Edges past a big wall on a narrow ledge | Middle |
| `movingPlatform` | Rides a sliding platform across a gap | Middle |
| `wallHops` | Hops up small ledges sticking out of one big wall | Middle |
| `redPillars` | Weaves between tall red poles | Middle |
| `railSwitch` | Runs along three rails, hopping to the one the red gates leave open | Middle |
| `spinner` | Jumps a spinning red bar on a round floor (two bars at difficulty 3) | Late |

## Planning the stages

- **Ramp the difficulty.** Roughly the first third at difficulty 1, the middle third at 2, the last third
  at 3. For "easy", cap it at 2; for "hard", start at 2 and reach 3 by the middle.
- **One obstacle per stage.** Combine two only in the last few stages of a hard or long course.
- **Variety.** Never the same obstacle twice in a row, and avoid two similar ones side by side (`jumps`,
  `lavaJumps`, `fadingJumps`, `lavaStones`, `tiltedSlabs`, `logHops`; or `risingJumps`, `rainbowSteps`,
  `curvedStairs`, `wallHops`; or `redPath`, `zigzagBeam`). When the list runs out, reuse obstacles at a higher difficulty.
- **Alternate the feel.** Follow a jumping stage with a balancing, dodging or climbing one.
- **Save the showpieces.** Put `spinner` or `movingPlatform` near the end, ideally one as the last stage.
- **Turns.** `turnEvery = 4` suits most courses; use 3 for short ones (8 stages or fewer), so they still turn
  at least twice.
- **Length.** Default 10 stages. Stages are short, so 20 to 30 is fine if the user wants a longer game.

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
the builder, following the same pattern: start at `b.cursor`, place parts with `b:step`, `b:part` or
`b:kill`, and leave `b.cursor` at the far end.

- **Coordinates are local:** X is forward, Z is right. Use `b.frame:VectorToWorldSpace(...)` for any direction
  stored in an attribute, otherwise it points the wrong way after a turn.
- **Distances:** stay within `GAP` and `RISE` at the top of the builder. A full running jump covers 8.8 studs
  and most players hold the jump to the end, so make sure a jump over one hazard doesn't land on the next.
  Leave the first 10 studs after a gap free of red.
- **Moving parts:** use the tags the mechanics script knows (`Spinner`, `Mover`, `Fading`, `Conveyor`), so no
  new script is needed.
- Red is only for things that reset the player. Test the new obstacle in the playtest.

When you use videos or other games for ideas, take the general idea only. Don't copy a specific game's
levels, artwork, name or layout.
