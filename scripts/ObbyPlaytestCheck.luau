-- ObbyPlaytestCheck: run with execute_luau on the SERVER during a playtest (datamodel_type "Server"),
-- a few seconds after the player has spawned. It tests the game rules without walking the course:
-- it moves the test player onto each checkpoint, checks moving parts move, checks a kill brick resets
-- the player to their checkpoint, and checks a fading platform fades.
-- The test player is marked so ObbyServer never saves the progress this test creates.

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local lines = {}
local problems = 0
local function ok(message)
	table.insert(lines, "OK   " .. message)
end
local function fix(message)
	problems += 1
	table.insert(lines, "FIX  " .. message)
end
local function waitFor(condition, seconds)
	local started = os.clock()
	while not condition() do
		if os.clock() - started > seconds then
			return false
		end
		task.wait(0.1)
	end
	return true
end

local player = Players:GetPlayers()[1]
if not player then
	return "FIX  No player in the playtest yet. Wait a few seconds and run this again."
end
player:SetAttribute("ObbyTestRun", true)

local stats = player:WaitForChild("leaderstats", 10)
local stage = stats and stats:FindFirstChild("Stage")
local total = workspace:GetAttribute("ObbyTotalStages")
if not (stage and total) then
	return "FIX  No Stage leaderboard or ObbyTotalStages attribute; is ObbyServer installed and the obby built?"
end

local function character()
	local c = player.Character or player.CharacterAdded:Wait()
	c:WaitForChild("HumanoidRootPart", 10)
	return c
end

local function dropOnto(part)
	local c = character()
	-- Checkpoint triggers are tall and hollow, so stand inside them; land on top of anything else.
	local lift = part.CanCollide and part.Size.Y / 2 + 3 or 3.5 - part.Size.Y / 2
	local spot = part.Position + Vector3.new(0, lift, 0)
	c:PivotTo(CFrame.lookAt(spot, spot + part.CFrame.RightVector))
	return c
end

local checkpoints = {}
for _, part in CollectionService:GetTagged("Checkpoint") do
	local n = part:GetAttribute("Stage")
	if typeof(n) == "number" then
		checkpoints[n] = part
	end
end

-- The fall reset compares the player's height with their own checkpoint. So before testing a part, stand
-- the player on that stage's checkpoint first, and only then change their stage.
local function useStageOf(part)
	local n = tonumber(part.Parent.Name:match("%d+"))
	if n and checkpoints[n] then
		dropOnto(checkpoints[n])
		task.wait(0.4)
		stage.Value = n
		task.wait(0.2)
	end
end

-- 0. A dead body landing on the next checkpoint must not count. Needs a stage left to reach, so it runs first.
if checkpoints[stage.Value + 1] then
	local before = stage.Value
	local c = character()
	c:FindFirstChildOfClass("Humanoid").Health = 0
	task.wait(0.1)
	c:PivotTo(checkpoints[before + 1].CFrame)
	task.wait(1)
	if stage.Value == before then
		ok("A dead body landing on a checkpoint doesn't count")
	else
		fix("A dead body landing on a checkpoint raised the Stage counter")
	end
	waitFor(function()
		return player.Character ~= nil and player.Character ~= c and player.Character:FindFirstChild("HumanoidRootPart") ~= nil
	end, Players.RespawnTime + 8)
	task.wait(0.5)
end

-- 1. Every checkpoint raises the Stage counter
local failed = {}
for n = 2, total do
	local cp = checkpoints[n]
	if not cp then
		table.insert(failed, n .. " (missing)")
	else
		dropOnto(cp)
		if not waitFor(function()
			return stage.Value >= n
		end, 3) then
			table.insert(failed, tostring(n))
		end
	end
end
if #failed == 0 then
	ok("All " .. total .. " checkpoints raise the Stage counter (now " .. stage.Value .. ")")
else
	fix("These checkpoints did not raise the Stage counter: " .. table.concat(failed, ", "))
end

-- 2. Moving parts move
local function moves(tag)
	local part = CollectionService:GetTagged(tag)[1]
	if not part then
		return nil
	end
	local before = part.CFrame
	task.wait(0.5)
	return (part.Position - before.Position).Magnitude > 0.05 or (part.CFrame.LookVector - before.LookVector).Magnitude > 0.001
end
for _, tag in { "Spinner", "Mover" } do
	local result = moves(tag)
	if result == true then
		ok(tag .. " parts are moving")
	elseif result == false then
		fix(tag .. " parts are not moving (is ObbyMechanics running?)")
	end
end

local blinker = CollectionService:GetTagged("Blinker")[1]
if blinker then
	local before = blinker.CanTouch
	if waitFor(function()
		return blinker.CanTouch ~= before
	end, 8) then
		ok("Blinking parts switch on and off")
	else
		fix("Blinking parts are not switching (is ObbyMechanics running?)")
	end
