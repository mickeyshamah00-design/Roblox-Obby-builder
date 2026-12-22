--[[
ObbyBuilder: builds a complete, themed obby into Workspace.Obby.

HOW TO RUN: use make_build.py, or send this whole file (plus the functions your plan needs from
ObbyObstacles.luau) to execute_luau, then add ONE build call at the very end:

	return ObbyBuilder.build({
		theme = "Classic",            -- a name from ObbyBuilder.THEMES, or a custom theme table
		turnEvery = 4,                -- turn right after this many stages (0 = one straight line)
		stages = {
			{ difficulty = 1, obstacles = { "jumps" } },
			{ difficulty = 1, obstacles = { "ballJumps" } },
			-- some types take options: { difficulty = 2, obstacles = { "trapPaths" }, options = { choices = 3 } },
			-- ...
		},
		replace = false,              -- true rebuilds over an existing Workspace.Obby (ask the user first)
		hideBaseplate = true,         -- false leaves the Baseplate visible
	})

The course turns right every few stages and climbs before each turn, so it winds up and around above
itself in open sky. Everything is placed in a local frame: X = forward, Y = up, Z = right.
]]

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")

local rgb = Color3.fromRGB
local V3 = Vector3.new

local ObbyBuilder = {}

-- Never themed, so players always read them the same way: red = instant reset,
-- black and white checkers = finish.
-- Checkpoint pads are white, and turn green for each player who reaches them (see ObbyHUD).
local KILL_COLOR = rgb(255, 25, 25)
local PAD_COLOR = rgb(255, 255, 255)
local FINISH_LIGHT = rgb(255, 255, 255)
local FINISH_DARK = rgb(20, 20, 25)

-- By difficulty 1..3, for a default character (WalkSpeed 16, JumpHeight 7.2).
local GAP = { 4, 6, 8 } -- empty space between platforms on flat jumps
local RISE = { 2, 3, 4 } -- height gained per rising jump
local PLATFORM = { 6, 5, 4 } -- size of single jump platforms

-- Height of walls above where the player stands. Characters pull themselves up onto edges, so they can get on
-- top of anything up to about 11 studs high. Keep this well above that.
local WALL_HEIGHT = 16
local HOP = { 3.5, 5, 6.5 } -- gap between small or oddly shaped platforms
local function pick(difficulty, easy, medium, hard)
	return difficulty == 1 and easy or difficulty == 2 and medium or hard
end
-- Every side climbs at least this much before the turn, so later laps pass well above earlier ones.
local SIDE_CLIMB = 10

ObbyBuilder.THEMES = {
	Classic = {
		platforms = { rgb(0, 120, 255), rgb(255, 150, 0), rgb(150, 60, 255), rgb(0, 185, 80), rgb(255, 80, 190), rgb(255, 215, 40), rgb(0, 200, 235) },
		openSky = true,
		lighting = { ClockTime = 14 },
	},
	Candy = {
		platforms = { rgb(255, 70, 180), rgb(60, 175, 255), rgb(185, 110, 255), rgb(255, 140, 80), rgb(255, 120, 215) },
		openSky = true,
		lighting = { ClockTime = 14 },
	},
	Space = {
		platforms = { rgb(140, 40, 255), rgb(0, 215, 225), rgb(255, 0, 200), rgb(30, 90, 255), rgb(170, 110, 255) },
		plate = rgb(150, 150, 190),
		lighting = { ClockTime = 0, Ambient = rgb(120, 110, 170), OutdoorAmbient = rgb(140, 130, 200) },
		sky = { StarCount = 5000, CelestialBodiesShown = false },
	},
	Lava = {
		platforms = { rgb(255, 120, 0), rgb(80, 68, 68), rgb(255, 180, 40), rgb(130, 60, 35), rgb(255, 150, 80) },
		material = Enum.Material.Slate,
		lighting = { ClockTime = 17.6, Ambient = rgb(120, 70, 50), OutdoorAmbient = rgb(150, 90, 70) },
	},
	Ocean = {
		platforms = { rgb(0, 150, 255), rgb(255, 135, 100), rgb(0, 210, 200), rgb(255, 200, 120), rgb(30, 80, 220) },
		openSky = true,
		lighting = { ClockTime = 13 },
	},
	Ice = {
		-- Not the Ice or Glacier materials: those are slippery.
		platforms = { rgb(90, 200, 255), rgb(170, 130, 255), rgb(40, 130, 255), rgb(120, 235, 255), rgb(110, 90, 230) },
		openSky = true,
		lighting = { ClockTime = 9 },
	},
}

-------------------------------------------------------------------------------
-- Building helpers
-------------------------------------------------------------------------------

local Build = {}
Build.__index = Build

