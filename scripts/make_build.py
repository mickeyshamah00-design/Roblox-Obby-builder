"""Makes the code to send to Roblox Studio for one obby: the builder plus only the obstacles the plan uses.

    python make_build.py plan.lua > build.luau

plan.lua holds the build call, for example:

    return ObbyBuilder.build({ theme = "Classic", turnEvery = 4, stages = {
        { difficulty = 1, obstacles = { "lilyPads" } },
    } })
"""
import pathlib
import re
import sys

here = pathlib.Path(__file__).parent
plan = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
builder = (here / "ObbyBuilder.luau").read_text(encoding="utf-8")
extra = (here / "ObbyObstacles.luau").read_text(encoding="utf-8")

FUNCTION = re.compile(r"^function OBSTACLES\.(\w+)\(.*?^end\n", re.S | re.M)
known = {m.group(1): m.group(0) for text in (builder, extra) for m in FUNCTION.finditer(text)}

used = []
for group in re.findall(r"obstacles\s*=\s*\{([^}]*)\}", plan):
    for name in re.findall(r"[\"'](\w+)[\"']", group):
        if name not in used:
            used.append(name)
unknown = [name for name in used if name not in known]
if unknown or not used:
    sys.exit("Unknown obstacles: " + ", ".join(unknown) if unknown else "The plan has no obstacles")

MARK = "ObbyBuilder.OBSTACLES = OBSTACLES\n"
code = FUNCTION.sub("", builder)
if "jumpRow(" not in "".join(known[name] for name in used):
    code = re.sub(r"^local function jumpRow\(.*?^end\n", "", code, flags=re.S | re.M)
code = code.replace(MARK, "\n".join(known[name] for name in used) + MARK, 1)

# Leave out comments and blank lines to keep it short.
code = re.sub(r"^--\[\[.*?^\]\]\n", "", code, flags=re.S | re.M)
code = re.sub(r"^\s*--.*\n", "", code, flags=re.M)
code = re.sub(r"\n\s*\n+", "\n", code)
sys.stdout.reconfigure(encoding="utf-8", newline="\n")
print(code + plan.strip())
