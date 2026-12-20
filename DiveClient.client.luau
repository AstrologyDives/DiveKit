--!strict
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CAS = game:GetService("ContextActionService")
local shared = RS:WaitForChild("DiveKit")
local C = require(shared:WaitForChild("Config") :: ModuleScript)
local Math = require(shared:WaitForChild("DiveMath") :: ModuleScript)
local remote = shared:WaitForChild("DiveEvent") :: RemoteEvent
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "DiveKitHud"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0.9, 0, 0, 154)
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.Position = UDim2.new(0.5, 0, 0.93, 0)
panel.BackgroundColor3 = Color3.fromRGB(16, 35, 48)
panel.Visible = false
panel.Parent = gui
local cap = Instance.new("UISizeConstraint")
cap.MaxSize = Vector2.new(440, 154)
cap.Parent = panel
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = panel

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 35)
status.Position = UDim2.fromOffset(12, 8)
status.TextColor3 = Color3.new(1, 1, 1)
status.BackgroundTransparency = 1
status.Font = Enum.Font.GothamBold
status.TextScaled = true
status.Parent = panel

local track = Instance.new("Frame")
track.Size = UDim2.new(1, -24, 0, 24)
track.Position = UDim2.fromOffset(12, 48)
track.BackgroundColor3 = Color3.fromRGB(50, 76, 90)
track.Parent = panel

local zone = Instance.new("Frame")
zone.Size = UDim2.new(2 * C.PerfectWidth, 0, 1, 0)
zone.Position = UDim2.fromScale(C.IdealCenter - C.PerfectWidth, 0)
zone.BackgroundColor3 = Color3.fromRGB(85, 214, 146)
zone.BorderSizePixel = 0
zone.Parent = track

local marker = Instance.new("Frame")
marker.Size = UDim2.new(0, 5, 1, 6)
marker.AnchorPoint = Vector2.new(0.5, 0.5)
marker.Position = UDim2.fromScale(0, 0.5)
marker.BackgroundColor3 = Color3.new(1, 1, 1)
marker.BorderSizePixel = 0
marker.Parent = track

local button = Instance.new("TextButton")
button.Size = UDim2.new(1, -24, 0, 48)
button.Position = UDim2.fromOffset(12, 86)
button.BackgroundColor3 = Color3.fromRGB(44, 153, 183)
button.TextColor3 = Color3.new(1, 1, 1)
button.Font = Enum.Font.GothamBold
button.TextSize = 19
button.Text = "DIVE  •  SPACE / TAP"
button.Parent = panel
local bc = Instance.new("UICorner")
bc.CornerRadius = UDim.new(0, 8)
bc.Parent = button

local charging = false
local started = 0
local generation = 0

local function release()
    if not charging then return end
    charging = false
    button.Visible = false
    status.Text = "Diving..."
    CAS:UnbindAction("DiveKitRelease")
    remote:FireServer("Release")
end

button.Activated:Connect(release)
RunService.RenderStepped:Connect(function()
    if charging then
        marker.Position = UDim2.fromScale(Math.meter(workspace:GetServerTimeNow() - started, C.MeterPeriod), 0.5)
    end
end)

remote.OnClientEvent:Connect(function(event, a, b, d)
    generation += 1
    local this = generation
    if event == "Charge" then
        charging = true
        started = a
        panel.Visible = true
        track.Visible = true
        button.Visible = true
        status.Text = "Hit the green zone!"
        CAS:BindAction("DiveKitRelease", function(_, state)
            if state == Enum.UserInputState.Begin then release() end
            return Enum.ContextActionResult.Sink
        end, false, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
    elseif event == "Launch" then
        charging = false
        CAS:UnbindAction("DiveKitRelease")
        panel.Visible = true
        track.Visible = false
        button.Visible = false
        status.Text = tostring(a) .. " DIVE!"
    elseif event == "Result" then
        charging = false
        CAS:UnbindAction("DiveKitRelease")
        panel.Visible = true
        track.Visible = false
        button.Visible = false
        status.Text = string.format("%s  |  %d studs\nBest: %d", d, a, b)
        task.delay(4, function()
            if generation == this then panel.Visible = false end
        end)
    elseif event == "Reset" then
        charging = false
        CAS:UnbindAction("DiveKitRelease")
        panel.Visible = false
    end
end)
