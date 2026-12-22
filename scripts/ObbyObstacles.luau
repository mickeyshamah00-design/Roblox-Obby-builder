-- ObbyObstacles: 82 extra obstacles for ObbyBuilder.luau. Copy in only the ones your plan uses, just above the line
-- "ObbyBuilder.OBSTACLES = OBSTACLES". They use the helpers in ObbyBuilder (pick, HOP, b:at, b:disc, b:go, b:rainbow).
-- scripts/make_build.py does this for you and leaves out everything the plan doesn't need.

function OBSTACLES.lilyPads(b, d)
	local x = 0
	for i, size in { 10, 6, 8, 6, 7, 6 } do
		size -= d - 1
		x += HOP[d] - 0.5 + size / 2
		b:disc(size, 0.8, x, 0, i % 2 == 0 and 1.5 or -1.5, { color = b:tone(i), name = "LilyPad" })
		x += size / 2
	end
	b:go(x)
end

function OBSTACLES.palmTops(b, d)
	local size, x = pick(d, 10, 9, 8), 0
	for i = 1, 3 + d do
		x += HOP[d] - 0.5 + size / 2
		b:disc(size * 0.55, 1, x, 0.02, 0, { color = b:tone(i), name = "PalmTop" })
		for k = 0, 3 do
			b:at(size, 0.8, 1.7, x, 0, 0, { yaw = k * 45, color = b:tone(i), name = "PalmLeaf" })
		end
		b:disc(1.6, 9, x, -0.9, 0, { color = Color3.fromRGB(150, 90, 40), name = "Trunk" })
		x += size / 2
	end
	b:go(x)
end

function OBSTACLES.crossPads(b, d)
	local size, arm, x = pick(d, 9, 8, 7), pick(d, 3.5, 3, 2.5), 0
	for i = 1, 3 + d do
		x += HOP[d] + size / 2
		b:at(size, 1, arm, x, 0, 0, { color = b:tone(i), name = "Cross" })
		b:at(arm, 0.98, size, x, -0.01, 0, { color = b:tone(i), name = "Cross" })
		x += size / 2
	end
	b:go(x)
end

function OBSTACLES.triangleJumps(b, d)
	local long, half, x = pick(d, 8, 7, 6), pick(d, 5, 4.5, 4), 0
	for i = 1, 4 + d do
		x += d + 1 + long / 2
		local way = i % 2 == 0 and 1 or -1 -- the point faces forward, then backward
		for _, side in { -1, 1 } do
			b:part({
				className = "WedgePart",
				size = V3(1, half, long),
				cframe = CFrame.fromMatrix(
					V3(b.cursor.X + x, b.cursor.Y - 0.5, side * half / 2),
					V3(0, side * way, 0),
					V3(0, 0, side),
					V3(way, 0, 0)
				),
				color = b:tone(i),
				name = "Triangle",
			})
		end
		x += long / 2
	end
	b:go(x)
end

function OBSTACLES.flowerPads(b, d)
	local s, x = pick(d, 1, 0.9, 0.8), 0
	for i = 1, 3 + d do
		x += HOP[d] - 0.5 + 4.6 * s
		b:disc(4 * s, 1, x, 0, 0, { color = Color3.fromRGB(255, 215, 40), name = "FlowerMiddle" })
		for k = 0, 5 do
			local a = math.rad(k * 60)
			b:disc(3.6 * s, 0.9, x + 2.8 * s * math.cos(a), -0.05, 2.8 * s * math.sin(a), { color = b:tone(i), name = "Petal" })
		end
		x += 4.6 * s
	end
	b:go(x)
end

function OBSTACLES.pillPads(b, d)
	local w, long, x = pick(d, 4, 3.5, 3), pick(d, 6, 5, 4), 0
	for i = 1, 4 + d do
		local across = i % 2 == 1
		local reach = across and w / 2 or (long + w) / 2
		x += HOP[d] - 0.5 + reach
		b:at(across and w or long, 1, across and long or w, x, 0, 0, { color = b:tone(i), name = "Pill" })
		for _, side in { -1, 1 } do
			b:disc(w, 0.98, x + (across and 0 or side * long / 2), -0.01, across and side * long / 2 or 0, { color = b:tone(i), name = "Pill" })
		end
		x += reach
	end
	b:go(x)
end

function OBSTACLES.donutRings(b, d)
	local outer, bar, x = pick(d, 7, 6.5, 6), pick(d, 3, 2.5, 2), 0
	local r = outer - bar / 2
	for i = 1, 3 do
		x += HOP[d] + outer
		for k = 0, 7 do
			local a = math.rad(k * 45)
			b:at(bar, 1, outer * 0.829, x + r * math.cos(a), 0, r * math.sin(a), { yaw = -k * 45, color = b:tone(k + i), name = "Ring" })
		end
		if d >= 2 then -- one side is blocked, so pick the other
			b:at(1.2, 1.2, bar + 0.4, x, 1.2, i % 2 == 0 and r or -r, { kill = true })
		end
		x += outer
	end
	b:go(x)
end

function OBSTACLES.cupPlatforms(b, d)
	local depth, x = pick(d, 4.5, 4, 3.5), 0
	for i = 1, 4 + d do
		x += HOP[d] + depth / 2
		b:at(depth, 1, 6, x, 0, 0, { color = b:tone(i), name = "Cup" })
		for _, side in { -1, 1 } do
			b:at(depth, 1, 3.8, x, 1.06, side * 4.5, { lean = -35 * side, color = b:tone(i), name = "CupSide" })
		end
		x += depth / 2
	end
	b:go(x)
end

function OBSTACLES.tumbledCubes(b, d)
	local size, x = pick(d, 6, 5, 4.5), 0
	local random = Random.new(b.stageNumber)
	for i = 1, 5 do
		x += pick(d, 3, 4, 5) + size / 2
		b:at(size, size, size, x, i % 2 == 0 and 1.5 or 0, i % 2 == 0 and 1.5 or -1.5, {
			yaw = random:NextInteger(10, 80),
			color = b:tone(i),
			name = "Cube",
		})
		x += size / 2
	end
	b:go(x)
end

function OBSTACLES.tableHops(b, d)
	local x, rise = 0, pick(d, 2, 2.5, 3)
	for i = 1, 4 + d do
		x += pick(d, 3, 3.5, 4) + 1.75
		b:at(3.5, 1, 8, x, i * rise, 0, { color = b:rainbow(i), name = "Table" })
		for _, side in { -1, 1 } do
			b:at(3.5, 3, 1.2, x, i * rise - 1, side * 3.4, { color = b:rainbow(i), name = "TableLeg" })
		end
		x += 1.75
	end
	b:go(x, (4 + d) * rise)
end

function OBSTACLES.caterpillar(b, d)
	local size, pitch = pick(d, 6, 5.5, 5), pick(d, 3.6, 4, 4.4)
	local x = 1.5 + size / 2
	for i = 1, 10 do
		b:at(size, size, size, x, i % 2 == 0 and 0.4 or 0, math.sin(i * 0.7) * 1.2, {
			shape = Enum.PartType.Ball,
			color = b:tone(i),
			name = "Ball",
		})
		x += pitch
	end
	b:go(x - pitch + size / 2)
end

function OBSTACLES.scatteredPlanks(b, d)
	local random = Random.new(b.stageNumber)
	local x = pick(d, 5.5, 6.5, 7)
	for i = 1, 6 do
		b:at(8, 0.8, pick(d, 3, 2.5, 2), x, 0, i % 2 == 0 and 1.5 or -1.5, {
			yaw = random:NextInteger(20, 50) * (i % 2 == 0 and 1 or -1),
			color = b:tone(i),
			name = "Plank",
		})
		x += pick(d, 7.5, 8.5, 9.5)
	end
	b:go(x - pick(d, 7.5, 8.5, 9.5) + 3)
end

function OBSTACLES.diamondPads(b, d)
	local size, x = pick(d, 5, 4.3, 3.6), 0
	local reach = size * 0.707
	for i = 1, 4 + d do
		x += HOP[d] - 0.5 + reach
		b:at(size, 1, size, x, i, i % 2 == 0 and 1 or -1, { yaw = 45, color = b:tone(i), name = "Diamond" })
		x += reach
	end
	b:go(x, 4 + d)
end

