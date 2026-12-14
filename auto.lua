local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BALL_NAME = "PhantomBall"
local PARRY_RANGE = 12
local PARRY_COOLDOWN = 1.5
local PARRY_FORCE = 120
local SPEED_BOOST = 1.15

local autoParryRemote = ReplicatedStorage:FindFirstChild("AutoParryRemote")
if not autoParryRemote then
	autoParryRemote = Instance.new("RemoteEvent")
	autoParryRemote.Name = "AutoParryRemote"
	autoParryRemote.Parent = ReplicatedStorage
end

local autoParryEnabled = {}
local lastParry = {}

autoParryRemote.OnServerEvent:Connect(function(player, enabled)
	autoParryEnabled[player] = enabled and true or false
end)

local function findBall()
	local ball = workspace:FindFirstChild(BALL_NAME)
	if ball then return ball end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character then
			local b = plr.Character:FindFirstChild(BALL_NAME)
			if b then return b end
		end
	end
	return nil
end

RunService.Heartbeat:Connect(function()
	local ball = findBall()
	if not ball then return end

	local bv = ball.AssemblyLinearVelocity
	if bv.Magnitude < 5 then return end

	for _, player in ipairs(Players:GetPlayers()) do
		if not autoParryEnabled[player] then continue end

		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then continue end
		if tick() - (lastParry[player] or 0) < PARRY_COOLDOWN then continue end

		local toPlayer = root.Position - ball.Position
		local dist = toPlayer.Magnitude
		if dist > PARRY_RANGE then continue end

		local direction = toPlayer.Unit
		if bv.Unit:Dot(direction) < 0.7 then continue end

		lastParry[player] = tick()

		local randomDir = (root.Position + Vector3.new(
			math.random(-30, 30),
			math.random(0, 20),
			math.random(-30, 30)
		) - ball.Position).Unit

		ball.AssemblyLinearVelocity = randomDir * math.min(bv.Magnitude * SPEED_BOOST + PARRY_FORCE, 250)

		local flash = Instance.new("ParticleEmitter")
		flash.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		flash.Lifetime = NumberRange.new(0.2)
		flash.Rate = 0
		flash.Speed = NumberRange.new(10)
		flash.Parent = ball
		flash:Emit(20)
		game:GetService("Debris"):AddItem(flash, 1)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	autoParryEnabled[player] = nil
	lastParry[player] = nil
end)
