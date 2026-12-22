-- ObbyHUD: everything a player sees about their own progress.
--   * the "Stage 3 / 10" counter and the "YOU WIN!" banner
--   * checkpoint pads: white = not reached yet, green = reached (each player sees their own)
--   * the effect when you reach one: the pad turns green, a white square twists out and fades,
--     sparkles, a short ping, and the floating arrow moves on to the next checkpoint
--   * trampolines (parts tagged Bouncer)
-- Installed by the roblox-obby-builder skill as a LocalScript in StarterPlayer > StarterPlayerScripts.

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local WHITE = Color3.new(1, 1, 1)
local GREEN = Color3.fromRGB(75, 255, 45)
local DARK = Color3.fromRGB(20, 20, 40)

local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "ObbyHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function outline(label, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = thickness
	stroke.Color = DARK
	stroke.Parent = label
end

local function makeLabel(size, position, color)
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Size = size
	label.Position = position
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = color
	label.TextScaled = true
	outline(label, 3)
	local scale = Instance.new("UIScale")
	scale.Parent = label
	label.Parent = gui
	return label, scale
end

local stageLabel, stageScale = makeLabel(UDim2.fromOffset(240, 40), UDim2.new(0.5, 0, 0, 34), WHITE)
local winLabel, winScale = makeLabel(UDim2.fromScale(0.5, 0.18), UDim2.fromScale(0.5, 0.35), Color3.fromRGB(255, 210, 40))
winLabel.Text = "YOU WIN!"
winLabel.Visible = false

local function pop(scale)
	scale.Scale = 1.3
	TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

-- A short ping, heard by this player only.
local ping = Instance.new("AudioPlayer")
ping.Name = "CheckpointPing"
ping.Asset = "rbxasset://sounds/electronicpingshort.wav"
ping.Volume = 0.5
ping.Parent = gui
local output = Instance.new("AudioDeviceOutput")
output.Parent = gui
local wire = Instance.new("Wire")
wire.SourceInstance = ping
wire.TargetInstance = output
wire.Parent = gui

-- A soft two-note marimba sound on every reset, instead of Roblox's loud default one.
local resetNotes = {}
for i, pitch in { 1, 1.5 } do
	local note = Instance.new("AudioPlayer")
	note.Name = "ResetNote" .. i
	note.Asset = "rbxassetid://108443995904245"
	note.PlaybackSpeed = pitch
	note.Volume = 0.3
	note.Parent = gui
	local noteWire = Instance.new("Wire")
	noteWire.SourceInstance = note
	noteWire.TargetInstance = output
	noteWire.Parent = gui
	resetNotes[i] = note
end