function OBSTACLES.honeycomb(b, d)
	-- Hexagons in rows of two and three. One safe trail is planned first; the rest may be red.
	local size = 5
	local pitch = size + pick(d, 1.5, 2, 2.5)
	local random = Random.new(b.stageNumber)
	local x, safe = 2.5 + size / 2, 0
	for row = 1, 6 do
		safe += (safe >= 2 and -1) or (safe <= -2 and 1) or (random:NextInteger(0, 1) * 2 - 1)
		for _, k in row % 2 == 1 and { -1, 1 } or { -2, 0, 2 } do
			local red = k ~= safe and random:NextNumber() < pick(d, 0.4, 0.65, 0.9)
			for turn = 0, 2 do
				b:at(size, 1, size * 0.577, x, -0.01 * turn, k * pitch / 2, {
					yaw = turn * 60,
					kill = red,
					color = b:tone(row),
					name = red and "KillBrick" or "Hexagon",
				})
			end
		end
		x += pitch * 0.866
	end
	b:go(x - pitch * 0.866 + size / 2)
end

function OBSTACLES.roofHops(b, d)
	local lean, x = pick(d, 20, 26, 32), 0
	local a = math.rad(lean)
	for i = 1, 4 do
		x += pick(d, 3, 4.5, 6) + 4
		for _, side in { -1, 1 } do
			b:at(8, 1, 5, x, -2.5 * math.sin(a), side * 2.5 * math.cos(a), { lean = side * lean, color = b:tone(i), name = "Roof" })
		end
		x += 4
	end
	b:go(x)
end

function OBSTACLES.stepPyramids(b, d)
	local x, rise = 0, pick(d, 1.5, 2, 2.5)
	for i = 1, 3 do
		x += pick(d, 3, 4, 5) + 5.5
		for k, size in { 11, 7, 3.5 } do
			b:at(size, rise, size, x, (k - 1) * rise, 0, { color = b:tone(i + k), name = "Pyramid" })
		end
		x += 5.5
	end
	b:go(x)
end

function OBSTACLES.mushroomHops(b, d)
	local size, x, top = pick(d, 7, 6, 5), 0, 0
	for i, height in { 1, 3, 2, 4, 3 } do
		x += pick(d, 3, 4, 5) + size / 2
		top = height
		local z = i % 2 == 0 and 1.5 or -1.5
		b:disc(size, 1.4, x, top, z, { color = b:tone(i), name = "Mushroom" })
		b:disc(size * 0.35, 8, x, top - 1.4, z, { color = Color3.fromRGB(255, 235, 200), name = "Stem" })
		x += size / 2
	end
	b:go(x, top)
end

function OBSTACLES.heartPads(b, d)
	local size, x = pick(d, 5.5, 5, 4.4), 0
	for i = 1, 3 + d do
		x += HOP[d] - 1 + size * 0.707
		b:at(size, 1, size, x, 0, 0, { yaw = 45, color = b:tone(i), name = "Heart" })
		for _, side in { -1, 1 } do
			b:disc(size, 0.98, x + size * 0.354, -0.01, side * size * 0.354, { color = b:tone(i), name = "Heart" })
		end
		x += size * 0.854
	end
	b:go(x)
end

function OBSTACLES.shrinkingPads(b, d)
	local x = 0
	for i = 0, 6 do
		local size = 9 - i * pick(d, 0.7, 0.85, 1)
		x += HOP[d] - 0.5 + size / 2
		b:at(size, 1, size, x, 0, 0, { color = b:rainbow(i), name = "Platform" })
		x += size / 2
	end
	b:go(x)
end

function OBSTACLES.sideToSide(b, d)
	local size, side, pitch = pick(d, 6, 5, 4.5), 5, pick(d, 7, 8, 8)
	local x = 3 + size / 2
	for i = 1, 6 do
		b:at(size, 1, size, x, 0, i % 2 == 0 and side or -side, { color = b:tone(i), name = "Platform" })
		x += pitch
	end
	b:go(x - pitch + size / 2)
end

function OBSTACLES.postHops(b, d)
	local size, x = pick(d, 4, 3.5, 3), 0
	for i, top in { 0, 1.5, 3, 1.5, 3, 4.5 } do
		x += pick(d, 3, 4, 5) + size / 2
		b:at(size, 14, size, x, top, i % 2 == 0 and 1.5 or -1.5, { color = b:tone(i), name = "Post" })
		x += size / 2
	end
	b:go(x, 4.5)
end

function OBSTACLES.dominoTops(b, d)
	local thick, x = pick(d, 2.4, 2.1, 1.8), 0
	for i = 1, 7 do
		x += pick(d, 3, 4, 5) + thick / 2
		b:at(thick, 10, 7, x, 0, 0, { color = b:rainbow(i), name = "Domino" })
		x += thick / 2
	end
	b:go(x)
end

function OBSTACLES.tetrisPath(b, d)
	local cell, x = pick(d, 4, 3.6, 3.2), 0
	local shapes = {
		{ { 0, 0 }, { 1, 0 }, { 1, 1 }, { 2, 1 } },
		{ { 0, 1 }, { 1, 1 }, { 1, 0 }, { 2, 0 } },
		{ { 0, 0 }, { 1, 0 }, { 1, -1 }, { 2, -1 } },
		{ { 0, -1 }, { 0, 0 }, { 1, 0 }, { 2, 0 } },
	}
	for i, cells in shapes do
		x += pick(d, 3, 4.5, 6)
		for _, c in cells do
			b:at(cell, 1, cell, x + (c[1] + 0.5) * cell, 0, c[2] * cell, { color = b:rainbow(i), name = "Tetris" })
		end
		x += 3 * cell
	end
	b:go(x)
end

function OBSTACLES.beamHops(b, d)
	local x = 0
	for i = 1, 5 do
		x += pick(d, 3.5, 5, 6) + 4
		b:at(8, 1, pick(d, 2.2, 1.7, 1.3), x, 0, i % 2 == 0 and 1 or -1, { color = b:tone(i), name = "Beam" })
		x += 4
	end
	b:go(x)
end

function OBSTACLES.hillRun(b, d)
	local a = math.rad(pick(d, 22, 27, 32))
	local long, x = 8, 1
	local run, rise = long * math.cos(a), long * math.sin(a)
	for i = 1, 3 do
		b:at(long + 0.4, 1, 9 - d, x + run / 2, rise / 2, 0, { pitch = math.deg(a), color = b:tone(i), name = "Hill" })
		b:at(long + 0.4, 1, 9 - d, x + run * 1.5, rise / 2, 0, { pitch = -math.deg(a), color = b:tone(i), name = "Hill" })
		x += 2 * run
		if d >= 2 and i < 3 then
			b:at(1.2, 1.4, 9 - d, x, 1, 0, { kill = true })
		end
	end
	b:go(x)
end

function OBSTACLES.curvyRoad(b, d)
	local count, pitch, width = 15, 3, pick(d, 5.5, 4.5, 3.8)
	for i = 1, count do
		local t = (i - 0.5) / count
		local slope = 5 * 2 * math.pi / (count * pitch) * math.cos(2 * math.pi * t)
		local x, z, yaw = 1.5 + (i - 0.5) * pitch, 5 * math.sin(2 * math.pi * t), -math.deg(math.atan(slope))
		b:at(pitch * math.sqrt(1 + slope * slope) + 0.8, 1, width, x, -0.01 * (i % 2), z, { yaw = yaw, color = b:tone(1), name = "Road" })
		if i == 5 or i == 9 or i == 13 then
			b:at(1, pick(d, 0.5, 0.8, 1.1), width, x, pick(d, 0.5, 0.8, 1.1), z, { yaw = yaw, kill = true })
		end
	end
	b:go(1.5 + count * pitch)
end

function OBSTACLES.hourglassPath(b, d)
	local x = 2
	for i = 1, 4 do
		b:at(6, 1, 9, x + 3, 0, 0, { color = b:tone(1), name = "Platform" })
		if d >= 2 and i > 1 and i < 4 then
			b:at(1, 0.4 * d, 9, x + 3, 0.4 * d, 0, { kill = true })
		end
		x += 6
		if i < 4 then
			b:at(8, 1, pick(d, 2.4, 1.8, 1.3), x + 4, 0, 0, { color = b:tone(2), name = "Beam" })
			x += 8
		end
	end
	b:go(x)
end

function OBSTACLES.chevronSteps(b, d)
	local gap, x = pick(d, 3, 4.5, 6), 0
	for i = 1, 6 do
		x += gap + 1.5
		for _, side in { -1, 1 } do
			b:at(2.6, 1, 6.5, x - 1.6, i * 0.5 - (side + 1) * 0.01, side * 2.6, { yaw = side * 35, color = b:rainbow(i), name = "Chevron" })
		end
		x += 1.5
	end
	b:go(x, 3)
