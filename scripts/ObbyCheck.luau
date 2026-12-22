-- ObbyCheck: run with execute_luau (in Edit mode) after building and installing.
-- Returns a short report; every "FIX" line is something to sort out before playtesting.

local CollectionService = game:GetService("CollectionService")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")

local lines = {}
local problems = 0
local function ok(message)
	table.insert(lines, "OK   " .. message)
end
local function fix(message)
	problems += 1
	table.insert(lines, "FIX  " .. message)
end

local obby = workspace:FindFirstChild("Obby")
local total = workspace:GetAttribute("ObbyTotalStages")
if obby and total then
	ok("Workspace.Obby exists with " .. total .. " stages")
else
	fix("No built obby found (Workspace.Obby or its ObbyTotalStages attribute is missing)")
end

-- Exactly one checkpoint per stage, numbered 1..total
local counts = {}
for _, part in CollectionService:GetTagged("Checkpoint") do
	local n = part:GetAttribute("Stage")
	if typeof(n) == "number" then
		counts[n] = (counts[n] or 0) + 1
	else
		fix("Checkpoint without a Stage number: " .. part:GetFullName())
	end
end
if total then
	local missing = {}
	for n = 1, total do
		if counts[n] ~= 1 then
			table.insert(missing, n .. " (found " .. (counts[n] or 0) .. ")")
		end
	end
	if #missing == 0 then
		ok("One checkpoint for each stage")
	else
		fix("Stages without exactly one checkpoint: " .. table.concat(missing, ", "))
	end
end

local finishes = #CollectionService:GetTagged("Finish")
if finishes == 1 then
	ok("Finish platform found")
else
	fix("Expected 1 finish platform, found " .. finishes)
end

-- Scripts
local function checkScript(parent, name, className)
	local s = parent:FindFirstChild(name)
	if not (s and s.ClassName == className) then
		fix(name .. " (" .. className .. ") is missing from " .. parent:GetFullName())
	elseif not s.Enabled then
		fix(name .. " is turned off")
	elseif #s.Source < 200 then
		fix(name .. " looks empty")
	else
		ok(name .. " installed")
	end
end
checkScript(ServerScriptService, "ObbyServer", "Script")
checkScript(ServerScriptService, "ObbyMechanics", "Script")
checkScript(StarterPlayer.StarterPlayerScripts, "ObbyHUD", "LocalScript")

-- Spawns: only the stage 1 checkpoint should spawn players
for _, d in workspace:GetDescendants() do
	if d:IsA("SpawnLocation") and d.Enabled and not (obby and d:IsDescendantOf(obby)) then
		fix("Another spawn is turned on and players may start there: " .. d:GetFullName())
	end
end

-- How many of each special part there are, for the handover
local tagCounts = {}
for _, tag in { "KillBrick", "Spinner", "Mover", "Fading", "Conveyor", "Blinker", "Bouncer" } do
	table.insert(tagCounts, tag .. "=" .. #CollectionService:GetTagged(tag))
end
ok("Tagged parts: " .. table.concat(tagCounts, ", "))

table.insert(lines, string.format("%d thing(s) to fix", problems))
return table.concat(lines, "\n")
