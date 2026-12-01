local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local EXCLUDED_USERNAME = "fefefefe123345"
local SPAWN_INTERVAL = 0.03
local PART_LIFETIME = 6
local SPAWN_RADIUS = 35
local SPAWN_HEIGHT = 45
local MAX_PARTS = 250
local MAX_SPIN_SPEED = 25

local player = Players.LocalPlayer
if player.Name == EXCLUDED_USERNAME then
	return
end

local container = Instance.new("Folder")
container.Name = "RainbowRainParts"
container.Parent = workspace

local activeParts = {}
local hue = 0
local accumulated = 0

local function spawnRainbowPart()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end

	while #activeParts >= MAX_PARTS do
		local oldest = table.remove(activeParts, 1)
		if oldest and oldest.Parent then
			oldest:Destroy()
		end
	end

	hue = (hue + 0.04) % 1
	local color = Color3.fromHSV(hue, 1, 1)

	local offsetX = math.random(-SPAWN_RADIUS * 100, SPAWN_RADIUS * 100) / 100
	local offsetZ = math.random(-SPAWN_RADIUS * 100, SPAWN_RADIUS * 100) / 100
	local spawnPos = root.Position + Vector3.new(offsetX, SPAWN_HEIGHT, offsetZ)

	local part = Instance.new("Part")
	part.Size = Vector3.new(1.5, 1.5, 1.5)
	part.Position = spawnPos
	part.Orientation = Vector3.new(math.random(0, 360), math.random(0, 360), math.random(0, 360))
	part.Color = color
	part.Material = Enum.Material.Neon
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CanCollide = true
	part.AssemblyAngularVelocity = Vector3.new(
		math.random(-MAX_SPIN_SPEED, MAX_SPIN_SPEED),
		math.random(-MAX_SPIN_SPEED, MAX_SPIN_SPEED),
		math.random(-MAX_SPIN_SPEED, MAX_SPIN_SPEED)
	)
	part.Parent = container

	table.insert(activeParts, part)

	task.delay(PART_LIFETIME, function()
		local index = table.find(activeParts, part)
		if index then
			table.remove(activeParts, index)
		end
		if part.Parent then
			part:Destroy()
		end
	end)
end

RunService.Heartbeat:Connect(function(dt)
	accumulated += dt
	if accumulated >= SPAWN_INTERVAL then
		accumulated = 0
		spawnRainbowPart()
	end
end)