end

function OBSTACLES.checkerJumps(b, d)
	local size, x = pick(d, 6, 5.5, 5), 0
	for row = 1, 6 do
		x += pick(d, 2, 3.5, 5) + size / 2
		for _, k in row % 2 == 1 and { 0 } or { -1, 1 } do
			b:at(size, 1, size, x, 0, k * size, { color = b:tone(row), name = "Checker" })
		end
		x += size / 2
	end
	b:go(x)
end

function OBSTACLES.wireGrid(b, d)
	local w, pitch = pick(d, 1.6, 1.3, 1), 6
	for _, z in { -5, 0, 5 } do
		b:at(6 * pitch + w, 1, w, 2 + 3 * pitch + w / 2, 0, z, { color = b:tone(1), name = "Wire" })
	end
	for i = 0, 6 do
		b:at(w, 0.98, 10 + w, 2 + i * pitch + w / 2, -0.01, 0, { color = b:tone(2), name = "Wire" })
		if d >= 2 and i > 1 and i < 6 then -- a red block on one crossing; go around it
			b:at(1.4, 2, 1.4, 2 + i * pitch + w / 2, 2, ({ 0, 5, 0, -5 })[i % 4 + 1], { kill = true })
		end
	end
	b:go(2 + 6 * pitch + w)
end

function OBSTACLES.swissFloor(b, d)
	local hole, x = pick(d, 5, 6, 7), 2
	for row = 1, 5 do
		b:at(3, 1, 14, x + 1.5, 0, 0, { color = b:tone(1), name = "Floor" })
		x += 3
		if row < 5 then
			for _, z in row % 2 == 1 and { -3.5, 3.5 } or { -6, 0, 6 } do
				b:at(hole, 1, pick(d, 2, 1.6, 1.3), x + hole / 2, 0, z, { color = b:tone(2), name = "Floor" })
			end
			x += hole
		end
	end
	b:go(x)
end

function OBSTACLES.slatBridge(b, d)
	local x, gap = 1.5, pick(d, 1.2, 1.6, 2)
	for i = 1, 14 do
		if not (d >= 2 and i % 4 == 0) then -- missing slats make a bigger jump
			b:at(1.7, 0.7, 7, x + 0.85, 0, 0, { color = b:rainbow(i), name = "Slat" })
		end
		x += 1.7 + gap
	end
	b:go(x - gap)
end

function OBSTACLES.crossBeams(b, d)
	local x, reach = 0, 12 * math.cos(math.rad(35))
	for i = 1, 3 do
		x += pick(d, 2, 3.5, 5) + reach / 2
		for _, side in { -1, 1 } do
			b:at(12, 1, pick(d, 2.2, 1.8, 1.4), x, -0.01 * side, 0, { yaw = side * 35, color = b:tone(i + (side + 1) / 2), name = "Beam" })
		end
		x += reach / 2
	end
	b:go(x)
end

function OBSTACLES.snakeBeam(b, d)
	local count, pitch = 18, 2.2
	for i = 1, count do
		local t = (i - 0.5) / count
		local slope = 3.5 * 4 * math.pi / (count * pitch) * math.cos(4 * math.pi * t)
		b:at(pitch * math.sqrt(1 + slope * slope) + 0.5, 1, pick(d, 2, 1.6, 1.3), (i - 0.5) * pitch, -0.01 * (i % 2), 3.5 * math.sin(4 * math.pi * t), {
			yaw = -math.deg(math.atan(slope)),
			color = b:tone(1),
			name = "Beam",
		})
	end
	b:go(count * pitch)
end

function OBSTACLES.splitPath(b, d)
	-- Left: a thin beam with red bumps. Right: small platforms. Both lead to the same place.
	local gap, x = HOP[d], 8
	b:at(6, 1, 14, 5, 0, 0, { color = b:tone(1), name = "Platform" })
	local long = 4 * gap + 12
	for i = 1, 3 do
		b:at(4, 1, 4, x + i * gap + (i - 0.5) * 4, 0, 4.5, { color = b:tone(2), name = "Platform" })
	end
	b:at(long, 1, pick(d, 2.4, 2, 1.6), x + long / 2, 0, -4.5, { color = b:tone(2), name = "Beam" })
	for _, at in { 0.35, 0.75 } do
		b:at(1, 0.8, 2.4, x + long * at, 0.8, -4.5, { kill = true })
	end
	b:at(6, 1, 14, x + long + 3, 0, 0, { color = b:tone(1), name = "Platform" })
	b:go(x + long + 6)
end

function OBSTACLES.ropeBridge(b, d)
	local count, pitch = 13, pick(d, 2.4, 3, 3.6)
	for i = 1, count do
		local x, top = 1 + (i - 0.5) * pitch, -3 * math.sin(math.pi * (i - 0.5) / count)
		if not (d >= 2 and i == 5 or d == 3 and i == 9) then
			b:at(1.9, 0.5, 6, x, top, 0, { color = Color3.fromRGB(190, 120, 60), name = "Plank" })
		end
		for _, z in { -3, 3 } do
			b:at(pitch + 0.2, 0.25, 0.25, x, top + 3, z, { color = b:tone(1), canCollide = false, name = "Rope" })
			b:at(0.25, 3.2, 0.25, x, top + 3, z, { color = b:tone(1), canCollide = false, name = "Rope" })
		end
	end
	b:go(1 + count * pitch)
end

function OBSTACLES.brokenLanes(b, d)
	local gap, w, x = pick(d, 0, 1.5, 3), pick(d, 3, 2.6, 2.2), 2
	for i, lane in { 0, 1, 0, -1, 0 } do
		b:at(9, 1, w, x + 4.5, 0, lane * 5, { color = b:rainbow(lane + 1), name = "Lane" })
		if i > 1 and i < 5 then -- a dead end on another lane
			local other = lane == 0 and (i == 3 and 1 or -1) or -lane
			b:at(4, 1, w, x + 3, 0, other * 5, { color = b:rainbow(other + 1), name = "Lane" })
		end
		x += 9 + gap
	end
	b:go(x - gap)
end

function OBSTACLES.glassPath(b, d)
	local w, x = pick(d, 5, 4, 3.4), 1
	local lanes = { 0, 5, 0, -5, 0 }
	local look = { material = Enum.Material.Glass, transparency = pick(d, 0.75, 0.83, 0.9), name = "GlassPath" }
	for i, z in lanes do
		b:at(6, 0.6, w, x + 3, 0, z, table.clone(look))
		x += 6
		if lanes[i + 1] then
			b:at(w, 0.6, 5 + w, x + w / 2, 0, (z + lanes[i + 1]) / 2, table.clone(look))
			x += w
		end
	end
	b:go(x)
end

function OBSTACLES.glassBridge(b, d)
	-- In every pair, one tile holds and the other one lets you fall.
	local random = Random.new(b.stageNumber)
	local x = 0
	for _ = 1, 3 + d do
		x += pick(d, 3, 3.5, 4) + 2.5
		local solid = random:NextInteger(0, 1) * 2 - 1
		for _, side in { -1, 1 } do
			b:at(5, 0.5, 5, x, 0, side * 3.3, {
				material = Enum.Material.Glass,
				transparency = 0.35,
				canCollide = side == solid,
				name = "GlassTile",
			})
		end
		x += 2.5
	end
	b:go(x)
end

function OBSTACLES.pianoKeys(b, d)
	for i = 1, 14 do
		b:at(2.9, 1, 13, 2 + (i - 0.5) * 3, 0, 0, { color = b:tone(i), name = "PianoKey" })
	end
	local long = pick(d, 7, 8, 9)
	for i = 1, 4 do
		b:at(1.4, 1.2, long, 2 + 12 + (i - 1) * 8, 1.2, (i % 2 == 0 and 1 or -1) * (13 - long) / 2, { kill = true })
	end
	b:go(44)
end

function OBSTACLES.twinLadders(b, d)
	-- Two columns of steps; each side has pieces missing, so players keep switching.
	local w, side, x, top = pick(d, 6, 5, 4), pick(d, 4, 4, 4.3), 1.5, 0
	for section = 1, 4 do
		for i = 1, 3 do
			top += 1.25
			b:at(1.9, 0.7, w, x + 0.95, top, section % 2 == 0 and side or -side, { color = b:rainbow(section), name = "Step" })
			x += pick(d, 2.5, 3, 3.5)
		end
	end
	b:go(x, top)
