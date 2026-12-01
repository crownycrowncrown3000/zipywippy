--[[
                                                         ▄▄░▀▀▄                                                                            
                                                         █  ▓█                                                                             
  ▀▄▄▄ ▄▄▄▀     ▄▀▀█▀▀█▀▄▄     ▀▄▄▄▄▄▄▄▀   ▄▀▀█▀▀█▀▄▄    █░░▀█    ▀▄▄▄▄▄▄▄▀     ▀▄▄▄▄▄▄▄▀          ▀▄▄▄▄▄▄▄▀     ▀▄▄▄▄▄▄▄▀     ▄▀▀█▀▀█▀▄▄  
 ██▓██ ██▓██   █ ░▒█  ▒█▓█░   ██▓██▀██▓█  █ ░▒█  ▒█▓█░    ▀▀▀    ██▓██▀██▓██   ██▓██▀██▓██        ██▓██▀██▓██   ██▓██▀██▓██   █ ░▒█  ▒█▓█░ 
█▓▒▓     ▓▒▓█ █▒░▒░   ░▓▀▀▀  █▓▒▓ ▌ ▐ ▓▒ █▒░▒░░  ▀░▀▀▀  ▀█▒▓▒█▀ █▓▒▓     ▓▒▓█ █▓▒▓     ▓▒▓█      █▓▒▓     ▓▒▓█ █▓▒▓     ▓▒▓█ █▒░▒░   ░▓▀▀▀ 
█▒░▒▓   ▓▒░▒█ █▒▓▒█▀■▀▀▀     █▒░▒▓         ▀▀▀▀▀▄▄▄▄▄    █▓█▓░  █▒░▒▓   ▓▒░▒█ █▒░▒▓   ▓▒░▒█      █▒░▒▓   ▓▒░▒█ █▒░▒▓   ▓▒░▒█ █▒▓▒█▀■▀▀▀    
▐░ ░░   ░░ ░▌ █▓█▓░    ▄▄■▄  █░ ░▓        ▄▄▄▄▄  ▐░▓█▓█  █ ░ ▒  █░ ░▓   ▓░ ░█ █░ ░▓   ▓░ ░█      █░ ░▓   ▓░ ░█ █░ ░▓   ▓░ ░█ █▓█▓░    ▄▄■▄ 
 ▀■░▒▄ ▄▒░■▀   █ ░▒▄ ▄▒░░▒▓▌ ██ ░░       ▐▓▒░░▒▄ ▄▒░ █▀  █░▒░▓   █ ░▒ ▄ ▒░ █  ██ ░░   ░░ ██       █ ░▒ ▄ ▒░ █  ██ ░░   ░░ ██  █ ░▒▄ ▄▒░░▒▓▌
    ▀▀▀▀▀        ▀▄▄▄▄▀▀▀▀   ▄▄▀▄▄         ▀▀▀▀▄▄▄▄▀    ▄█■▀▀ ▄   ▀▄▄▄■▄▄▄▀   ▄▄▀▄▄   ▄▄▀▄▄        ▀▄▄▄■▄▄▄▀   ▄▄▀▄▄   ▄▄▀▄▄    ▀▄▄▄▄▀▀▀▀  

]]--
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local EXCLUDED_USERNAME = "fefefefe123345"
local PARTS_PER_FRAME = 15
local PART_LIFETIME = 45
local SPAWN_RADIUS = 45
local SPAWN_HEIGHT = 65
local MAX_PARTS = 2500
local MAX_SPIN_SPEED = 35

local TACO_SCALE = 6
local TACO_MESH_ID = "rbxassetid://14846869"
local TACO_TEXTURE_ID = "rbxassetid://14846834"
local TACO_COLLISION_GROUP = "RainbowTacos"

local player = Players.LocalPlayer
if player.Name == EXCLUDED_USERNAME then
	return
end

local okGroup, groupErr = pcall(function()
	PhysicsService:RegisterCollisionGroup(TACO_COLLISION_GROUP)
	PhysicsService:CollisionGroupSetCollidable(TACO_COLLISION_GROUP, TACO_COLLISION_GROUP, true)
	PhysicsService:CollisionGroupSetCollidable(TACO_COLLISION_GROUP, "Default", false)
end)

if not okGroup then
	warn("CollisionGroup setup warning:", groupErr)
end

local container = Instance.new("Folder")
container.Name = "RainbowTacoRain"
container.Parent = workspace

local activeParts = {}
local hue = 0

local function createRainbowTaco(rootPosition: Vector3)
	local overCap = (#activeParts + 1) - MAX_PARTS
	if overCap > 0 then
		for _ = 1, overCap do
			local oldest = table.remove(activeParts, 1)
			if oldest and oldest.Parent then
				oldest:Destroy()
			end
		end
	end

	hue = (hue + 0.04) % 1
	local color = Color3.fromHSV(hue, 1, 1)

	local offsetX = math.random(-SPAWN_RADIUS * 100, SPAWN_RADIUS * 100) / 100
	local offsetZ = math.random(-SPAWN_RADIUS * 100, SPAWN_RADIUS * 100) / 100
	local spawnPos = rootPosition + Vector3.new(offsetX, SPAWN_HEIGHT, offsetZ)

	local part = Instance.new("Part")
	part.Size = Vector3.new(2, 1.5, 2) * (TACO_SCALE / 2)
	part.Position = spawnPos
	part.Orientation = Vector3.new(math.random(0, 360), math.random(0, 360), math.random(0, 360))
	part.Color = color
	part.Material = Enum.Material.Neon
	part.CanCollide = true
	pcall(function()
		part.CollisionGroup = TACO_COLLISION_GROUP
	end)
	part.AssemblyAngularVelocity = Vector3.new(
		math.random(-MAX_SPIN_SPEED, MAX_SPIN_SPEED),
		math.random(-MAX_SPIN_SPEED, MAX_SPIN_SPEED),
		math.random(-MAX_SPIN_SPEED, MAX_SPIN_SPEED)
	)

	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.FileMesh
	mesh.MeshId = TACO_MESH_ID
	mesh.TextureId = TACO_TEXTURE_ID
	mesh.VertexColor = Vector3.new(color.R, color.G, color.B)
	mesh.Scale = Vector3.new(TACO_SCALE, TACO_SCALE, TACO_SCALE)
	mesh.Parent = part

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

RunService.Heartbeat:Connect(function()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end

	local rootPos = root.Position
	for _ = 1, PARTS_PER_FRAME do
		createRainbowTaco(rootPos)
	end
end)