-- Each stage has its own strong color, a lighter second tone, and a contrasting accent.
function Build:stageColor()
	local colors = self.theme.platforms
	return colors[(self.stageNumber - 1) % #colors + 1]
end

function Build:tone(i)
	local color = self:stageColor()
	return i % 2 == 0 and color:Lerp(Color3.new(1, 1, 1), 0.4) or color
end

function Build:accentColor()
	local colors = self.theme.platforms
	return colors[self.stageNumber % #colors + 1]
end

function Build:rainbow(i)
	local colors = self.theme.platforms
	return colors[(i - 1) % #colors + 1]
end

function Build:worldTop()
	return self.frame.Position.Y + self.cursor.Y
end

function Build:part(props)
	local p = Instance.new(props.className or "Part")
	p.Anchored = true
	p.Size = props.size
	p.CFrame = self.frame * props.cframe
	p.Color = props.color or self:stageColor()
	p.Material = props.material or self.theme.material or Enum.Material.SmoothPlastic
	if props.shape then
		p.Shape = props.shape
	end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Name = props.name or "Platform"
	p.Transparency = props.transparency or 0
	if props.canCollide == false then
		p.CanCollide = false
	end
	for _, tag in props.tags or {} do
		CollectionService:AddTag(p, tag)
	end
	for key, value in props.attributes or {} do
		p:SetAttribute(key, value)
	end
	p.Parent = self.stage
	self.partCount += 1
	return p
end

function Build:kill(props)
	props.color = KILL_COLOR
	props.material = Enum.Material.Neon
	props.name = props.name or "KillBrick"
	props.tags = props.tags or {}
	table.insert(props.tags, "KillBrick")
	return self:part(props)
end

-- The cursor is the far edge of the last walkable surface (X = far edge, Y = top).
-- step() puts a platform `gap` studs past it and moves the cursor to the new far edge.
-- opts.rise lifts it, opts.z shifts it sideways from the center line; other opts go to part().
function Build:step(gap, size, opts)
	opts = opts or {}
	local c = self.cursor
	local top = c.Y + (opts.rise or 0)
	opts.size = size
	opts.cframe = CFrame.new(c.X + gap + size.X / 2, top - size.Y / 2, opts.z or 0)
	local p = self:part(opts)
	self.cursor = V3(c.X + gap + size.X, top, 0)
	return p
end

-- A glowing red floor under a section.
function Build:lava(fromX, toX, topY)
	return self:kill({
		size = V3(toX - fromX, 1, 16),
		cframe = CFrame.new((fromX + toX) / 2, topY - 0.5, 0),
		name = "Lava",
	})
end

-- Places a part by the middle of its top face, measured from the cursor: x forward, top up, z right.
-- opts can also hold yaw, lean (sideways) and pitch (uphill) in degrees, and kill = true for red parts.
function Build:at(sizeX, sizeY, sizeZ, x, top, z, opts)
	opts = opts or {}
	opts.size = V3(sizeX, sizeY, sizeZ)
	opts.cframe = CFrame.new(self.cursor.X + x, self.cursor.Y + top, z)
		* CFrame.Angles(0, math.rad(opts.yaw or 0), 0)
		* CFrame.Angles(math.rad(opts.lean or 0), 0, 0)
		* CFrame.Angles(0, 0, math.rad(opts.pitch or 0))
		* CFrame.new(0, -sizeY / 2, 0)
	return opts.kill and self:kill(opts) or self:part(opts)
end

-- A flat round disc, placed the same way as Build:at.
function Build:disc(diameter, thickness, x, top, z, opts)
	opts = opts or {}
	opts.shape = Enum.PartType.Cylinder
	opts.size = V3(thickness, diameter, diameter)
	opts.cframe = CFrame.new(self.cursor.X + x, self.cursor.Y + top - thickness / 2, z) * CFrame.Angles(0, 0, math.rad(90))
	return opts.kill and self:kill(opts) or self:part(opts)
end

-- Moves the cursor to the far end of an obstacle.
function Build:go(x, up)
	self.cursor = V3(self.cursor.X + x, self.cursor.Y + (up or 0), 0)
end

function Build:beginStage(number, name)
	local stage = Instance.new("Model")
	stage.Name = name or string.format("Stage%02d", number)
	stage.Parent = self.model
	self.stage = stage
	self.stageNumber = number
end

-- A light plate with a dark rim, a white pad and an arrow toward the next obstacle.
-- On a turn, the plate is the corner.
function Build:checkpoint(number, turn)
	local half = 6
	local gap = number == 1 and 0 or 3
	local c = self.cursor
	self.frame *= CFrame.new(c.X + gap + half, c.Y, 0)
	if turn then
		self.frame *= CFrame.Angles(0, math.rad(-90), 0)
	end
	self.cursor = V3(half, 0, 0)

	self:part({
		size = V3(12, 1, 12),
		cframe = CFrame.new(0, -0.5, 0),
		color = self.theme.plate or rgb(205, 210, 225),
		material = Enum.Material.SmoothPlastic,
		name = "CheckpointPlate",
	})
	self:part({
		size = V3(12.8, 0.7, 12.8),
		cframe = CFrame.new(0, -0.65, 0),
		color = rgb(95, 100, 120),
		material = Enum.Material.SmoothPlastic,
		name = "CheckpointRim",
	})
	local pad = self:part({
		className = number == 1 and "SpawnLocation" or nil,
		size = V3(5, 0.3, 5),
		cframe = CFrame.new(0, 0.15, 0),
		color = PAD_COLOR,
		material = Enum.Material.Neon,
		name = "CheckpointPad",
	})
	if number == 1 then
		pad.Duration = 0 -- no force field bubble on spawn
	end
	local function bar(length, cframe)
		self:part({
			size = V3(length, 0.1, 0.5625),
			cframe = cframe,
			color = rgb(40, 45, 70),
			material = Enum.Material.SmoothPlastic,
			canCollide = false,
			name = "Arrow",
		})
	end
	bar(2.75, CFrame.new(-0.125, 0.32, 0))
	bar(1.875, CFrame.new(0.6875, 0.33, -0.625) * CFrame.Angles(0, math.rad(-45), 0))
	bar(1.875, CFrame.new(0.6875, 0.34, 0.625) * CFrame.Angles(0, math.rad(45), 0))
	-- The invisible trigger is only as deep as the pad, so clipping the front edge of the plate doesn't count.
	-- It is as wide as the plate, so nobody can run past a checkpoint without getting it.
	self:part({
		size = V3(5, 6, 12),
		cframe = CFrame.new(0, 3, 0),
		transparency = 1,
		canCollide = false,
		name = "Checkpoint",
		tags = { "Checkpoint" },
		attributes = { Stage = number },
	})
end

-- Colorful steps before a turn, only as many as this side still needs to climb.
function Build:climb(need)
	local count = math.ceil(need / 2.5)
	for i = 1, count do
		self:step(1.5, V3(4, 1, 8), { rise = need / count, color = self:tone(i), name = "ClimbStep" })
	end
end

-- A black and white checkered line across the end of the course: one white slab, with thin dark squares on it.
function Build:finish()
	local square, deep, wide = 2.5, 4, 8
	local startX, y = self.cursor.X + 3, self.cursor.Y
	self:step(3, V3(deep * square, 1, wide * square), {
		color = FINISH_LIGHT,
		material = Enum.Material.SmoothPlastic,
		name = "Finish",
		tags = { "Finish" },
	})
	for row = 1, deep do
		for column = 1, wide do
			if (row + column) % 2 == 0 then
				self:part({
					size = V3(square, 0.1, square),
					cframe = CFrame.new(startX + (row - 0.5) * square, y, (column - 0.5 - wide / 2) * square),
					color = FINISH_DARK,
					material = Enum.Material.SmoothPlastic,
					canCollide = false,
					name = "FinishSquare",
				})
			end
		end
	end
end

-------------------------------------------------------------------------------
-- Obstacles. Each starts at the cursor and leaves the cursor at its far end. d = difficulty 1..3.
-- Keep them short: a good stage is one clear idea that takes 5 to 10 seconds.
-------------------------------------------------------------------------------

local OBSTACLES = {}

local function jumpRow(b, d, extra)
	local s = PLATFORM[d]
	for i = 1, 3 + d do
		local opts = table.clone(extra or {})
		opts.z = i % 2 == 0 and 1.5 or -1.5 -- small zigzag, less than the platform width
		opts.color = b:tone(i)
		b:step(GAP[d], V3(s, 1, s), opts)
	end
end

function OBSTACLES.jumps(b, d)
	jumpRow(b, d)
end

function OBSTACLES.lavaJumps(b, d)
	local x, y = b.cursor.X, b.cursor.Y
	jumpRow(b, d)
	b:lava(x + 1, b.cursor.X, y - 5)
end

function OBSTACLES.risingJumps(b, d)
	local s = PLATFORM[d] + 1
	for i = 1, 3 + d do
		-- Jumping upward covers less distance, so these gaps are shorter than flat ones.
		b:step(({ 2, 4, 5 })[d], V3(s, 1, s), { rise = RISE[d], z = i % 2 == 0 and 1 or -1, color = b:tone(i) })
	end
end

function OBSTACLES.rainbowSteps(b, d)
	local colors = b.theme.platforms
	for i = 1, 5 do
		b:step(({ 1, 2, 3 })[d], V3(5, 1, 10 - d), {
			rise = ({ 1.5, 2, 2.5 })[d],
			color = colors[(i - 1) % #colors + 1],
		})
	end
end

function OBSTACLES.ballJumps(b, d)
	local size = ({ 7, 6, 5 })[d]
	for i = 1, 3 + d do
		b:step(d, V3(size, size, size), { shape = Enum.PartType.Ball, color = b:tone(i), name = "Ball" })
	end
end

function OBSTACLES.killBrickPath(b, d)
	local length = ({ 34, 34, 45 })[d]
	b:step(3, V3(length, 1, 8))
	local thickness = d == 1 and 1 or 2
	local height = 0.5 + 0.5 * d
	-- 11 apart, starting 11 in: a full jump (8.8 studs) always lands before the next strip.
	for x = b.cursor.X - length + 11, b.cursor.X - 5, 11 do
		b:kill({ size = V3(thickness, height, 8), cframe = CFrame.new(x, b.cursor.Y + height / 2, 0) })
	end
end

function OBSTACLES.stripedSlabs(b, d)
	local height = ({ 0.6, 1, 1.4 })[d]
	local width = ({ 9, 8, 6 })[d]
	for i = 1, 4 do
		-- A full jump covers 8.8 studs. The strip sits early on a long slab, so both a full jump
		-- across the gap and a full jump over the strip land on safe ground.
		b:step(({ 2, 3, 3 })[d], V3(12, 1, width), { color = b:tone(i) })
		b:kill({ size = V3(1, height, width), cframe = CFrame.new(b.cursor.X - 9, b.cursor.Y + height / 2, 0) })
	end
end

-- Three lanes of tiles; red ones reset you, and the safe lane moves over by at most one.
function OBSTACLES.safeTiles(b, d)
	local rows = 3 + d
	local spacing = d == 3 and 6 or 8
	local length = rows * spacing + 4
	b:step(3, V3(length, 1, 12))
	local startX = b.cursor.X - length
	local random = Random.new(b.stageNumber)
	local safe = 0
	for row = 1, rows do
		if row > 1 then -- the first row is always safe in the middle, where players land
			safe = math.clamp(safe + random:NextInteger(-1, 1), -1, 1)
		end
		local spare = nil
		if d == 1 then
			spare = safe == 1 and 0 or safe + 1
		end
		for lane = -1, 1 do
			if lane ~= safe and lane ~= spare then
				b:kill({
					size = V3(4, 0.3, 4),
					cframe = CFrame.new(startX + row * spacing - 1, b.cursor.Y + 0.15, lane * 4),
				})
			end
		end
	end
end

function OBSTACLES.hollowFrames(b, d)
	local bar = ({ 2, 1.5, 1.2 })[d]
	for i = 1, 4 do
		local x, y = b.cursor.X + d + 1, b.cursor.Y - 0.5
		local color = b:tone(i)
		for _, side in { -1, 1 } do
			local offset = side * (4 - bar / 2)
			b:part({ size = V3(8, 1, bar), cframe = CFrame.new(x + 4, y, offset), color = color, name = "Frame" })
			b:part({ size = V3(bar, 1, 8 - 2 * bar), cframe = CFrame.new(x + 4 + offset, y, 0), color = color, name = "Frame" })
		end
		b.cursor = V3(x + 8, b.cursor.Y, 0)
	end
end

function OBSTACLES.zigzagBeam(b, d)
	local w = ({ 2.5, 2, 1.5 })[d]
	local x, y = b.cursor.X, b.cursor.Y
	for i, z in { 0, 8, 0 } do
		b:part({ size = V3(10, 1, w), cframe = CFrame.new(x + 5, y - 0.5, z), name = "Beam" })
		if d >= 2 then
			-- Early on the beam, so a full jump over it still lands before the corner.
			b:kill({ size = V3(1, 1, w), cframe = CFrame.new(x + 4, y + 0.5, z) })
		end
		x += 10
		if i < 3 then
			b:part({ size = V3(w, 1, 8 + w), cframe = CFrame.new(x + w / 2, y - 0.5, 4), name = "Beam" })
			x += w
		end
	end
	b.cursor = V3(x, y, 0)
end

-- Low open-air walls to weave between, never a closed room.
function OBSTACLES.wallWeave(b, d)
	b:step(3, V3(34, 1, 14))
	local startX, y = b.cursor.X - 34, b.cursor.Y
	for i = 1, 4 do
		local side = i % 2 == 0 and 1 or -1
		b:part({
			size = V3(1, WALL_HEIGHT, 9),
			cframe = CFrame.new(startX + i * 7, y + WALL_HEIGHT / 2, side * 2.5),
			color = b:accentColor(),
			name = "Wall",
		})
		if d >= 2 and i < 4 then
			local h = d == 2 and 0.6 or 1.2
			b:kill({ size = V3(1, h, 14), cframe = CFrame.new(startX + i * 7 + 3.5, y + h / 2, 0) })
		end
	end
end

function OBSTACLES.lavaStones(b, d)
	local size = ({ 6, 5, 4 })[d]
	local gap = ({ 3, 4.5, 6 })[d]
	local x, y = b.cursor.X, b.cursor.Y
	for i = 1, 3 + d do
		local center = b.cursor.X + gap + size / 2
		-- Cylinders lie along X, so turn them to stand flat.
		b:part({
			shape = Enum.PartType.Cylinder,
			size = V3(3, size, size),
			cframe = CFrame.new(center, y - 1.5, i % 2 == 0 and 1.5 or -1.5) * CFrame.Angles(0, 0, math.rad(90)),
			color = b:tone(i),
			name = "Stone",
		})
		b.cursor = V3(center + size / 2, y, 0)
	end
	b:lava(x + 0.5, b.cursor.X + 2, y - 1.5)
end

function OBSTACLES.tightrope(b, d)
	local x, y = b.cursor.X, b.cursor.Y
	local length = ({ 18, 24, 30 })[d]
	b:step(0, V3(length, 1, ({ 2, 1.5, 1 })[d]), { name = "Tightrope" })
	b:lava(x + 1, x + length, y - 5)
end

function OBSTACLES.trussClimb(b, d)
	local height = ({ 10, 14, 18 })[d]
	b:step(2, V3(8, 1, 8))
	b:part({
		className = "TrussPart",
		size = V3(2, height, 2),
		cframe = CFrame.new(b.cursor.X - 1, b.cursor.Y + height / 2, 0),
		color = b:accentColor(),
		name = "Truss",
	})
	b:step(0, V3(8, 1, 8), { rise = height, color = b:tone(2) })
end

function OBSTACLES.spinner(b, d)
	local size = ({ 18, 20, 22 })[d]
	local x, y = b.cursor.X + 2 + size / 2, b.cursor.Y
	b:part({
		shape = Enum.PartType.Cylinder,
		size = V3(1, size, size),
		cframe = CFrame.new(x, y - 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)),
		name = "SpinnerFloor",
	})
	for i = 1, d == 3 and 2 or 1 do
		b:kill({
			size = V3(size - 2, 1, 1),
			cframe = CFrame.new(x, y + 1, 0) * CFrame.Angles(0, math.rad(90 * i), 0),
			name = "SpinnerBar",
			tags = { "Spinner" },
			attributes = { SpinSpeed = ({ 50, 75, 90 })[d] },
		})
	end
	b.cursor = V3(x + size / 2, y, 0)
end

function OBSTACLES.movingPlatform(b, d)
	local span = ({ 14, 18, 22 })[d]
	local x, y = b.cursor.X, b.cursor.Y
	b:part({
		size = V3(6, 1, 8),
		cframe = CFrame.new(x + 4, y - 0.5, 0),
		color = b:accentColor(),
		name = "MovingPlatform",
		tags = { "Mover" },
		attributes = {
			MoveOffset = b.frame:VectorToWorldSpace(V3(span - 8, 0, 0)),
			MoveTime = ({ 4, 3, 2.4 })[d],
		},
	})
	b:step(span, V3(6, 1, 8))
	b:lava(x + 1, x + span, y - 5)
end

function OBSTACLES.fadingJumps(b, d)
	jumpRow(b, d, {
		tags = { "Fading" },
		attributes = { FadeTime = ({ 1.2, 0.9, 0.6 })[d] },
		material = Enum.Material.Glass,
		transparency = 0.2,
		name = "FadingPlatform",
	})
end

function OBSTACLES.conveyor(b, d)
	b:step(3, V3(({ 20, 26, 32 })[d], 1, 8), {
		color = b:accentColor(),
		material = Enum.Material.DiamondPlate,
		name = "Conveyor",
		tags = { "Conveyor" },
		-- Pushes backward, well below a player's running speed of 16.
		attributes = { ConveyorVelocity = b.frame:VectorToWorldSpace(V3(-({ 6, 8, 10 })[d], 0, 0)) },
	})
end

-- One open-air wall in the way, with a narrow ledge around its side.
function OBSTACLES.wallLedge(b, d)
	local ledge = ({ 2.5, 2, 1.5 })[d]
	local length = ({ 14, 18, 22 })[d]
	b:step(2, V3(6, 1, 14))
	local x, y = b.cursor.X + length / 2, b.cursor.Y
	b:part({
		size = V3(length, WALL_HEIGHT + 1, 6),
		cframe = CFrame.new(x, y + (WALL_HEIGHT - 1) / 2, 0),
		color = b:accentColor(),
		name = "Wall",
	})
	b:part({ size = V3(length, 1, ledge), cframe = CFrame.new(x, y - 0.5, 3 + ledge / 2), color = b:tone(2), name = "Ledge" })
	b.cursor = V3(x + length / 2, y, 0)
	b:step(0, V3(6, 1, 14))
end

-- Rows of see-through doors. In each row one door lets players through and the others are solid.
function OBSTACLES.colorDoors(b, d)
	local rows = 1 + d
	local doors = d == 1 and 2 or 3
	local width = doors * 6 + 1
	local length = rows * 9 + 6
	b:step(3, V3(length, 1, width))
	local startX, y = b.cursor.X - length, b.cursor.Y
	local random = Random.new(b.stageNumber)
	local colors = b.theme.platforms
	for row = 1, rows do
		local x = startX + row * 9
		local open = random:NextInteger(1, doors)
		for i = 0, doors do
			b:part({ size = V3(1, 10, 1), cframe = CFrame.new(x, y + 5, i * 6 - doors * 3), color = b:accentColor(), name = "DoorFrame" })
		end
		b:part({
			size = V3(1, WALL_HEIGHT - 10, width),
			cframe = CFrame.new(x, y + (WALL_HEIGHT + 10) / 2, 0),
			color = b:accentColor(),
			name = "DoorFrame",
		})
		for i = 1, doors do
			b:part({
				size = V3(0.5, 10, 5),
				cframe = CFrame.new(x, y + 5, (i - 0.5) * 6 - doors * 3),
				color = colors[(row + i) % #colors + 1],
				transparency = 0.35,
				canCollide = i ~= open,
				name = "Door",
			})
		end
	end
end

function OBSTACLES.tiltedSlabs(b, d)
	local angle = ({ 14, 20, 27 })[d]
	local size = ({ 8, 7, 6 })[d]
	for i = 1, 3 + d do
		local x = b.cursor.X + d + 2 + size / 2
		-- Lean around the middle of the top, so every slab is at the same height along the center line.
		b:part({
			size = V3(size, 1, size + 2),
			cframe = CFrame.new(x, b.cursor.Y, 0) * CFrame.Angles(math.rad(i % 2 == 0 and angle or -angle), 0, 0) * CFrame.new(0, -0.5, 0),
			color = b:tone(i),
			name = "TiltedSlab",
		})
		b.cursor = V3(x + size / 2, b.cursor.Y, 0)
	end
end

-- Small ledges sticking out of one big wall. The other side stays open.
function OBSTACLES.wallHops(b, d)
	local startX, startY = b.cursor.X, b.cursor.Y
	local depth = ({ 5, 4, 3.5 })[d]
	for i = 1, 3 + d do
		b:step(({ 4, 5, 6 })[d], V3(5, 1, depth), {
			rise = ({ 1, 1.5, 2 })[d],
			z = 2.5 - depth / 2,
			color = b:tone(i),
			name = "Ledge",
		})
	end
	local bottom, top = startY - 5, b.cursor.Y + WALL_HEIGHT
	b:part({
		size = V3(b.cursor.X - startX - 2, top - bottom, 2),
		cframe = CFrame.new((startX + 2 + b.cursor.X) / 2, (top + bottom) / 2, 3.5),
		color = b:accentColor(),
		name = "Wall",
	})
end

-- A staircase that sweeps out to the left, away from the rest of the course, and back again.
function OBSTACLES.curvedStairs(b, d)
	local count = 9 + d
	local gap = ({ 0, 1, 2 })[d]
	local width = ({ 9, 7, 5 })[d]
	local rise = ({ 1, 1.25, 1.5 })[d]
	local pitch, sweep = 4, 10
	local x, y = b.cursor.X + 1.5, b.cursor.Y
	for i = 1, count do
		local t = (i - 0.5) / count
		local slope = -sweep * math.pi / (count * pitch) * math.cos(math.pi * t)
		b:part({
			size = V3(pitch * math.sqrt(1 + slope * slope) - gap, 1, width),
			cframe = CFrame.new(x + (i - 0.5) * pitch, y + i * rise - 0.5, -sweep * math.sin(math.pi * t))
				* CFrame.Angles(0, -math.atan(slope), 0),
			color = b:tone(i),
			name = "Step",
		})
	end
	b.cursor = V3(x + count * pitch, y + count * rise, 0)
end

function OBSTACLES.logHops(b, d)
	local thick = ({ 4, 3.5, 3 })[d]
	for i = 1, 4 + d do
		local x = b.cursor.X + ({ 1.5, 3, 4.5 })[d] + thick / 2
		-- Cylinders lie along X, so turn them to lie across the course.
		b:part({
			shape = Enum.PartType.Cylinder,
			size = V3(({ 12, 10, 8 })[d], thick, thick),
			cframe = CFrame.new(x, b.cursor.Y - thick / 2, 0) * CFrame.Angles(0, math.rad(90), 0),
			color = b:tone(i),
			name = "Log",
		})
		b.cursor = V3(x + thick / 2, b.cursor.Y, 0)
	end
end

-- Tall red poles in rows that take turns blocking the sides and the middle. Characters are about
-- 4 studs wide with their arms, so the openings stay at least 6 wide.
function OBSTACLES.redPillars(b, d)
	local rows = 2 + d
	local spacing = ({ 10, 9, 8 })[d]
	local thick = ({ 1.2, 1.6, 2 })[d]
	local length = rows * spacing + 6
	b:step(3, V3(length, 1, 18))
	local startX, y = b.cursor.X - length, b.cursor.Y
	for row = 1, rows do
		for _, z in row % 2 == 1 and { -4, 4 } or { -8, 0, 8 } do
			b:kill({
				shape = Enum.PartType.Cylinder,
				size = V3(9, thick, thick),
				cframe = CFrame.new(startX + row * spacing, y + 4.5, z) * CFrame.Angles(0, 0, math.rad(90)),
				name = "RedPillar",
			})
		end
	end
end

-- A winding path just above a red floor.
function OBSTACLES.redPath(b, d)
	local w = ({ 5, 4, 3 })[d]
	local lanes = ({ { 0, 5, 0 }, { 0, 5, -5, 0 }, { 0, 5, -5, 5, 0 } })[d]
	local startX, y = b.cursor.X + 2, b.cursor.Y
	local x = startX
	for i, z in lanes do
		b:part({ size = V3(10, 1, w), cframe = CFrame.new(x + 5, y - 0.5, z), name = "Path" })
		x += 10
		local nextZ = lanes[i + 1]
		if nextZ then
			b:part({
				size = V3(w, 1, math.abs(nextZ - z) + w),
				cframe = CFrame.new(x + w / 2, y - 0.5, (z + nextZ) / 2),
				name = "Path",
			})
			x += w
		end
	end
	b:lava(startX, x, y - 0.6)
	b.cursor = V3(x, y, 0)
end

-- Three rails over a red floor. Each red gate leaves one rail open, always next to the last open one.
function OBSTACLES.railSwitch(b, d)
	local w = ({ 2.5, 2, 1.5 })[d]
	local gates = 1 + d
	local length = gates * 12 + 8
	local x, y = b.cursor.X, b.cursor.Y
	for lane = -1, 1 do
		b:part({
			size = V3(length, 1, w),
			cframe = CFrame.new(x + length / 2, y - 0.5, lane * 5),
			color = b:tone(lane),
			name = "Rail",
		})
	end
	local random = Random.new(b.stageNumber)
	local open = 0
	for gate = 1, gates do
		open = open == 0 and (random:NextInteger(0, 1) * 2 - 1) or 0
		for lane = -1, 1 do
			if lane ~= open then
				b:kill({
					size = V3(1, WALL_HEIGHT, w),
					cframe = CFrame.new(x + gate * 12, y + WALL_HEIGHT / 2, lane * 5),
				})
			end
		end
	end
	b:lava(x + 1, x + length, y - 5)
	b.cursor = V3(x + length, y, 0)
	b:step(0, V3(5, 1, 14)) -- brings all three rails back together
end

function OBSTACLES.ringPipe(b, d)
	local thick = ({ 6, 5, 4 })[d]
	local length = ({ 34, 45, 45 })[d]
	local height = ({ 0.6, 0.9, 1.2 })[d]
	local x, y = b.cursor.X + 2, b.cursor.Y
	b:part({
		shape = Enum.PartType.Cylinder,
		size = V3(length, thick, thick),
		cframe = CFrame.new(x + length / 2, y - thick / 2, 0),
		name = "Pipe",
	})
	-- 11 apart, like killBrickPath, so a full jump always lands before the next ring.
	for ringX = 11, length - 5, 11 do
		b:kill({
			shape = Enum.PartType.Cylinder,
			size = V3(1, thick + 2 * height, thick + 2 * height),
			cframe = CFrame.new(x + ringX, y - thick / 2, 0),
			name = "RedRing",
		})
	end
	b.cursor = V3(x + length, y, 0)
end

-- Slabs that take turns having a red middle (pass on the side) and a red rim (land in the middle).
function OBSTACLES.redSquares(b, d)
	local size = 14
	local middle = ({ 4, 5, 6 })[d]
	local rim = ({ 1, 1.5, 2 })[d]
	for i = 1, 4 do
		b:step(({ 3, 3.5, 4 })[d], V3(size, 1, size), { color = b:tone(i) })
		local x, y = b.cursor.X - size / 2, b.cursor.Y + 0.15
		if i % 2 == 1 then
			b:kill({ size = V3(middle, 0.3, middle), cframe = CFrame.new(x, y, 0) })
		else
			for _, side in { -1, 1 } do
				local offset = side * (size - rim) / 2
				b:kill({ size = V3(rim, 0.3, size), cframe = CFrame.new(x + offset, y, 0) })
				b:kill({ size = V3(size - 2 * rim, 0.3, rim), cframe = CFrame.new(x, y, offset) })
			end
		end
	end
end

ObbyBuilder.OBSTACLES = OBSTACLES

-------------------------------------------------------------------------------
-- Main entry point
-------------------------------------------------------------------------------

local function obstacleNames()
	local names = {}
	for name in OBSTACLES do
		table.insert(names, name)
	end
	table.sort(names)
	return table.concat(names, ", ")
end

-- Finds stages on different laps that pass too close above each other.
local function tightSpots(model)
	local boxes = {}
	for _, stage in model:GetChildren() do
		local low, high = V3(math.huge, math.huge, math.huge), V3(-math.huge, -math.huge, -math.huge)
		for _, p in stage:GetChildren() do
			if p.Name ~= "Checkpoint" then
				local cf, half = p.CFrame, p.Size / 2
				local x, y, z = cf.XVector:Abs() * half.X, cf.YVector:Abs() * half.Y, cf.ZVector:Abs() * half.Z
				local extent = x + y + z
				low, high = low:Min(cf.Position - extent), high:Max(cf.Position + extent)
			end
		end
		table.insert(boxes, { name = stage.Name, low = low, high = high })
	end
	local found = {}
	for i = 1, #boxes do
		for j = i + 2, #boxes do
			local a, z = boxes[i], boxes[j]
			local overlapX = a.low.X < z.high.X and z.low.X < a.high.X
			local overlapZ = a.low.Z < z.high.Z and z.low.Z < a.high.Z
			if overlapX and overlapZ and z.low.Y - a.high.Y < 3 then
				table.insert(found, a.name .. "/" .. z.name)
			end
		end
	end
	return found
end

function ObbyBuilder.build(spec)
	assert(type(spec) == "table" and type(spec.stages) == "table" and #spec.stages > 0, "spec.stages must list at least one stage")
	local theme = spec.theme
	if type(theme) ~= "table" then
		theme = ObbyBuilder.THEMES[theme or "Classic"]
		assert(theme, "Unknown theme '" .. tostring(spec.theme) .. "'. Use a THEMES name or pass a theme table.")
	end
	assert(type(theme.platforms) == "table" and #theme.platforms >= 3, "A theme needs at least 3 platform colors")

	-- Check the whole plan first, so a typo never leaves a half-built obby.
	for i, stage in spec.stages do
		assert(type(stage.obstacles) == "table" and #stage.obstacles > 0, "Stage " .. i .. " has no obstacles")
		assert(stage.difficulty == 1 or stage.difficulty == 2 or stage.difficulty == 3, "Stage " .. i .. ": difficulty must be 1, 2 or 3")
		for _, name in stage.obstacles do
			assert(OBSTACLES[name], "Stage " .. i .. ": unknown obstacle '" .. tostring(name) .. "' (extra ones are in ObbyObstacles.luau). Known: " .. obstacleNames())
		end
	end

	local existing = workspace:FindFirstChild("Obby")
	assert(not existing or spec.replace, "Workspace already has an 'Obby'. Ask the user before rebuilding, then pass replace = true.")

	local origin = spec.origin or V3(0, 60, 0)
	local model = Instance.new("Model")
	model.Name = "Obby"
	local b = setmetatable({
		theme = theme,
		model = model,
		frame = CFrame.new(origin),
		cursor = Vector3.zero,
		partCount = 0,
		stageNumber = 1,
	}, Build)

	local turnEvery = spec.turnEvery or 4
	local count = #spec.stages
	local turns = 0
	local function isTurn(n)
		return turnEvery > 0 and n > 1 and n <= count and (n - 1) % turnEvery == 0
	end

	-- Built outside the game first, so an error here changes nothing in the place.
	local sideStart = b:worldTop()
	for i, stage in spec.stages do
		b:beginStage(i)
		b:checkpoint(i, isTurn(i))
		if isTurn(i) then
			turns += 1
			sideStart = b:worldTop()
		end
		for _, name in stage.obstacles do
			OBSTACLES[name](b, stage.difficulty, stage.options)
		end
		local need = SIDE_CLIMB - (b:worldTop() - sideStart)
		if isTurn(i + 1) and need > 0 then
			b:climb(need)
		end
	end
	b:beginStage(count + 1, "Finish")
	b:finish()

	local tight = tightSpots(model)
	if existing then
		existing:Destroy()
	end
	model.Parent = workspace
	workspace:SetAttribute("ObbyTotalStages", count)

	local function hideDecals(part)
		for _, child in part:GetChildren() do
			if child:IsA("Decal") then -- Texture is a kind of Decal
				child.Transparency = 1
			end
		end
	end

	-- Only stage 1 should spawn players.
	local disabledSpawns = {}
	for _, d in workspace:GetDescendants() do
		if d:IsA("SpawnLocation") and d.Enabled and not d:IsDescendantOf(model) then
			d.Enabled = false
			table.insert(disabledSpawns, d:GetFullName())
		end
	end

	-- Classic obbies float in open sky, so hide the template's floor and spawn (they aren't deleted).
	local hidden = {}
	if spec.hideBaseplate ~= false then
		for _, name in { "Baseplate", "SpawnLocation" } do
			local part = workspace:FindFirstChild(name)
			if part and part:IsA("BasePart") then
				part.Transparency = 1
				part.CanCollide = false
				part.CastShadow = false
				hideDecals(part)
				table.insert(hidden, name)
			end
		end
	end

	if spec.applyLighting ~= false then
		for property, value in theme.lighting or {} do
			Lighting[property] = value
		end
		-- openSky = Roblox's classic bright clouds in every direction, including below the course.
		-- Other themes keep the modern default sky, which follows the time of day.
		local sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
		for _, face in { "Bk", "Dn", "Ft", "Lf", "Rt", "Up" } do
			local default = face == "Up" and "6412503613" or face == "Dn" and "6444884785" or "6444884337"
			sky["Skybox" .. face] = theme.openSky and ("rbxasset://textures/sky/sky512_" .. face:lower() .. ".tex")
				or ("rbxassetid://" .. default)
		end
		sky.CelestialBodiesShown = not theme.openSky
		for property, value in theme.sky or {} do
			sky[property] = value
		end
		sky.Parent = Lighting
		local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
		if atmosphere and theme.openSky then
			atmosphere.Density = 0 -- otherwise the haze hides the clouds
			atmosphere.Haze = 0
		end
		-- A small saturation boost makes every color pop a little more.
		local boost = Lighting:FindFirstChild("ObbyColorBoost") or Instance.new("ColorCorrectionEffect")
		boost.Name = "ObbyColorBoost"
		boost.Saturation = theme.saturation or 0.15
		boost.Parent = Lighting
	end

	local cf, size = model:GetBoundingBox()
	return string.format(
		"Built %d stages + finish, %d parts, %d turns, climbs %d studs. Center %s, size %s. Hidden: %s. Turned off other spawns: %s. Stages passing too close: %s",
		count,
		b.partCount,
		turns,
		math.floor(b:worldTop() - origin.Y),
		tostring(cf.Position),
		tostring(size),
		#hidden > 0 and table.concat(hidden, ", ") or "nothing",
		#disabledSpawns > 0 and table.concat(disabledSpawns, ", ") or "none",
		#tight > 0 and table.concat(tight, ", ") or "none"
	)
end