end

function OBSTACLES.spiralTower(b, d)
	-- One and a half turns up around a pole. Steps above are 12 studs higher, so there is always headroom.
	local r, cx, steps = 7, 11.5, 18
	b:disc(6, steps + WALL_HEIGHT + 5, cx, steps + WALL_HEIGHT, 0, { color = b:accentColor(), name = "Pole" })
	for i = 1, steps do
		local a = math.rad(180 + (i - 1) * 540 / (steps - 1))
		b:at(5, 0.6, pick(d, 3.6, 3, 2.4), cx + r * math.cos(a), i, r * math.sin(a), {
			yaw = -math.deg(a),
			color = b:rainbow(i),
			name = "Step",
		})
	end
	b:go(cx + r + 2.5, steps)
end

function OBSTACLES.towerWrap(b, d)
	-- Blocks sticking out of a tower: around the front, along the side and to the back.
	local size, rise, cx = pick(d, 3.6, 3.2, 2.8), pick(d, 1, 1.5, 2), 11.5
	local top = 6 * rise
	b:at(12, top + WALL_HEIGHT + 5, 12, cx, top + WALL_HEIGHT, 0, { color = b:tone(2), name = "Wall" })
	for i, p in { { -7.6, 1 }, { -7.6, 7.6 }, { -2.5, 7.6 }, { 2.6, 7.6 }, { 7.6, 7.6 }, { 7.6, 1 } } do
		b:at(size, size, size, cx + p[1], i * rise, p[2], { color = b:accentColor(), name = "Ledge" })
	end
	b:go(cx + 7.6 + size / 2, top)
end

function OBSTACLES.rainbowSlide(b, d)
	local x = 1.5
	for i = 1, 5 do
		b:at(3, 1, 12, x + 1.5, i * 2, 0, { color = b:tone(i), name = "Step" })
		x += 3.5
	end
	b:at(5, 1, 12, x + 2, 10, 0, { color = b:tone(1), name = "Platform" })
	x += 4.5
	local a = math.rad(35)
	local long = 10 / math.sin(a)
	local run = long * math.cos(a)
	for lane = -2, 2 do
		b:at(long, 1, 2.4, x + run / 2, 5, lane * 2.4, { pitch = -35, color = b:rainbow(lane + 3), name = "Slide" })
	end
	-- Red blocks leave part of the slide open: first one side, then the other.
	local red = pick(d, 5, 6, 7)
	for i, at in { 0.45, 0.8 } do
		b:at(1, 1.6, red, x + run * at, 10 * (1 - at) + 1.4, (i % 2 == 0 and 1 or -1) * (12 - red) / 2, { kill = true })
	end
	b:at(5, 1, 12, x + run + 2.3, 0, 0, { color = b:tone(1), name = "Platform" })
	b:go(x + run + 4.8)
end

function OBSTACLES.trussTower(b, d)
	-- Climb, walk a thin beam, climb again.
	local height, long, x, top = pick(d, 8, 10, 12), pick(d, 10, 13, 16), 2, 0
	b:at(7, 1, 7, x + 3.5, 0, 0, { color = b:tone(1), name = "Platform" })
	x += 7
	for i = 1, 2 do
		b:at(2, height, 2, x - 1, top + height, 0, { className = "TrussPart", color = b:accentColor(), name = "Truss" })
		top += height
		if i == 1 then
			b:at(long, 1, pick(d, 2.4, 1.8, 1.4), x + long / 2, top, 0, { color = b:tone(2), name = "Beam" })
			x += long
			b:at(5, 1, 7, x + 2.5, top, 0, { color = b:tone(1), name = "Platform" })
			x += 5
		end
	end
	b:at(7, 1, 7, x + 3.5, top, 0, { color = b:tone(1), name = "Platform" })
	b:go(x + 7, top)
end

function OBSTACLES.trussHops(b, d)
	-- Towers with a ladder on the front: jump from the top of one onto the ladder of the next.
	local rise, x = pick(d, 8, 10, 12), 0
	for i = 1, 3 do
		x += pick(d, 3, 4, 5)
		for _, z in { -1, 1 } do
			b:at(2, rise + 6, 2, x + 1, i * rise, z, { className = "TrussPart", color = b:accentColor(), name = "Truss" })
		end
		b:at(5, rise + 6, 6, x + 4.5, i * rise, 0, { color = b:tone(i), name = "Tower" })
		x += 7
	end
	b:go(x, 3 * rise)
end

function OBSTACLES.giantSteps(b, d)
	local rise = pick(d, 4, 5, 6)
	for i = 1, 4 do
		b:at(6, rise + 1, 9, 1.5 + (i - 0.5) * 6, i * rise, 0, { color = b:tone(i), name = "Step" })
	end
	b:go(25.5, 4 * rise)
end

function OBSTACLES.cubePile(b, d)
	local random = Random.new(b.stageNumber)
	local rise, pitch = pick(d, 2.5, 3, 3.5), pick(d, 4.7, 5.5, 6.5)
	local x = 1.5 + 2.25
	for i, level in { 0, 1, 2, 3, 2, 1 } do
		for k = -1, 1 do
			local top = level * rise - (k == 0 and 0 or random:NextInteger(0, 1) * 1.5)
			b:at(4.5, 4.5, 4.5, x, top, k * 4.7, { yaw = random:NextInteger(-8, 8), color = b:tone(i + k), name = "Cube" })
		end
		x += pitch
	end
	b:go(x - pitch + 2.25, rise)
end

function OBSTACLES.canyonSteps(b, d)
	local x, drop = 0, 2
	for i, level in { 0, 1, 2, 3, 3, 2, 1, 0 } do
		x += pick(d, 2, 3.5, 5) + 2
		b:at(4, 1, pick(d, 9, 8, 7), x, -level * drop, 0, { color = b:rainbow(level + 1), name = "Step" })
		x += 2
	end
	b:lava(b.cursor.X + 2, b.cursor.X + x - 1, b.cursor.Y - 9.5)
	b:go(x)
end

function OBSTACLES.leapOfFaith(b, d)
	-- Climb up, then drop onto the pad in the middle of the red square.
	local x, size = 1.5, pick(d, 10, 8, 6.5)
	for i = 1, 5 do
		b:at(3.5, 1, 8, x + 1.75, i * 2.4, 0, { color = b:tone(i), name = "Step" })
		x += 4.5
	end
	b:at(5, 1, 8, x + 2, 12, 0, { color = b:tone(1), name = "Platform" })
	x += 4.5 + 4 + size / 2 + 3
	b:at(size, 1.4, size, x, 0, 0, { color = b:accentColor(), name = "LandingPad" })
	for _, side in { -1, 1 } do
		b:at(3, 1, size + 6, x + side * (size + 3) / 2, -0.8, 0, { kill = true })
		b:at(size, 1, 3, x, -0.8, side * (size + 3) / 2, { kill = true })
	end
	b:go(x + size / 2 + 3)
end

function OBSTACLES.boxHurdles(b, d)
	b:at(38, 1, 10, 21, 0, 0, { color = b:tone(1), name = "Platform" })
	for i = 1, 3 do
		local height = pick(d, 3, 4, 5) + (i - 2) * 0.7
		b:at(2.5, height, 10, 1 + i * 10, height, 0, { color = b:rainbow(i), name = "Hurdle" })
		if d >= 2 then -- a red strip right behind it, so jump from the top
			b:at(1.5, 0.4, 10, 3.5 + i * 10, 0.4, 0, { kill = true })
		end
	end
	b:go(40)
end

function OBSTACLES.pipeClimb(b, d)
	local x, rise = 0, pick(d, 2, 2.6, 3.2)
	for i = 1, 6 do
		x += pick(d, 2.5, 3.2, 4) + 1.5
		b:part({
			shape = Enum.PartType.Cylinder,
			size = V3(8, 3, 3),
			cframe = CFrame.new(b.cursor.X + x, b.cursor.Y + i * rise - 1.5, 0) * CFrame.Angles(0, math.rad(90), 0),
			color = b:tone(1),
			name = "Pipe",
		})
		for _, side in { -1, 1 } do
			b:at(3.6, 3.6, 2.5, x, i * rise + 0.3, side * 5, { color = b:tone(2), name = "PipeEnd" })
		end
		x += 1.5
	end
	b:go(x, 6 * rise)
end

