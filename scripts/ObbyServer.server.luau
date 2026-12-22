-- ObbyServer: the Stage leaderboard, checkpoints, respawning at your checkpoint,
-- kill bricks (one touch resets you, there is no partial damage), falling, the finish line, and saving each player's progress.
-- Installed by the roblox-obby-builder skill into ServerScriptService.
-- It works with any part that has the right tag, so new stages need no new scripts:
--   Checkpoint (with a Stage number attribute), KillBrick, Finish.

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Seconds between dying and coming back. Roblox's own default is several seconds, too slow for an obby.
Players.RespawnTime = 0.5

local winEvent = ReplicatedStorage:FindFirstChild("ObbyWin")
if not winEvent then
	winEvent = Instance.new("RemoteEvent")
	winEvent.Name = "ObbyWin"
	winEvent.Parent = ReplicatedStorage
end

-------------------------------------------------------------------------------
-- Saving progress (one data store key per player, built from their UserId)
-------------------------------------------------------------------------------

local savingWarned = false
local function warnSaving(err)
	if savingWarned then
		return
	end
	savingWarned = true
	warn(
		"[Obby] Progress saving is off: "
			.. tostring(err)
			.. "\nTo turn it on: publish the place, then in Game Settings > Security turn on 'Enable Studio Access to API Services'."
	)
end

local store = nil
do
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore("ObbyProgress")
	end)
	if ok then
		store = result
	else
		warnSaving(result)
	end
end

local function saveKey(player)
	return "Player_" .. player.UserId
end

local function loadStage(player)
	if not store then
		return 1
	end
	local ok, result = pcall(function()
		return store:GetAsync(saveKey(player))
	end)
	if not ok then
		warnSaving(result)
		return 1
	end
	if typeof(result) == "number" then
		return math.max(1, math.floor(result))
	end
	return 1
end

-------------------------------------------------------------------------------
-- Helpers
-------------------------------------------------------------------------------

local checkpoints = {} -- [stage number] = checkpoint part

local function characterFromHit(hit)
	local model = hit:FindFirstAncestorOfClass("Model")
	if model and model:FindFirstChildOfClass("Humanoid") then
		return model
	end
	return nil
end

local function stageValue(player)
	local stats = player:FindFirstChild("leaderstats")
	return stats and stats:FindFirstChild("Stage")
end

local function saveStage(player)
	local stage = stageValue(player)
	if not (store and stage) then
		return
	end
	if player:GetAttribute("ObbyTestRun") then
		return -- progress made by the automatic playtest check is never saved
	end
	local value = stage.Value
	local ok, err = pcall(function()
		store:UpdateAsync(saveKey(player), function(old)
			if typeof(old) == "number" and old >= value then
				return nil -- keep the higher saved stage
			end
			-- Tagging the entry with the player's UserId lets Roblox find and erase it
			-- if the player asks for their data to be deleted.
			return value, { player.UserId }
		end)
	end)
	if not ok then
		warnSaving(err)
	end
end

-- The highest checkpoint at or below this stage (in case the obby was rebuilt shorter).
local function checkpointFor(stage)
	for n = stage, 1, -1 do
		if checkpoints[n] then
			return checkpoints[n]
		end
	end
	return nil
end

-- The ObbyPlacedAt attribute is when a character was last put on its checkpoint. Roblox first spawns a character at the default spawn,
-- far below the higher stages, so the fall reset must ignore it until it has been moved up.
local function moveToCheckpoint(player)
	local character = player.Character
	local stage = stageValue(player)
	if not (character and stage) then
		return
	end
	local checkpoint = checkpointFor(stage.Value)
	if not checkpoint then
		return
	end
	local spot = checkpoint.Position + Vector3.new(0, 3.5 - checkpoint.Size.Y / 2, 0)
	character:PivotTo(CFrame.lookAt(spot, spot + checkpoint.CFrame.RightVector)) -- face the next obstacle
	character:SetAttribute("ObbyPlacedAt", os.clock())
end

local function watchTag(tag, handler)
	for _, instance in CollectionService:GetTagged(tag) do
		if instance:IsA("BasePart") then
			handler(instance)
		end
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(function(instance)
		if instance:IsA("BasePart") then
			handler(instance)
		end
	end)
end

-------------------------------------------------------------------------------
-- Checkpoints, kill bricks, finish
-------------------------------------------------------------------------------

watchTag("Checkpoint", function(part)
	local number = part:GetAttribute("Stage")
	if typeof(number) ~= "number" then
		return
	end
	checkpoints[number] = part
	part.Touched:Connect(function(hit)
		local character = characterFromHit(hit)
		local player = character and Players:GetPlayerFromCharacter(character)
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not (player and humanoid and humanoid.Health > 0) then
			return -- the body of a player who just died can land here; that must not count
		end
		local stage = stageValue(player)
		if stage and number > stage.Value then
			stage.Value = number
		end
	end)
end)

watchTag("KillBrick", function(part)
	part.Touched:Connect(function(hit)
		local character = characterFromHit(hit)
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			humanoid.Health = 0
		end
	end)
end)

-- Falling: a player well below their checkpoint resets right away, long before the void,
-- and before they can land on an earlier lap of the course.
local FALL_DISTANCE = 14
local SPAWN_GRACE = 1 -- seconds for the move to the checkpoint to reach the player's own device
task.spawn(function()
	while true do
		task.wait(0.15)
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local stage = stageValue(player)
			local checkpoint = stage and checkpointFor(stage.Value)
			local placed = character and character:GetAttribute("ObbyPlacedAt")
			local settled = placed and os.clock() - placed > SPAWN_GRACE
			if settled and root and humanoid and humanoid.Health > 0 and checkpoint then
				local plateTop = checkpoint.Position.Y - checkpoint.Size.Y / 2
				if root.Position.Y < plateTop - FALL_DISTANCE then
					humanoid.Health = 0
				end
			end
		end
	end
end)

local lastWin = {} -- [player] = time of their last win message
watchTag("Finish", function(part)
	part.Touched:Connect(function(hit)
		local character = characterFromHit(hit)
		local player = character and Players:GetPlayerFromCharacter(character)
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not (player and humanoid and humanoid.Health > 0) then
			return -- a player who was just reset can still tumble onto the finish; that isn't a win
		end
		local last = lastWin[player]
		if last and os.clock() - last < 10 then
			return
		end
		lastWin[player] = os.clock()
		winEvent:FireClient(player)
	end)
end)

-------------------------------------------------------------------------------
-- Players
-------------------------------------------------------------------------------

local function onPlayerAdded(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local stage = Instance.new("IntValue")
	stage.Name = "Stage"
	stage.Value = 1
	stage.Parent = stats
	stats.Parent = player

	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("HumanoidRootPart", 10)
		task.wait() -- let Roblox finish placing the character at the spawn first
		if player.Character == character then
			moveToCheckpoint(player)
		end
	end)

	local saved = loadStage(player)
	if player.Parent and saved > stage.Value then
		stage.Value = saved
		moveToCheckpoint(player) -- the character may have spawned while progress was loading
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

Players.PlayerRemoving:Connect(function(player)
	saveStage(player)
	lastWin[player] = nil
end)

game:BindToClose(function()
	local pending = 0
	for _, player in Players:GetPlayers() do
		pending += 1
		task.spawn(function()
			saveStage(player)
			pending -= 1
		end)
	end
	local started = os.clock()
	while pending > 0 and os.clock() - started < 20 do
		task.wait(0.1)
	end
end)
