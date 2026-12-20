--!strict
-- Demo: run in a fresh baseplate place. A single server-controlled lane
-- is shared by players, with separate per-player charges and scores.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local shared = RS:WaitForChild("DiveKit")
local C = require(shared:WaitForChild("Config") :: ModuleScript)
local Math = require(shared:WaitForChild("DiveMath") :: ModuleScript)

local remote = Instance.new("RemoteEvent")
remote.Name = "DiveEvent"
remote.Parent = shared

local arena = Instance.new("Folder")
arena.Name = "DiveKitDemo"
arena.Parent = workspace

local function part(name: string, size: Vector3, position: Vector3, color: Color3): Part
    local p = Instance.new("Part")
    p.Name = name
    p.Anchored = true
    p.Size = size
    p.Position = position
    p.Color = color
    p.Parent = arena
    return p
end

local pad = part("Dive deck", Vector3.new(20, 2, 12), Vector3.new(0, 3, 2), Color3.fromRGB(24, 95, 110))
local spawn = Instance.new("SpawnLocation")
spawn.Name = "Dive spawn"
spawn.Size = Vector3.new(8, 1, 6)
spawn.Position = Vector3.new(0, 4.5, 4)
spawn.Anchored = true
spawn.Parent = arena
-- Only fill terrain in a dedicated demo place. Do not use on an existing map.
workspace.Terrain:FillBlock(CFrame.new(0, -10, -154), Vector3.new(56, 20, 300), Enum.Material.Water)

local prompt = Instance.new("ProximityPrompt")
prompt.ActionText = "Start dive"
prompt.ObjectText = "Diving platform"
prompt.HoldDuration = 0
prompt.MaxActivationDistance = 14
prompt.RequiresLineOfSight = false
prompt.Parent = pad

for d = 25, 275, 25 do
    part("Distance " .. d, Vector3.new(3, 0.5, 1), Vector3.new(-25, 0.4, -d), Color3.fromRGB(130, 225, 235))
end

type Run = {
    phase: string,
    started: number,
    humanoid: Humanoid,
    root: BasePart,
    quality: number,
    launchSpeed: number,
    waterAt: number,
    origin: Vector3,
    best: number,
    oldAutoRotate: boolean,
}
local runs: {[Player]: Run} = {}
local lastEnd: {[Player]: number} = {}
local bests: {[Player]: number} = {}
local requestAt: {[Player]: number} = {}
local function now(): number return workspace:GetServerTimeNow() end

local function finish(player: Player, scored: boolean)
    local run = runs[player]
    if not run then return end
    runs[player] = nil
    lastEnd[player] = now()
    if run.root.Parent and run.humanoid.Parent and run.humanoid.Health > 0 then
        run.root.AssemblyLinearVelocity = Vector3.zero
        run.root.CFrame = CFrame.lookAt(C.StartPosition, C.StartPosition + C.LaunchDirection)
        run.humanoid.AutoRotate = run.oldAutoRotate
        run.humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        pcall(function() run.root:SetNetworkOwnershipAuto() end)
    end
    if scored then
        local distance = math.floor(math.clamp(run.best, 0, C.MaxDistance) + 0.5)
        bests[player] = math.max(bests[player] or 0, distance)
        remote:FireClient(player, "Result", distance, bests[player], Math.rating(run.quality))
    else
        remote:FireClient(player, "Reset")
    end
end

prompt.Triggered:Connect(function(player)
    local t = now()
    if runs[player] or t - (lastEnd[player] or -math.huge) < C.Cooldown then return end
    local character = player.Character
    if not character then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    local hum = character:FindFirstChildOfClass("Humanoid")
    if not root or not root:IsA("BasePart") or not hum or hum.Health <= 0 then return end
    if (root.Position - pad.Position).Magnitude > prompt.MaxActivationDistance + 3 then return end
    -- Server owns the character physics during the challenge.
    local canOwn = root:CanSetNetworkOwnership()
    if not canOwn then return end
    root:SetNetworkOwner(nil)
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = CFrame.lookAt(C.StartPosition, C.StartPosition + C.LaunchDirection)
    local run: Run = {
        phase = "Charge", started = t, humanoid = hum, root = root,
        quality = 0, launchSpeed = 0, waterAt = 0,
        origin = C.StartPosition, best = 0, oldAutoRotate = hum.AutoRotate,
    }
    runs[player] = run
    hum.AutoRotate = false
    hum:ChangeState(Enum.HumanoidStateType.Physics)
    root.Anchored = true
    remote:FireClient(player, "Charge", t)
end)

remote.OnServerEvent:Connect(function(player, action)
    local t = now()
    if action ~= "Release" or t - (requestAt[player] or -math.huge) < 0.15 then return end
    requestAt[player] = t
    local run = runs[player]
    if not run or run.phase ~= "Charge" then return end
    if t - run.started > C.ChargeTimeout or run.humanoid.Health <= 0 then
        run.root.Anchored = false
        finish(player, false)
        return
    end
    local meter = Math.meter(t - run.started, C.MeterPeriod)
    run.quality = Math.quality(meter, C.IdealCenter, C.PerfectWidth)
    run.launchSpeed = Math.speed(run.quality, C.MinLaunchSpeed, C.MaxLaunchSpeed)
    run.phase = "Flight"
    run.started = t
    run.root.Anchored = false
    run.root:SetNetworkOwner(nil)
    run.root.AssemblyLinearVelocity = C.LaunchDirection * run.launchSpeed + Vector3.new(0, C.LaunchUpSpeed, 0)
    remote:FireClient(player, "Launch", Math.rating(run.quality))
end)

RunService.Heartbeat:Connect(function()
    local t = now()
    for player, run in pairs(runs) do
        local root = run.root
        if not root.Parent or not run.humanoid.Parent or run.humanoid.Health <= 0 then
            if root.Parent then root.Anchored = false end
            finish(player, false)
            continue
        end
        local elapsed = t - run.started
        if run.phase == "Charge" then
            if elapsed > C.ChargeTimeout then
                root.Anchored = false
                finish(player, false)
            end
            continue
        end

        local offset = root.Position - run.origin
        local progress = offset:Dot(C.LaunchDirection)
        run.best = math.max(run.best, math.clamp(progress, 0, C.MaxDistance))
        local lateral = offset - C.LaunchDirection * progress
        if elapsed > C.MaxRunDuration or math.abs(lateral.X) > C.LaneWidth / 2
            or root.Position.Y < C.WaterSurface - 20 or progress >= C.MaxDistance then
            finish(player, true)
            continue
        end
        if run.phase == "Flight" and root.Position.Y <= C.WaterSurface + 1 then
            if progress < 5 then
                finish(player, false)
                continue
            end
            run.phase = "Glide"
            run.waterAt = t
        end
        if run.phase == "Glide" then
            local alpha = (t - run.waterAt) / C.SwimDuration
            if alpha >= 1 then
                finish(player, true)
            else
                local speed = Math.glideSpeed(run.launchSpeed * C.SwimSpeedFraction, C.SwimEndSpeed, alpha)
                local targetY = C.WaterSurface - C.DiveDepth
                local vertical = math.clamp((targetY - root.Position.Y) * 7, -25, 18)
                root.AssemblyLinearVelocity = C.LaunchDirection * speed + Vector3.new(0, vertical, 0)
            end
        end
    end
end)

Players.PlayerRemoving:Connect(function(player)
    local run = runs[player]
    if run and run.root.Parent then run.root.Anchored = false end
    runs[player] = nil
    bests[player] = nil
    lastEnd[player] = nil
    requestAt[player] = nil
end)