local function onCharacter(character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid then
		return
	end
	humanoid.Died:Once(function()
		for i, note in resetNotes do
			task.delay((i - 1) * 0.12, function()
				note.TimePosition = 0
				note:Play()
			end)
		end
	end)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	local default = root and root:WaitForChild("Died", 10)
	if default then
		default.Volume = 0
	end
end
player.CharacterAdded:Connect(onCharacter)
if player.Character then
	task.spawn(onCharacter, player.Character)
end

-- The floating arrow above the next checkpoint.
local arrow = Instance.new("BillboardGui")
arrow.Name = "NextCheckpointArrow"
arrow.Size = UDim2.fromScale(4, 4) -- in studs
arrow.LightInfluence = 0
arrow.ResetOnSpawn = false
arrow.Enabled = false
local arrowText = Instance.new("TextLabel")
arrowText.Size = UDim2.fromScale(1, 1)
arrowText.BackgroundTransparency = 1
arrowText.Text = "▼"
arrowText.TextScaled = true
arrowText.TextColor3 = WHITE
outline(arrowText, 4)
arrowText.Parent = arrow
arrow.Parent = gui
RunService.RenderStepped:Connect(function()
	arrow.StudsOffsetWorldSpace = Vector3.new(0, 7 + math.sin(os.clock() * 4) * 0.6, 0)
end)

local stage = player:WaitForChild("leaderstats"):WaitForChild("Stage")
local pads = {} -- [stage number] = pad part
local finishPart = nil

local function refresh()
	local total = workspace:GetAttribute("ObbyTotalStages")
	stageLabel.Text = total and string.format("Stage %d / %d", stage.Value, total) or ("Stage " .. stage.Value)
	for number, pad in pads do
		pad.Color = number <= stage.Value and GREEN or WHITE
	end
	local target = pads[stage.Value + 1]
	if not target and total and stage.Value >= total then
		target = finishPart
	end
	arrow.Adornee = target
	arrow.Enabled = target ~= nil
end

local function celebrate(pad)
	-- A white square twists outward from under the pad and fades.
	local square = Instance.new("Part")
	square.Name = "CheckpointBurst"
	square.Anchored = true
	square.CanCollide = false
	square.CanTouch = false
	square.CanQuery = false
	square.CastShadow = false
	square.Material = Enum.Material.Neon
	square.Color = WHITE
	square.Size = Vector3.new(pad.Size.X, 0.1, pad.Size.Z)
	square.CFrame = pad.CFrame * CFrame.new(0, -0.05, 0)
	square.Parent = workspace
	local twist = TweenService:Create(square, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(pad.Size.X * 1.5, 0.1, pad.Size.Z * 1.5),
		CFrame = square.CFrame * CFrame.Angles(0, math.rad(135), 0),
		Transparency = 1,
	})
	twist.Completed:Once(function()
		square:Destroy()
	end)
	twist:Play()

	local sparkles = Instance.new("ParticleEmitter")
	sparkles.Enabled = false
	sparkles.Color = ColorSequence.new(GREEN, WHITE)
	sparkles.LightEmission = 1
	sparkles.Size = NumberSequence.new(0.6, 0)
	sparkles.Lifetime = NumberRange.new(0.5, 0.9)
	sparkles.Speed = NumberRange.new(8, 14)
	sparkles.SpreadAngle = Vector2.new(40, 40)
	sparkles.Acceleration = Vector3.new(0, -20, 0)
	sparkles.Parent = pad
	sparkles:Emit(24)
	task.delay(1.2, function()
		sparkles:Destroy()
	end)

	ping.TimePosition = 0
	ping:Play()
end

-- Pads and the finish can stream in later, so pick them up whenever they appear.
local function watchTag(tag, handler)
	for _, instance in CollectionService:GetTagged(tag) do
		task.spawn(handler, instance)
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(handler)
end

watchTag("Checkpoint", function(trigger)
	local pad = trigger.Parent and trigger.Parent:WaitForChild("CheckpointPad", 10)
	if pad then
		pads[trigger:GetAttribute("Stage")] = pad
		refresh()
	end
end)
watchTag("Finish", function(part)
	finishPart = part
	refresh()
end)

local previous = stage.Value
stage.Changed:Connect(function(value)
	refresh()
	pop(stageScale)
	if value == previous + 1 and pads[value] then
		celebrate(pads[value])
	end
	previous = value
end)
workspace:GetAttributeChangedSignal("ObbyTotalStages"):Connect(refresh)
refresh()

-- Trampolines: a part tagged Bouncer throws this player BounceHeight studs into the air.
local lastBounce = 0
RunService.Heartbeat:Connect(function()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (root and humanoid and humanoid.Health > 0) or os.clock() - lastBounce < 0.25 then
		return
	end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { character }
	local legs = humanoid.HipHeight > 0 and humanoid.HipHeight or 2
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -(root.Size.Y / 2 + legs + 0.8), 0), params)
	local velocity = root.AssemblyLinearVelocity
	if hit and CollectionService:HasTag(hit.Instance, "Bouncer") and velocity.Y < 5 then
		lastBounce = os.clock()
		local height = hit.Instance:GetAttribute("BounceHeight") or 20
		humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
		root.AssemblyLinearVelocity = Vector3.new(velocity.X, math.sqrt(2 * workspace.Gravity * height), velocity.Z)
	end
end)

ReplicatedStorage:WaitForChild("ObbyWin").OnClientEvent:Connect(function()
	winLabel.Visible = true
	pop(winScale)
	if finishPart then
		celebrate(finishPart)
	end
	task.delay(4, function()
		winLabel.Visible = false
	end)
end)