end

-- 3. A kill brick resets the player, who comes back at their checkpoint
local killBrick
for _, part in CollectionService:GetTagged("KillBrick") do
	local still = not (part:HasTag("Mover") or part:HasTag("Blinker"))
	if still and (part.Name == "KillBrick" or part.Name == "Lava") then
		killBrick = part
		break
	end
end
if killBrick then
	useStageOf(killBrick)
	local before = character()
	local humanoid = before:FindFirstChildOfClass("Humanoid")
	dropOnto(killBrick)
	if waitFor(function()
		return humanoid.Health <= 0
	end, 3) then
		ok("Kill bricks reset the player")
		local respawned = waitFor(function()
			return player.Character ~= nil and player.Character ~= before
		end, Players.RespawnTime + 8)
		local root = respawned and player.Character:WaitForChild("HumanoidRootPart", 5)
		task.wait(0.5)
		local cp = checkpoints[stage.Value]
		if root and cp and (root.Position - cp.Position).Magnitude < 10 then
			ok("After a reset the player comes back on their stage " .. stage.Value .. " checkpoint")
		else
			fix("After a reset the player did not come back on their checkpoint")
		end
	else
		fix("Touching a kill brick did not reset the player")
	end
end

-- 4. Moving platforms carry the player
local mover
for _, part in CollectionService:GetTagged("Mover") do
	if not part:HasTag("KillBrick") then -- red ones aren't for standing on
		mover = part
		break
	end
end
if mover then
	useStageOf(mover)
	local c = dropOnto(mover)
	task.wait(1)
	-- Compare the same moment of two cycles: in between, network delay looks like sliding.
	local root = c:FindFirstChild("HumanoidRootPart")
	local before = root and mover.CFrame:PointToObjectSpace(root.Position)
	task.wait((mover:GetAttribute("MoveTime") or 3) * 2)
	if before and root.Parent and c:FindFirstChildOfClass("Humanoid").Health > 0 then
		local slip = (mover.CFrame:PointToObjectSpace(root.Position) - before).Magnitude
		if slip < 1.5 then
			ok("Moving platforms carry the player")
		else
			fix(string.format("The player slid %.1f studs in one ride on a moving platform", slip))
		end
	else
		fix("The player fell off a moving platform while standing still")
	end
end

-- 5. Falling resets the player
do
	local c = character()
	local humanoid = c:FindFirstChildOfClass("Humanoid")
	c:PivotTo(CFrame.new(checkpoints[stage.Value].Position - Vector3.new(0, 25, 0)))
	if waitFor(function()
		return humanoid.Health <= 0
	end, 3) then
		ok("Falling off the course resets the player")
	else
		fix("Falling off the course did not reset the player")
	end
	waitFor(function()
		return player.Character ~= nil and player.Character ~= c and player.Character:FindFirstChild("HumanoidRootPart") ~= nil
	end, Players.RespawnTime + 8)
	task.wait(0.5)
end

-- 6. Fading platforms fade
local fading = CollectionService:GetTagged("Fading")[1]
if fading then
	useStageOf(fading)
	local start = fading.Transparency
	dropOnto(fading)
	if waitFor(function()
		return fading.Transparency > start + 0.2
	end, 3) then
		ok("Fading platforms fade when stepped on")
	else
		fix("A fading platform did not fade when stepped on")
	end
end

-- 7. Respawning high up is safe. Characters appear at the default spawn for a moment before they are moved to
-- their checkpoint, and a fall reset that fires in that moment kills them again. It only happens some of the
-- time, so respawn repeatedly.
do
	local top = checkpoints[total]
	local normalRespawnTime = Players.RespawnTime
	Players.RespawnTime = 0.5
	dropOnto(top)
	task.wait(0.4)
	stage.Value = total
	local respawns, bad = 20, 0
	for _ = 1, respawns do
		local old = character()
		old:FindFirstChildOfClass("Humanoid").Health = 0
		local back = waitFor(function()
			return player.Character ~= nil and player.Character ~= old
		end, 8)
		local c = player.Character
		task.wait(1.4)
		local root = back and c:FindFirstChild("HumanoidRootPart")
		local humanoid = back and c:FindFirstChildOfClass("Humanoid")
		if
			not (root and humanoid and humanoid.Health > 0)
			or (root.Position - top.Position).Magnitude > 10
			or root.CFrame.UpVector.Y < 0.8
		then
			bad += 1
		end
	end
	Players.RespawnTime = normalRespawnTime
	if bad == 0 then
		ok("Respawned " .. respawns .. " times on the last checkpoint, alive and standing every time")
	else
		fix(bad .. " of " .. respawns .. " respawns on the last checkpoint ended dead, fallen over or in the wrong place")
	end
end

table.insert(lines, string.format("%d thing(s) to fix", problems))
return table.concat(lines, "\n")
