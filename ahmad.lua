
local p = game:GetService("Players").LocalPlayer
local rs = game:GetService("RunService")
local cam = workspace.CurrentCamera
local spd, fly, guard, up, dn, bv, bg = 60, false, false, false, false

local gui = Instance.new("ScreenGui", p:WaitForChild("PlayerGui"))
gui.ResetOnSpawn = false
local f = Instance.new("Frame", gui)
f.Size = UDim2.new(0, 145, 0, 165)
f.Position = UDim2.new(0, 10, 0.35, 0)
f.BackgroundColor3 = Color3.fromRGB(28, 30, 36)
f.Active = true
f.Draggable = true
Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)

local function btn(t, y, c)
	local b = Instance.new("TextButton", f)
	b.Size = UDim2.new(1, -10, 0, 24)
	b.Position = UDim2.new(0, 5, 0, y)
	b.BackgroundColor3 = c
	b.Text = t
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextSize = 11
	b.Font = Enum.Font.SourceSansBold
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
	return b
end

local lbl = Instance.new("TextLabel", f)
lbl.Size = UDim2.new(1, 0, 0, 18)
lbl.BackgroundTransparency = 1
lbl.Text = "أحمد • طيران"
lbl.TextColor3 = Color3.new(1, 1, 1)
lbl.TextSize = 11
lbl.Font = Enum.Font.SourceSansBold

local gBtn = btn("حماية: OFF", 20, Color3.fromRGB(150, 85, 25))
local fBtn = btn("طيران: OFF", 47, Color3.fromRGB(40, 145, 75))
local uBtn = btn("صعود", 74, Color3.fromRGB(60, 65, 75))
local dBtn = btn("نزول", 101, Color3.fromRGB(60, 65, 75))
local sBtn = btn("السرعة: 60", 128, Color3.fromRGB(70, 70, 160))

local function stopF()
	fly, up, dn = false, false, false
	fBtn.Text = "طيران: OFF"
	if bv then bv:Destroy() bv = nil end
	if bg then bg:Destroy() bg = nil end
	local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	if h then h.PlatformStand = false end
end

local function startF()
	local c = p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if not h or not r then return end
	stopF()
	fly = true
	fBtn.Text = "طيران: ON"
	h.PlatformStand = true
	bv = Instance.new("BodyVelocity", r) bv.MaxForce = Vector3.one * 1e5
	bg = Instance.new("BodyGyro", r) bg.MaxTorque = Vector3.one * 1e5 bg.P = 3000
end

gBtn.Activated:Connect(function() guard = not guard gBtn.Text = guard and "حماية: ON" or "حماية: OFF" end)
fBtn.Activated:Connect(function() if fly then stopF() else startF() end end)
uBtn.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then up = true end end)
uBtn.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then up = false end end)
dBtn.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then dn = true end end)
dBtn.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then dn = false end end)
sBtn.Activated:Connect(function() spd = (spd == 60 and 110) or (spd == 110 and 160) or 60 sBtn.Text = "السرعة: " .. spd end)

rs.RenderStepped:Connect(function()
	local c = p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if not h or not r then return end
	if guard then
		for _, v in ipairs(r:GetChildren()) do
			if v ~= bv and v ~= bg and (v:IsA("BodyVelocity") or v:IsA("BodyGyro") or v:IsA("LinearVelocity")) then v:Destroy() end
		end
		if not fly and h.PlatformStand then h.PlatformStand = false end
	end
	if fly and bv and bg then
		local dir = h.MoveDirection
		if up then dir += Vector3.yAxis end
		if dn then dir -= Vector3.yAxis end
		if dir.Magnitude > 0 then dir = dir.Unit end
		bv.Velocity = dir * spd
		bg.CFrame = CFrame.lookAt(r.Position, r.Position + cam.CFrame.LookVector)
	end
end)

p.CharacterAdded:Connect(stopF)
