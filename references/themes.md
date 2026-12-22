# Themes and color

Obbies look best with bold, saturated colors that change from stage to stage, on smooth, clean blocks. The
builder gives each stage the next color in the theme's palette plus a lighter tone of it, and uses the color
after that for walls, trusses and belts, so neighbouring pieces always contrast.

## Colors that never change

Players learn these in seconds, so every theme keeps them, and no theme color should look like them:

- **Glowing red** = resets you at once (kill bricks, lava, spinner bars)
- **White pad with an arrow** = checkpoint; it turns **glowing green** once that player reaches it
- **Black and white checkered line** = finish

## Built-in themes

Pass the name as `theme` in the build spec.

| Theme | Look | Sky and light |
|---|---|---|
| `Classic` | Blue, orange, violet, green, pink, yellow, cyan: the basic rainbow obby | Bright blue, clouds all around |
| `Candy` | Hot pink, sky blue, lavender, peach, bubblegum | Bright blue, clouds all around |
| `Space` | Electric purple, teal, magenta, deep blue, violet | Midnight, extra stars, no moon |
| `Lava` | Orange and amber with dark rock, slate texture | Sunset, warm light |
| `Ocean` | Bright blue, coral, turquoise, sand, deep blue | Bright blue, clouds all around |
| `Ice` | Icy blues and lilac (smooth, not slippery) | Bright blue, clouds all around |

The course floats in open sky, so the builder hides the template's `Baseplate` and spawn (it doesn't delete
them). Pass `hideBaseplate = false` to keep the ground visible, for example in a place the user has already
built on. It also adds a small saturation boost (`ObbyColorBoost` in Lighting).

If the user wants a "basic" or "normal" obby, or has no theme in mind, use `Classic`.

## Custom themes

If the user's theme isn't built in (pizza, jungle, haunted house, their favourite team...), make a theme
table and pass it as `theme`:

```lua
theme = {
	platforms = {               -- 4 to 7 colors
		Color3.fromRGB(255, 150, 30),
		Color3.fromRGB(255, 220, 90),
		Color3.fromRGB(190, 70, 30),
		Color3.fromRGB(255, 240, 200),
		Color3.fromRGB(120, 200, 60),
	},
	material = Enum.Material.SmoothPlastic,
	lighting = { ClockTime = 14 },   -- any Lighting properties: ClockTime, Ambient, OutdoorAmbient, Brightness...
	openSky = true,                         -- bright daytime clouds all around; leave out for night or sunset
	sky = { StarCount = 3000 },             -- optional: Sky properties
	plate = Color3.fromRGB(205, 210, 225),  -- optional: checkpoint plate color, keep it light
	saturation = 0.15,                      -- optional: color boost, 0 to about 0.3
},
```

Rules of thumb for picking the colors:

- **Saturated and bright.** Most colors should be strong (in HSV terms, saturation about 0.6 or more and
  value about 0.7 or more). One or two darker colors are fine for contrast, as in the `Lava` theme.
- **Neighbours contrast.** Order the list so colors next to each other differ clearly in hue or brightness.
- **Stay away from the safety colors.** No pure red or bright green. Avoid black next to white, so nothing
  else looks like the finish line. If the theme needs green (jungle),
  use a yellow-green or teal, not the checkpoint's neon green.
- **Materials.** Leave `material` as `SmoothPlastic`: clean blocks are the look people expect. Use a texture
  such as `Slate` or `Wood` only when the theme really depends on it. Don't add studs. Avoid `Ice` and `Glacier` (slippery) and `Neon` (reserved for safety
  colors and too bright for whole platforms).

## Decorations (optional, but they sell the theme)

After the build, you can add a few big, simple decorations floating outside the course: planets for space,
lollipops for candy, coral for ocean, rock pillars for lava. The course winds around, so place them outside
the box given by the builder's summary (center and size), at least 20 studs beyond its edge. Keep them in a
`Decor` folder in Workspace, and set `CanCollide = false` and `CanTouch = false` on them so they can
never be used as a shortcut or block a jump. Ten to twenty decorations is plenty.