function OBSTACLES.redCrosses(b, d)
	b:at(40, 1, 11, 22, 0, 0, { color = b:tone(1), name = "Platform" })
	local height = pick(d, 0.5, 0.8, 1.1)
	for i = 1, 3 do
		for _, side in { -1, 1 } do
			b:at(1, height, 13, 1.5 + i * 11, height, 0, { yaw = side * 32, kill = true })
		end
	end
	b:go(42)
end

function OBSTACLES.redDots(b, d)
	b:at(40, 1, 13, 22, 0, 0, { color = b:tone(1), name = "Platform" })
	local size = pick(d, 3, 3.6, 4.2)
	for row = 1, 5 do
		for _, z in row % 2 == 1 and { -4, 4 } or { 0 } do
			b:disc(size, 0.3, 5 + row * 6.5, 0.3, z, { kill = true })
		end
	end
	b:go(42)
end

function OBSTACLES.lowRedBars(b, d)
	-- Jump the bars on the floor, but don't jump under the ones in the air.
	b:at(48, 1, 10, 26, 0, 0, { color = b:tone(1), name = "Platform" })
	for i = 1, 4 do
		local x = 2 + i * 10.5
		if i % 2 == 1 then
			b:at(1, pick(d, 0.6, 1, 1.4), 10, x, pick(d, 0.6, 1, 1.4), 0, { kill = true })
		else
			local under = pick(d, 9, 8.4, 7.8)
			b:at(1.5, 1.2, 10, x, under + 1.2, 0, { kill = true })
			for _, side in { -1, 1 } do
				b:at(1.5, under + 1.2, 0.8, x, under + 1.2, side * 5.4, { color = b:accentColor(), name = "Post" })
			end
		end
	end
	b:go(50)
end

function OBSTACLES.redTeeth(b, d)
	-- A path with red edges and red teeth from both sides.
	b:at(40, 1, 10, 22, 0, 0, { color = b:tone(1), name = "Platform" })
	local long = pick(d, 3.6, 4.2, 5)
	for _, side in { -1, 1 } do
		b:at(40, 1.3, 0.8, 22, 0.3, side * 5.4, { kill = true })
	end
	for i = 1, 5 do
		b:at(2, 0.3, long, 5 + i * 6.3, 0.3, (i % 2 == 0 and 1 or -1) * (5 - long / 2), { kill = true })
	end
	b:go(42)
end

function OBSTACLES.redHalves(b, d)
	-- Every slab is half red: land on the left, then on the right.
	local x = 0
	for i = 1, 5 do
		x += pick(d, 2.5, 3.5, 4.5) + 4
		b:at(8, 1, 11, x, 0, 0, { color = b:tone(i), name = "Platform" })
		b:at(8, 0.3, pick(d, 5, 5.5, 6), x, 0.3, (i % 2 == 0 and 1 or -1) * (5.5 - pick(d, 5, 5.5, 6) / 2), { kill = true })
		x += 4
	end
	b:go(x)
end

function OBSTACLES.redStairs(b, d)
	local x = 0
	for i = 1, 8 do
		x += pick(d, 1.5, 2, 2.6) + 2
		b:at(4, 1, 11, x, i * 1.5, 0, { color = b:tone(i), name = "Step" })
		if i > 1 and (d == 3 and i % 2 == 0 or d < 3 and i % 3 == 0) then
			b:at(4, 0.3, 6, x, i * 1.5 + 0.3, (i % 4 < 2 and 1 or -1) * 2.5, { kill = true })
		end
		x += 2
	end
	b:go(x, 12)
end

function OBSTACLES.redWindows(b, d)
	-- Red walls with a gap to jump through, never in the same place twice in a row.
	b:at(44, 1, 14, 24, 0, 0, { color = b:tone(1), name = "Platform" })
	local open, sill = pick(d, 7, 6.4, 5.8), pick(d, 1.2, 1.7, 2.2)
	for i = 1, 3 do
		local x, z = 1 + i * 13, (i % 2 == 0 and 1 or -1) * 2
		b:at(1, sill, 14, x, sill, 0, { kill = true })
		local left, right = z - open / 2 + 7, 7 - z - open / 2
		b:at(1, WALL_HEIGHT, left, x, WALL_HEIGHT, -7 + left / 2, { kill = true })
		b:at(1, WALL_HEIGHT, right, x, WALL_HEIGHT, 7 - right / 2, { kill = true })
	end
	b:go(46)
end

function OBSTACLES.slidingReds(b, d)
	b:at(42, 1, 14, 23, 0, 0, { color = b:tone(1), name = "Platform" })
	for i = 1, 3 do
		b:at(2, 4, 4.5, 3 + i * 10.5, 4.1, -4.5, {
			kill = true,
			tags = { "Mover" },
			attributes = { MoveOffset = b.frame:VectorToWorldSpace(V3(0, 0, 9)), MoveTime = pick(d, 2.4, 1.9, 1.5), MovePhase = i * 0.4 },
		})
	end
	b:go(44)
end

function OBSTACLES.rollingReds(b, d)
	-- Red rollers move toward you and back; jump over them.
	b:at(48, 1, 10, 26, 0, 0, { color = b:tone(1), name = "Platform" })
	for i = 1, 2 do
		b:part({
			shape = Enum.PartType.Cylinder,
			size = V3(10, 1.6, 1.6),
			cframe = CFrame.new(b.cursor.X + 13 + (i - 1) * 19, b.cursor.Y + 0.9, 0) * CFrame.Angles(0, math.rad(90), 0),
			color = Color3.fromRGB(255, 25, 25),
			material = Enum.Material.Neon,
			name = "KillBrick",
			tags = { "KillBrick", "Mover" },
			attributes = { MoveOffset = b.frame:VectorToWorldSpace(V3(12, 0, 0)), MoveTime = pick(d, 2.6, 2.1, 1.7), MovePhase = i * 0.5 },
		})
	end
	b:go(50)
end

function OBSTACLES.crusherRun(b, d)
	-- Red blocks slam down and rise again; run under while they are up.
	b:at(42, 1, 8, 23, 0, 0, { color = b:tone(1), name = "Platform" })
	for i = 1, 3 do
		b:at(4, 6, 8, 3 + i * 10.5, 15.5, 0, {
			kill = true,
			tags = { "Mover" },
			attributes = { MoveOffset = V3(0, -9, 0), MoveTime = pick(d, 2.4, 2, 1.6), MovePhase = i * 0.3 },
		})
	end
	b:go(44)
end

function OBSTACLES.spinnerAlley(b, d)
	b:at(44, 1, 9, 24, 0, 0, { color = b:tone(1), name = "Platform" })
	for i = 1, 3 do
		b:at(9, 1, 1, 2 + i * 11.5, 1.3, 0, {
			kill = true,
			name = "SpinnerBar",
			tags = { "Spinner" },
			attributes = { SpinSpeed = pick(d, 60, 85, 110) * (i % 2 == 0 and -1 or 1) },
		})
	end
	b:go(46)
end

function OBSTACLES.turntables(b, d)
	local x = 0
	for i = 1, 4 do
		x += pick(d, 2, 2.5, 3) + 5.5
		for turn = 0, 1 do
			b:at(11, 1, pick(d, 4, 3.5, 3), x, -0.01 * turn, 0, {
				yaw = turn * 90,
				color = b:tone(i + turn),
				name = "Turntable",
				tags = { "Spinner" },
				attributes = { SpinSpeed = pick(d, 25, 35, 45) * (i % 2 == 0 and -1 or 1) },
			})
		end
		x += 5.5
	end
	b:go(x)
end

function OBSTACLES.elevators(b, d)
	local x, top, rise = 0, 0, pick(d, 8, 10, 12)
	for i = 1, 2 do
		x += 1.5 + 3.5
		b:at(7, 1, 8, x, top, 0, {
			color = b:accentColor(),
			name = "Elevator",
			tags = { "Mover" },
			attributes = { MoveOffset = V3(0, rise, 0), MoveTime = pick(d, 2.6, 2.4, 2.2), MovePhase = i * 0.5 },
		})
		top += rise
		x += 3.5 + 1.5 + 3.5
		b:at(7, 1, 10, x, top, 0, { color = b:tone(i), name = "Platform" })
		x += 3.5
	end
	b:go(x, top)
end

