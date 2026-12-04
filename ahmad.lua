local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("PlayerActionControllerGui")
if oldGui then
	pcall(function() oldGui:Destroy() end)
end

local gui = Instance.new("ScreenGui")
gui.Name = "PlayerActionControllerGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- 1) واجهة التحميل الأولية
local loadFrame = Instance.new("Frame")
loadFrame.Size = UDim2.new(0, 240, 0, 110)
loadFrame.Position = UDim2.new(0.5, -120, 0.5, -55)
loadFrame.BackgroundColor3 = Color3.fromRGB(18, 21, 30)
loadFrame.BorderSizePixel = 0
loadFrame.Parent = gui
Instance.new("UICorner", loadFrame).CornerRadius = UDim.new(0, 12)

local loadStroke = Instance.new("UIStroke")
loadStroke.Color = Color3.fromRGB(80, 140, 255)
loadStroke.Thickness = 1.5
loadStroke.Parent = loadFrame

local loadTitle = Instance.new("TextLabel")
loadTitle.Size = UDim2.new(1, -20, 0, 32)
loadTitle.Position = UDim2.new(0, 10, 0, 14)
loadTitle.BackgroundTransparency = 1
loadTitle.Text = "جاري التحميل..."
loadTitle.TextColor3 = Color3.fromRGB(245, 248, 255)
loadTitle.TextSize = 15
loadTitle.Font = Enum.Font.GothamBold
loadTitle.Parent = loadFrame

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(1, -30, 0, 12)
barBg.Position = UDim2.new(0, 15, 0, 62)
barBg.BackgroundColor3 = Color3.fromRGB(36, 42, 58)
barBg.BorderSizePixel = 0
barBg.Parent = loadFrame
Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(65, 155, 255)
barFill.BorderSizePixel = 0
barFill.Parent = barBg
Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

-- 2) القائمة الرئيسية بعد انتهاء التحميل
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 235, 0, 315)
mainFrame.Position = UDim2.new(0, 16, 0.22, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 23, 32)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Visible = false
mainFrame.Parent = gui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(80, 140, 255)
mainStroke.Thickness = 1.3
mainStroke.Transparency = 0.2
mainStroke.Parent = mainFrame

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 34)
header.BackgroundColor3 = Color3.fromRGB(32, 38, 54)
header.BorderSizePixel = 0
header.Parent = mainFrame
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -40, 1, 0)
titleLbl.Position = UDim2.new(0, 10, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "تحديد اسم عضو"
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.TextColor3 = Color3.fromRGB(245, 248, 255)
titleLbl.TextSize = 13
titleLbl.Font = Enum.Font.GothamBold
titleLbl.Parent = header

local refreshBtn = Instance.new("TextButton")
refreshBtn.Size = UDim2.new(0, 26, 0, 24)
refreshBtn.Position = UDim2.new(1, -32, 0.5, -12)
refreshBtn.BackgroundColor3 = Color3.fromRGB(55, 70, 105)
refreshBtn.BorderSizePixel = 0
refreshBtn.Text = "↻"
refreshBtn.TextColor3 = Color3.new(1, 1, 1)
refreshBtn.TextSize = 14
refreshBtn.Font = Enum.Font.GothamBold
refreshBtn.Parent = header
Instance.new("UICorner", refreshBtn).CornerRadius = UDim.new(0, 6)

local selectedLbl = Instance.new("TextLabel")
selectedLbl.Size = UDim2.new(1, -16, 0, 22)
selectedLbl.Position = UDim2.new(0, 8, 0, 40)
selectedLbl.BackgroundColor3 = Color3.fromRGB(28, 33, 46)
selectedLbl.BorderSizePixel = 0
selectedLbl.Text = "العضو المحدد: لا يوجد"
selectedLbl.TextColor3 = Color3.fromRGB(160, 200, 255)
selectedLbl.TextSize = 11
selectedLbl.Font = Enum.Font.GothamBold
selectedLbl.Parent = mainFrame
Instance.new("UICorner", selectedLbl).CornerRadius = UDim.new(0, 6)

local listScroll = Instance.new("ScrollingFrame")
listScroll.Size = UDim2.new(1, -16, 0, 118)
listScroll.Position = UDim2.new(0, 8, 0, 67)
listScroll.BackgroundColor3 = Color3.fromRGB(15, 18, 26)
listScroll.BorderSizePixel = 0
listScroll.ScrollBarThickness = 4
listScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
listScroll.Parent = mainFrame
Instance.new("UICorner", listScroll).CornerRadius = UDim.new(0, 8)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 4)
layout.SortOrder = Enum.SortOrder.Name
layout.Parent = listScroll

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -16, 0, 20)
statusLbl.Position = UDim2.new(0, 8, 0, 190)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "اختر عضواً من القائمة أولاً"
statusLbl.TextColor3 = Color3.fromRGB(185, 195, 215)
statusLbl.TextSize = 10
statusLbl.Font = Enum.Font.Gotham
statusLbl.Parent = mainFrame

local function makeActionBtn(text, yPos, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -16, 0, 28)
	b.Position = UDim2.new(0, 8, 0, yPos)
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Text = text
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextSize = 12
	b.Font = Enum.Font.GothamBold
	b.Parent = mainFrame
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	return b
end

local followBtn = makeActionBtn("لحق عضو: OFF", 214, Color3.fromRGB(35, 145, 85))
local hitBtn = makeActionBtn("ضرب عضو", 246, Color3.fromRGB(185, 95, 30))
local flingBtn = makeActionBtn("طيران العضو", 278, Color3.fromRGB(155, 45, 75))

-- حالة التحكم
local selectedPlayer = nil
local followActive = false

