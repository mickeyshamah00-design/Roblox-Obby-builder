# Roblox-Obby-builder
A skill that turns a simple idea into a playable Roblox obby. Describe the theme you want, and Claude designs the course, builds it directly in Roblox Studio, tests it, and explains how to make it your own. Made for beginners, with no coding needed.


## What you need

- Roblox Studio, open with a place (a new Baseplate is perfect)
- Claude, connected to Roblox Studio through Studio's MCP server

## Install

**Claude app:** download [`roblox-obby-builder.skill`](roblox-obby-builder.skill) and upload it where you manage your skills.

**Claude Code:** clone this repo into your skills folder:

```
git clone https://github.com/mickeyshamah00-design/Roblox-Obby-builder.git ~/.claude/skills/roblox-obby-builder
```

## Use it

Open your place in Roblox Studio, then ask Claude something like:

- "Build me a basic obby"
- "Make me a candy-themed obby with 15 stages"
- "Make a hard pizza-themed obby"

Save your place before you playtest, and play the course through yourself to see how it feels.

## What's in this repo

| Path | What it is |
|---|---|
| `SKILL.md` | The instructions Claude follows |
| `scripts/` | The Roblox scripts that build, run and check the obby |
| `examples/` | The plan for a full 116-stage course that uses 103 of the obstacle types |
| `references/` | Guides to the 111 obstacle types and the themes |
| `evals/` | Test prompts for checking the skill |
| `roblox-obby-builder.skill` | The packaged skill, ready to install |

Built for and tested with Claude. It may also work with other AI tools that support Agent Skills and can connect to Roblox Studio through MCP.

## License

[MIT](LICENSE)