function OBSTACLES.crossTraffic(b, d)
	local size, x = pick(d, 7, 6, 5.5), 0
	for i = 1, 4 do
		x += pick(d, 2.5, 3.5, 4.5) + size / 2
		b:at(size, 1, size, x, 0, -4, {
			color = b:tone(i),
			name = "MovingPlatform",
			tags = { "Mover" },
			attributes = { MoveOffset = b.frame:VectorToWorldSpace(V3(0, 0, 8)), MoveTime = pick(d, 3.2, 2.7, 2.3), MovePhase = i * 0.5 },
		})
		x += size / 2
	end
	b:go(x)
end

function OBSTACLES.sideConveyor(b, d)
	-- Belts that push sideways, first one way and then the other.
	for i = 1, 3 do
		b:at(12, 1, pick(d, 10, 9, 8), 2 + (i - 0.5) * 12, 0, 0, {
			color = b:tone(i),
			material = Enum.Material.DiamondPlate,
			name = "Conveyor",
			tags = { "Conveyor" },
			attributes = { ConveyorVelocity = b.frame:VectorToWorldSpace(V3(0, 0, (i % 2 == 0 and -1 or 1) * pick(d, 7, 9, 11))) },
		})
	end
	b:go(38)
end

function OBSTACLES.conveyorSwitch(b, d)
	-- Three belts side by side; only the light one carries you forward.
	local random = Random.new(b.stageNumber)
	local x, good = 2, 0
	b:at(4, 1, 13, x + 2, 0, 0, { color = b:tone(1), name = "Platform" })
	x += 4
	for _ = 1, 3 do
		good = good == 0 and (random:NextInteger(0, 1) * 2 - 1) or 0
		for lane = -1, 1 do
			local speed = lane == good and 8 or -pick(d, 12, 15, 18)
			b:at(11, 1, 4.2, x + 5.5, 0, lane * 4.4, {
				color = lane == good and b:tone(2) or b:accentColor(),
				material = Enum.Material.DiamondPlate,
				name = "Conveyor",
				tags = { "Conveyor" },
				attributes = { ConveyorVelocity = b.frame:VectorToWorldSpace(V3(speed, 0, 0)) },
			})
		end
		x += 11
		b:at(5, 1, 13, x + 2.5, 0, 0, { color = b:tone(1), name = "Platform" })
		x += 5
	end
	b:go(x)
end

function OBSTACLES.trampolineHops(b, d)
	-- The gaps are too wide for a jump, but a trampoline throws you across.
	local size, gap, x = pick(d, 8, 7, 6), pick(d, 9.5, 10.5, 11.5), 3
	for i = 1, 3 do
		b:at(size + 1.5, 0.8, size + 1.5, x + size / 2, -0.2, 0, { color = b:tone(1), name = "TrampolineRim" })
		b:at(size, 1, size, x + size / 2, 0, 0, {
			color = b:accentColor(),
			material = Enum.Material.Neon,
			name = "Trampoline",
			tags = { "Bouncer" },
			attributes = { BounceHeight = 22 },
		})
		x += size + gap
	end
	b:at(10, 1, 12, x + 5, 0, 0, { color = b:tone(2), name = "Platform" })
	b:go(x + 10)
end

function OBSTACLES.bounceClimb(b, d)
	local x, top, rise = 0, 0, pick(d, 12, 14, 16)
	for i = 1, 2 do
		x += 3 + 3.5
		b:at(7, 1, 8, x, top, 0, {
			color = b:accentColor(),
			material = Enum.Material.Neon,
			name = "Trampoline",
			tags = { "Bouncer" },
			attributes = { BounceHeight = rise + 7 },
		})
		top += rise
		x += 3.5 + 2 + 4
		b:at(8, 1, 10, x, top, 0, { color = b:tone(i), name = "Platform" })
		x += 4
	end
	b:go(x, top)
end

function OBSTACLES.laserGates(b, d)
	-- Red light walls that switch on and off.
	b:at(42, 1, 10, 23, 0, 0, { color = b:tone(1), name = "Platform" })
	for i = 1, 3 do
		b:at(0.6, WALL_HEIGHT, 10, 3 + i * 10.5, WALL_HEIGHT, 0, {
			kill = true,
			transparency = 0.25,
			tags = { "Blinker" },
			attributes = { BlinkOn = pick(d, 1.4, 1.5, 1.6), BlinkOff = pick(d, 2, 1.6, 1.3), BlinkDelay = i * 0.9 },
		})
		for _, side in { -1, 1 } do
			b:at(1.4, WALL_HEIGHT, 0.8, 3 + i * 10.5, WALL_HEIGHT, side * 5.4, { color = b:accentColor(), name = "Post" })
		end
	end
	b:go(44)
end

function OBSTACLES.blinkPads(b, d)
	-- Platforms that take turns being there.
	local size, x = pick(d, 7, 6, 5.5), 0
	local on, off = pick(d, 2.8, 2.4, 2.1), pick(d, 1.6, 1.4, 1.3)
	for i = 1, 5 do
		x += pick(d, 3, 4, 5) + size / 2
		b:at(size, 1, size, x, 0, 0, {
			color = b:tone(i),
			name = "BlinkPlatform",
			tags = { "Blinker" },
			attributes = { BlinkOn = on, BlinkOff = off, BlinkDelay = i % 2 == 0 and (on + off) / 2 or 0 },
		})
		x += size / 2
	end
	b:go(x)
end

function OBSTACLES.crumbleBridge(b, d)
	-- One long bridge that falls apart behind you.
	for i = 1, 11 do
		b:at(3.9, 1, pick(d, 8, 6, 5), 1 + (i - 0.5) * 4, 0, 0, {
			color = b:tone(i),
			tags = { "Fading" },
			attributes = { FadeTime = pick(d, 1, 0.7, 0.5) },
			name = "FadingPlatform",
		})
	end
	b:go(45)
end

function OBSTACLES.hoopRun(b, d)
	-- Jump through the big hoops between the platforms.
	local gap, x = pick(d, 4, 5.5, 6.5), 0
	for i = 1, 4 do
		for k = 0, 7 do
			b:part({
				size = V3(0.8, 0.8, 8),
				cframe = CFrame.new(b.cursor.X + x + gap / 2, b.cursor.Y + 6.5, 0) * CFrame.Angles(math.rad(k * 45), 0, 0) * CFrame.new(0, 9.3, 0),
				color = d == 3 and Color3.fromRGB(255, 25, 25) or b:rainbow(k + i),
				name = d == 3 and "KillBrick" or "Hoop",
				tags = d == 3 and { "KillBrick" } or nil,
			})
		end
		x += gap
		b:at(7, 1, 7, x + 3.5, 0, 0, { color = b:tone(i), name = "Platform" })
		x += 7
	end
	b:go(x)
end

-- The types below change a lot from stage to stage. They work without options; with options (t), one type gives many
-- different stages. See "Options" in references/obstacles.md.

function OBSTACLES.trapFloors(b, d, t)
	-- Rows of floors that look the same. Only some hold; the others let you fall.
	t = t or {}
	local choices, rows = t.choices or pick(d, 2, 3, 3), t.rows or 2 + d
	local random = Random.new(b.stageNumber)
	local k, size, x, top, at = choices, choices > 3 and 4.4 or 5, 0, 0, nil
	for row = 1, rows do
		x += pick(d, 3, 3.5, 4) - (t.rise or 0) * 0.3 + size / 2
		top += t.rise or 0
		local low, high = 1, k
		if at and not t.rest then
			low, high = math.max(1, at - 1), math.min(k, at + 1)
		end
		at = random:NextInteger(low, high)
		local spare = d == 1 and k > 2 and at % k + 1 or 0
		for i = 1, k do
			b:at(size, 0.6, size, x, top, (i - (k + 1) / 2) * (size + 1.4), {
				color = b:tone(row),
				material = t.glass and Enum.Material.Glass or nil,
				transparency = t.glass and 0.35 or 0,
				canCollide = i == at or i == spare,
				name = "TrapFloor",
			})
		end
		x += size / 2
		if t.rest and row < rows then
			x += pick(d, 2, 3, 3.5)
			b:at(4, 1, k * 6, x + 2, top, 0, { color = b:accentColor() })
			x += 4
		end
	end
	b:go(x, top)
end