local function getTargetParts(plr)
	if not plr or not plr.Parent then return nil end
	local char = plr.Character
	if not char then return nil end
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return nil end
	return char, root, hum
end

local function selectMember(plr)
	selectedPlayer = plr
	if plr then
		selectedLbl.Text = "العضو المحدد: " .. plr.Name
		statusLbl.Text = "تم تحديد " .. plr.DisplayName
	else
		selectedLbl.Text = "العضو المحدد: لا يوجد"
		followActive = false
		followBtn.Text = "لحق عضو: OFF"
		followBtn.BackgroundColor3 = Color3.fromRGB(35, 145, 85)
	end
end

local function rebuildPlayerList()
	for _, child in ipairs(listScroll:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local count = 0
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			count += 1
			local itemBtn = Instance.new("TextButton")
			itemBtn.Size = UDim2.new(1, -8, 0, 24)
			itemBtn.BackgroundColor3 = (selectedPlayer == plr) and Color3.fromRGB(55, 115, 210) or Color3.fromRGB(28, 33, 47)
			itemBtn.BorderSizePixel = 0
			itemBtn.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
			itemBtn.TextColor3 = Color3.new(1, 1, 1)
			itemBtn.TextSize = 11
			itemBtn.Font = Enum.Font.GothamBold
			itemBtn.Parent = listScroll
			Instance.new("UICorner", itemBtn).CornerRadius = UDim.new(0, 6)

			itemBtn.Activated:Connect(function()
				selectMember(plr)
				rebuildPlayerList()
			end)
		end
	end

	if count == 0 then
		statusLbl.Text = "لا يوجد أعضاء آخرون في السيرفر حالياً"
	end

	listScroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 6)
end

refreshBtn.Activated:Connect(rebuildPlayerList)

Players.PlayerAdded:Connect(function()
	task.wait(0.2)
	rebuildPlayerList()
end)

Players.PlayerRemoving:Connect(function(removedPlr)
	if selectedPlayer == removedPlr then
		selectMember(nil)
	end
	rebuildPlayerList()
end)

followBtn.Activated:Connect(function()
	if not selectedPlayer then
		statusLbl.Text = "اختر عضواً أولاً لتفعيل اللحاق"
		return
	end
	followActive = not followActive
	followBtn.Text = followActive and "لحق عضو: ON" or "لحق عضو: OFF"
	followBtn.BackgroundColor3 = followActive and Color3.fromRGB(25, 180, 95) or Color3.fromRGB(35, 145, 85)
	statusLbl.Text = followActive and ("جاري لحاق " .. selectedPlayer.Name) or "تم إيقاف اللحاق"
end)

hitBtn.Activated:Connect(function()
	local _, tRoot, tHum = getTargetParts(selectedPlayer)
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not tRoot or not myRoot then
		statusLbl.Text = "العضو غير متاح حالياً"
		return
	end

	local dir = (tRoot.Position - myRoot.Position)
	if dir.Magnitude < 0.1 then
		dir = myRoot.CFrame.LookVector
	else
		dir = dir.Unit
	end

	myRoot.CFrame = CFrame.new(tRoot.Position - dir * 3, tRoot.Position)
	myRoot.AssemblyLinearVelocity = dir * 85 + Vector3.new(0, 18, 0)

	pcall(function()
		tRoot.AssemblyLinearVelocity = dir * 95 + Vector3.new(0, 25, 0)
		if tHum then
			tHum.Sit = true
		end
	end)

	statusLbl.Text = "تم تنفيذ ضرب على " .. selectedPlayer.Name
end)

flingBtn.Activated:Connect(function()
	local _, tRoot, tHum = getTargetParts(selectedPlayer)
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not tRoot or not myRoot then
		statusLbl.Text = "العضو غير متاح حالياً"
		return
	end

	local oldPos = myRoot.CFrame
	local launchVel = Vector3.new(0, 140, 0) + myRoot.CFrame.LookVector * 120

	for _ = 1, 6 do
		if not tRoot.Parent then break end
		myRoot.CFrame = tRoot.CFrame
		myRoot.AssemblyLinearVelocity = launchVel
		myRoot.AssemblyAngularVelocity = Vector3.new(0, 120, 0)
		pcall(function()
			tRoot.AssemblyLinearVelocity = launchVel
			if tHum then
				tHum.PlatformStand = true
			end
		end)
		RunService.Heartbeat:Wait()
	end

	myRoot.AssemblyAngularVelocity = Vector3.zero
	myRoot.AssemblyLinearVelocity = Vector3.zero
	myRoot.CFrame = oldPos
	statusLbl.Text = "تم تطبيق طيران على " .. selectedPlayer.Name
end)

RunService.Heartbeat:Connect(function()
	if not followActive or not selectedPlayer then return end
	local _, tRoot = getTargetParts(selectedPlayer)
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not tRoot or not myRoot then return end

	local behindPos = tRoot.Position - (tRoot.CFrame.LookVector * 4) + Vector3.new(0, 1.5, 0)
	myRoot.CFrame = CFrame.new(behindPos, tRoot.Position)
	myRoot.AssemblyLinearVelocity = Vector3.zero
end)

-- تشغيل شريط التحميل ثم إظهار القائمة
task.spawn(function()
	local tween = TweenService:Create(
		barFill,
		TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = UDim2.new(1, 0, 1, 0) }
	)
	tween:Play()
	tween.Completed:Wait()
	loadTitle.Text = "اكتمل التحميل!"
	task.wait(0.25)
	loadFrame.Visible = false
	rebuildPlayerList()
	mainFrame.Visible = true
end)
