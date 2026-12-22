-- ObbyMechanics: makes the moving obstacles move.
-- Installed by the roblox-obby-builder skill into ServerScriptService.
-- Works by tag, so any part with the tag behaves the same way:
--   Spinner   spins in place          attribute SpinSpeed (degrees per second, default 90)
--   Mover     slides back and forth   attributes MoveOffset (Vector3), MoveTime (seconds each way), MovePhase (0 to 1, where in the trip it starts)
--   Fading    fades away when stepped on, then comes back   attribute FadeTime (seconds)
--   Conveyor  pushes players along    attribute ConveyorVelocity (Vector3, studs per second)
--   Blinker   switches on and off     attributes BlinkOn, BlinkOff, BlinkDelay (seconds)
-- Trampolines (tag Bouncer, attribute BounceHeight) are in ObbyHUD, because a player's own device moves their character.

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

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

local function isCharacterPart(hit)
	local model = hit:FindFirstAncestorOfClass("Model")
	return model ~= nil and model:FindFirstChildOfClass("Humanoid") ~= nil
end

local spinners = {} -- [part] = true
local movers = {} -- [part] = { base = CFrame, start = number }
local blinkers = {} -- [part] = { transparency = number, solid = boolean }

watchTag("Spinner", function(part)
	spinners[part] = true
end)

watchTag("Mover", function(part)
	movers[part] = { base = part.CFrame, start = os.clock() }
end)

watchTag("Blinker", function(part)
	blinkers[part] = { transparency = part.Transparency, solid = part.CanCollide }
end)

watchTag("Conveyor", function(part)
	local function apply()
		-- An anchored part with a velocity carries whatever stands on it, without moving itself.
		part.AssemblyLinearVelocity = part:GetAttribute("ConveyorVelocity") or Vector3.new(-10, 0, 0)
	end
	apply()
	part:GetAttributeChangedSignal("ConveyorVelocity"):Connect(apply)
end)

watchTag("Fading", function(part)
	local busy = false
	local solidTransparency = part.Transparency
	part.Touched:Connect(function(hit)
		if busy or not isCharacterPart(hit) then
			return
		end
		busy = true
		local fadeTime = part:GetAttribute("FadeTime") or 1
		local fade = TweenService:Create(part, TweenInfo.new(fadeTime), { Transparency = 1 })
		fade:Play()
		fade.Completed:Wait()
		part.CanCollide = false
		task.wait(2.5)
		part.CanCollide = true
		part.Transparency = solidTransparency
		busy = false
	end)
end)

RunService.Heartbeat:Connect(function(dt)
	for part in spinners do
		if not part.Parent then
			spinners[part] = nil
			continue
		end
		local speed = math.rad(part:GetAttribute("SpinSpeed") or 90)
		part.CFrame *= CFrame.Angles(0, speed * dt, 0)
		part.AssemblyAngularVelocity = Vector3.new(0, speed, 0) -- so touches register as a moving part
	end

	local now = os.clock()
	for part, info in movers do
		if not part.Parent then
			movers[part] = nil
			continue
		end
		local offset = part:GetAttribute("MoveOffset") or Vector3.new(10, 0, 0)
		local period = (part:GetAttribute("MoveTime") or 3) * 2
		local phase = (now - info.start) * 2 * math.pi / period + 2 * math.pi * (part:GetAttribute("MovePhase") or 0)
		-- Smooth back-and-forth: 0 at the start, 1 at the far end.
		local alpha = (1 - math.cos(phase)) / 2
		local rate = (math.pi / period) * math.sin(phase)
		part.CFrame = info.base + offset * alpha
		-- Telling physics how fast it moves lets players standing on it ride along.
		part.AssemblyLinearVelocity = offset * rate
	end

	for part, info in blinkers do
		if not part.Parent then
			blinkers[part] = nil
			continue
		end
		local onTime = part:GetAttribute("BlinkOn") or 2
		local cycle = onTime + (part:GetAttribute("BlinkOff") or 2)
		local t = (now + (part:GetAttribute("BlinkDelay") or 0)) % cycle
		local on = t < onTime
		-- Half-faded for the last moment before it changes, as a warning.
		local changing = (on and onTime - t or cycle - t) < 0.4
		local state = (on and "on" or "off") .. (changing and "Changing" or "")
		if info.state ~= state then
			info.state = state
			part.CanTouch = on
			part.CanCollide = on and info.solid
			part.Transparency = changing and 0.6 or on and info.transparency or 0.92
		end
	end
end)