function OBSTACLES.trapPaths(b, d, t)
	-- Long paths that look the same. Only one goes all the way; the others drop you partway.
	t = t or {}
	local parts = t.parts or pick(d, 1, 1, 2)
	local random = Random.new(b.stageNumber)
	local k, w, x = t.choices or pick(d, 2, 3, 3), pick(d, 4.5, 4, 3.4), 2
	for part = 1, parts do
		b:at(5, 1, k * 7, x + 2.5, 0, 0, { color = b:accentColor() })
		x += 5
		local good = random:NextInteger(1, k)
		for i = 1, k do
			for piece = 0, 3 do
				b:at(5, 1, w, x + piece * 5 + 2.5, 0, (i - (k + 1) / 2) * 7, {
					color = b:rainbow(i + part),
					canCollide = i == good or piece == 0,
					name = "TrapPath",
				})
			end
		end
		x += 20
	end
	b:at(5, 1, k * 7, x + 2.5, 0, 0, { color = b:accentColor() })
	b:go(x + 5)
end

function OBSTACLES.doorRows(b, d, t)
	-- Rows of doors; one door in each row lets you through.
	t = t or {}
	local rows = t.rows or 3
	local random = Random.new(b.stageNumber)
	local k, long = t.choices or 1 + d, rows * 9 + 6
	local wide = k * 6 + 1
	b:at(long, 1, wide, 3 + long / 2, 0, 0, {})
	for row = 1, rows do
		local x, open = 3 + row * 9, random:NextInteger(1, k)
		for i = 0, k do
			b:at(1, 10, 1, x, 10, i * 6 - k * 3, { color = b:accentColor(), name = "DoorFrame" })
		end
		b:at(1, 6, wide, x, 16, 0, { color = b:accentColor(), name = "DoorFrame" })
		for i = 1, k do
			b:at(0.5, 10, 5, x, 10, (i - 0.5) * 6 - k * 3, { color = b:rainbow(row + i), transparency = 0.35, canCollide = i ~= open, name = "Door" })
		end
	end
	b:go(3 + long)
end

function OBSTACLES.tileLanes(b, d, t)
	-- Lanes of tiles; red ones reset you, and the safe lane moves over by at most one.
	t = t or {}
	local rows = t.rows or pick(d, 4, 5, 7)
	local random = Random.new(b.stageNumber)
	local k, gap = t.lanes or 4, d == 3 and 6.5 or 8
	local long, safe = rows * gap + 5, math.ceil(k / 2)
	b:at(long, 1, k * 4, 3 + long / 2, 0, 0, {})
	for row = 1, rows do
		if row > 1 then
			safe = math.clamp(safe + random:NextInteger(-1, 1), 1, k)
		end
		for i = 1, k do
			if i ~= safe and not (d == 1 and i == safe % k + 1) and not (row == 1 and math.abs(i - (k + 1) / 2) < 1) then
				b:at(4, 0.3, 4, 3 + row * gap, 0.3, (i - (k + 1) / 2) * 4, { kill = true })
			end
		end
	end
	b:go(3 + long)
end

function OBSTACLES.railGates(b, d, t)
	-- Rails side by side; every red gate leaves one rail open, next to the last one.
	t = t or {}
	local gates = t.gates or 1 + d
	local random = Random.new(b.stageNumber)
	local k, w, long = t.rails or 4, pick(d, 2.5, 2, 1.6), gates * 12 + 8
	for i = 1, k do
		b:at(long, 1, w, long / 2, 0, (i - (k + 1) / 2) * 5, { color = b:rainbow(i), name = "Rail" })
	end
	local open = math.ceil(k / 2)
	for gate = 1, gates do
		local step = random:NextInteger(0, 1) * 2 - 1
		open += (open + step < 1 or open + step > k) and -step or step
		for i = 1, k do
			if i ~= open then
				b:at(1, WALL_HEIGHT, w, gate * 12, WALL_HEIGHT, (i - (k + 1) / 2) * 5, { kill = true })
			end
		end
	end
	b:at(5, 1, k * 5, long + 2.5, 0, 0, {})
	b:go(long + 5)
end

function OBSTACLES.padMix(b, d, t)
	-- A row of jumps: any shape of platform along any path.
	t = t or {}
	local SHAPES = {}
	function SHAPES.square(b, s, x, y, z, i)
		b:at(s, 1, s, x, y, z, { color = b:tone(i) })
	end
	function SHAPES.disc(b, s, x, y, z, i)
		b:disc(s, 1, x, y, z, { color = b:rainbow(i) })
	end
	function SHAPES.hex(b, s, x, y, z, i)
		for turn = 0, 2 do
			b:at(s, 1, s * 0.577, x, y - 0.01 * turn, z, { yaw = turn * 60, color = b:tone(i), name = "Hexagon" })
		end
	end
	function SHAPES.star(b, s, x, y, z, i)
		for turn = 0, 1 do
			b:at(s * 0.85, 1, s * 0.85, x, y - 0.01 * turn, z, { yaw = turn * 45, color = b:rainbow(i), name = "Star" })
		end
	end
	function SHAPES.post(b, s, x, y, z, i)
		b:disc(s, 16, x, y, z, { color = b:tone(i), name = "Post" })
	end
	function SHAPES.cube(b, s, x, y, z, i)
		b:at(s * 0.95, s * 0.95, s * 0.95, x, y, z, { yaw = i * 25, color = b:rainbow(i), name = "Cube" })
	end
	function SHAPES.frame(b, s, x, y, z, i)
		for _, side in { -1, 1 } do
			b:at(s, 1, 1.6, x, y, z + side * (s / 2 - 0.8), { color = b:tone(i), name = "Frame" })
			b:at(1.6, 1, s - 3.2, x + side * (s / 2 - 0.8), y, z, { color = b:tone(i), name = "Frame" })
		end
	end
	function SHAPES.target(b, s, x, y, z, i)
		b:disc(s, 1, x, y, z, { color = b:tone(1), name = "Target" })
		b:disc(s * 0.6, 1, x, y + 0.1, z, { color = b:accentColor(), name = "Target" })
	end
	function SHAPES.bar(b, s, x, y, z, i)
		b:at(s * 0.6, 1, s * 1.7, x, y, z, { yaw = i % 2 == 0 and 20 or -20, color = b:rainbow(i), name = "Bar" })
	end
	function SHAPES.fade(b, s, x, y, z, i)
		b:at(s, 1, s, x, y, z, { color = b:tone(i), material = Enum.Material.Glass, transparency = 0.2, name = "FadingPlatform", tags = { "Fading" }, attributes = { FadeTime = 1 } })
	end
	local mixes = ({
		{ { "target", "arc" }, { "hex", "straight" }, { "frame", "arc" }, { "post", "straight" }, { "fade", "zigzag" } },
		{ { "frame", "wide" }, { "disc", "zigzag" }, { "disc", "hill" }, { "square", "arc" }, { "hex", "up" } },
		{ { "target", "bumpy" }, { "cube", "arc" }, { "bar", "up" }, { "post", "bumpy" }, { "frame", "wave" } },
	})[d]
	local mix = mixes[b.stageNumber % #mixes + 1]
	local shape, path, count = t.shape or mix[1], t.path or mix[2], t.count or 3 + d
	assert(SHAPES[shape], "padMix: unknown shape '" .. tostring(shape) .. "'")
	local s, x, y, z = pick(d, 7, 6, 5), 0, 0, 0
	for i = 1, count do
		local u, nz, rise = i / (count + 1), 0, 0
		if path == "zigzag" then
			nz = i % 2 == 0 and 2.5 or -2.5
		elseif path == "wide" then
			nz = i % 2 == 0 and 4.5 or -4.5
		elseif path == "wave" then
			nz = 5 * math.sin(u * 2 * math.pi)
		elseif path == "arc" then
			nz = 9 * math.sin(u * math.pi)
		elseif path == "up" then
			nz, rise = i % 2 == 0 and 1 or -1, pick(d, 1.5, 2, 2.6)
		elseif path == "down" then
			nz, rise = i % 2 == 0 and 1.5 or -1.5, -1.4
		elseif path == "hill" then
			rise = i <= count / 2 and 2.2 or -2.2
		elseif path == "bumpy" then
			rise = i % 2 == 1 and 2 or -2
		end
		local far = math.max(0, math.abs(nz - z) - s * 0.6)
		local reach = pick(d, 3.5, 5, 5.8) - math.max(0, rise) * 0.5
		x += math.max(1.5, math.sqrt(math.max(0, reach * reach - far * far))) + s / 2
		y += rise
		z = nz
		SHAPES[shape](b, s, x, y, z, i)
		x += s / 2
	end
	if t.lava then
		b:lava(b.cursor.X + 2, b.cursor.X + x - 1, b.cursor.Y + math.min(0, y) - 6)
	end
	b:go(x, y)
end

function OBSTACLES.mixedRoad(b, d, t)
	-- A road made of different sections, 12 studs each.
	t = t or {}
	local CELLS = {}
	local function mover(b, offset, time, phase)
		return { kill = true, tags = { "Mover" }, attributes = { MoveOffset = b.frame:VectorToWorldSpace(offset), MoveTime = time, MovePhase = phase } }
	end
	function CELLS.strip(b, d, x)
		b:at(1, pick(d, 0.6, 1, 1.4), 13, x, pick(d, 0.6, 1, 1.4), 0, { kill = true })
	end
	function CELLS.thick(b, d, x)
		b:at(2.2, pick(d, 0.5, 0.8, 1.2), 13, x, pick(d, 0.5, 0.8, 1.2), 0, { kill = true })
	end
	function CELLS.left(b, d, x)
		b:at(1.5, 6, pick(d, 6, 6.8, 7.4), x, 6, pick(d, 6, 6.8, 7.4) / 2 - 6.5, { kill = true })
	end
	function CELLS.right(b, d, x)
		b:at(1.5, 6, pick(d, 6, 6.8, 7.4), x, 6, 6.5 - pick(d, 6, 6.8, 7.4) / 2, { kill = true })
	end
	function CELLS.middle(b, d, x)
		b:at(1.5, 6, pick(d, 3, 3.6, 4.2), x, 6, 0, { kill = true })
	end
	function CELLS.gate(b, d, x, i)
		local open, z = pick(d, 7, 6.3, 5.6), i % 2 == 0 and 1.8 or -1.8
		local left = z - open / 2 + 6.5
		local right = 6.5 - z - open / 2
		b:at(1, 10, left, x, 10, left / 2 - 6.5, { kill = true })
		b:at(1, 10, right, x, 10, 6.5 - right / 2, { kill = true })
	end
	function CELLS.cross(b, d, x)
		for _, side in { -1, 1 } do
			b:at(1, pick(d, 0.5, 0.8, 1), 14, x, pick(d, 0.5, 0.8, 1), 0, { yaw = side * 28, kill = true })
		end
	end
	function CELLS.dots(b, d, x)
		for _, z in { -4.4, 0, 4.4 } do
			b:disc(pick(d, 2, 2.4, 2.8), 0.4, x + (z == 0 and 1.5 or -1.5), 0.4, z, { kill = true })
		end
	end
	function CELLS.hurdle(b, d, x, i)
		b:at(2.5, pick(d, 3, 4, 5), 13, x, pick(d, 3, 4, 5), 0, { color = b:rainbow(i + 3), name = "Hurdle" })
	end
	function CELLS.lowbar(b, d, x)
		local under = pick(d, 9, 8.4, 7.8)
		b:at(1.5, 1.2, 13, x, under + 1.2, 0, { kill = true })
		for _, side in { -1, 1 } do
			b:at(1.5, under + 1.2, 0.8, x, under + 1.2, side * 6.9, { color = b:accentColor(), name = "Post" })
		end
	end
	function CELLS.slide(b, d, x, i)
		b:at(2, 4, 4.5, x, 4.1, -4.5, mover(b, V3(0, 0, 9), pick(d, 2.4, 1.9, 1.5), i * 0.4))
	end
	function CELLS.crusher(b, d, x, i)
		b:at(4, 6, 13, x, 15.5, 0, mover(b, V3(0, -9, 0), pick(d, 2.4, 2, 1.6), i * 0.3))
	end
	function CELLS.laser(b, d, x, i)
		b:at(0.6, WALL_HEIGHT, 13, x, WALL_HEIGHT, 0, { kill = true, transparency = 0.25, name = "Laser", tags = { "Blinker" }, attributes = { BlinkOn = pick(d, 1.4, 1.5, 1.6), BlinkOff = pick(d, 2, 1.6, 1.3), BlinkDelay = i * 0.9 } })
	end
	function CELLS.spin(b, d, x, i)
		b:at(9, 1, 1, x, 1.3, 0, { kill = true, name = "SpinnerBar", tags = { "Spinner" }, attributes = { SpinSpeed = pick(d, 60, 85, 110) * (i % 2 == 0 and -1 or 1) } })
	end
	local roads = ({
		{
			{ "cross", "right", "thick", "strip" },
			{ "lowbar", "cross", "hurdle", "middle" },
			{ "right", "left", "thick", "left" },
			{ "spin", "crusher", "laser" },
		},
		{
			{ "gate", "right", "middle", "hurdle" },
			{ "beam", "dots", "middle", "right" },
			{ "right", "lowbar", "dots", "lowbar" },
			{ "spin", "laser", "slide", "spin" },
		},
		{
			{ "lowbar", "gate", "dots", "hurdle", "middle" },
			{ "cross", "middle", "cross", "hole", "beam" },
			{ "beam", "gate", "dots", "gate", "middle" },
			{ "spin", "laser", "spin", "crusher" },
		},
	})[d]
	local sections = t.sections or roads[b.stageNumber % #roads + 1]
	for _, name in sections do
		assert(name == "hole" or name == "beam" or CELLS[name], "mixedRoad: unknown section '" .. tostring(name) .. "'")
	end
	local x = 2
	for i, name in sections do
		if name == "hole" then
			local half = 6 - pick(d, 4, 5.5, 6.8) / 2
			b:at(half, 1, 13, x + half / 2, 0, 0, { color = b:tone(i), name = "Road" })
			b:at(half, 1, 13, x + 12 - half / 2, 0, 0, { color = b:tone(i), name = "Road" })
		elseif name == "beam" then
			b:at(2, 1, 13, x + 1, 0, 0, { color = b:tone(i), name = "Road" })
			b:at(8, 1, pick(d, 2.4, 1.9, 1.5), x + 6, 0, 0, { color = b:accentColor(), name = "Beam" })
			b:at(2, 1, 13, x + 11, 0, 0, { color = b:tone(i), name = "Road" })
		else
			b:at(12, 1, 13, x + 6, 0, 0, { color = b:tone(i), name = "Road" })
			CELLS[name](b, d, x + 7, i)
		end
		x += 12
	end
	b:at(3, 1, 13, x + 1.5, 0, 0, { color = b:accentColor(), name = "Road" })
	b:go(x + 3)
end

function OBSTACLES.beamRoute(b, d, t)
	-- A thin route made of pieces.
	t = t or {}
	local routes = ({
		{
			{ "beam", "gap", "bendL", "pad", "bendR" },
			{ "bendL", "stones", "bendR", "pad", "beam" },
		},
		{
			{ "bendR", "gap", "pad", "beam", "stones" },
			{ "stones", "bendR", "pad", "bendL", "bendR" },
		},
		{
			{ "stones", "pad", "bendL", "pad", "bendL", "beam" },
			{ "bendL", "gap", "bendL", "bendR", "stones", "bendR" },
		},
	})[d]
	local sections = t.sections or routes[b.stageNumber % #routes + 1]
	local w, x = pick(d, 2.4, 2, 1.6), 1
	for i, name in sections do
		local look = { color = b:tone(i), name = "Beam" }
		if name == "beam" then
			b:at(10, 1, w, x + 5, 0, 0, look)
			x += 10
		elseif name == "bump" then
			b:at(12, 1, w, x + 6, 0, 0, look)
			b:at(1, 0.8, w, x + 6, 0.8, 0, { kill = true })
			x += 12
		elseif name == "bendL" or name == "bendR" then
			local z = name == "bendL" and -6 or 6
			b:at(w, 0.98, 6 + w, x + w / 2, -0.01, z / 2, look)
			b:at(9, 1, w, x + w + 4.5, 0, z, { color = b:tone(i), name = "Beam" })
			b:at(w, 0.98, 6 + w, x + 1.5 * w + 9, -0.01, z / 2, { color = b:tone(i), name = "Beam" })
			x += 9 + 2 * w
		elseif name == "stones" then
			for k = 1, 3 do
				x += HOP[d] - 0.7 + 1.9
				b:disc(3.8, 1, x, 0, k % 2 == 0 and 1 or -1, { color = b:rainbow(i + k), name = "Stone" })
				x += 1.9
			end
			x += HOP[d] - 1.5
		elseif name == "gap" then
			x += HOP[d] - 0.5
		elseif name == "pad" then
			b:at(5, 1, 7, x + 2.5, 0, 0, { color = b:accentColor() })
			x += 5
		else
			error("beamRoute: unknown section '" .. tostring(name) .. "'")
		end
	end
	b:at(4, 1, 8, x + 2, 0, 0, { color = b:accentColor() })
	b:go(x + 4)
end
