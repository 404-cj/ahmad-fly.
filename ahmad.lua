local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera

local WEBHOOK_URL = "" -- ضع رابط Webhook هنا إذا أردت إشعار الديسكورد

local SCRIPT_BRAND = "أحمد • طيران"
local SCRIPT_CREDIT = "حقوق احمد • ديسكورد: 8ypv"
local SCRIPT_LOAD_CREDIT = "حقوق احمد"
local SCRIPT_DISCORD = "Discord: 8ypv"
local SCRIPT_BIO = "سكربت طيران وتحكم بالسرعة والارتفاع واختراق الجدران والانتقال بالنقر مع حماية ضد الدفع ومضاد سقوط وإشعار تشغيل."

local player = Players.LocalPlayer
local speeds = {45, 75, 120, 180, 260}
local speedIdx = 2
local flyEnabled = false
local hoverLock = true
local guardEnabled = false
local antiFallEnabled = true
local noclipEnabled = false
local tpPick = false
local minimized = false
local showBio = false
local bv, bg
local lastSafeCFrame = nil
local fallCooldown = 0

local function sendDiscordLog()
	if not WEBHOOK_URL or WEBHOOK_URL == "" or WEBHOOK_URL:find("YOUR_DISCORD_WEBHOOK_URL") then
		return
	end

	local gameName = "Unknown Place"
	pcall(function()
		local info = MarketplaceService:GetProductInfo(game.PlaceId)
		if info and info.Name then
			gameName = info.Name
		end
	end)

	local requestFunc = (syn and syn.request)
		or (http and http.request)
		or http_request
		or request
		or (fluxus and fluxus.request)

	if type(requestFunc) ~= "function" then return end

	local payload = {
		embeds = {{
			title = "تم تشغيل " .. SCRIPT_BRAND,
			description = SCRIPT_BIO,
			color = 3447003,
			fields = {
				{ name = "اللاعب", value = player.Name .. " (@" .. player.DisplayName .. ")", inline = true },
				{ name = "UserId", value = tostring(player.UserId), inline = true },
				{ name = "الماب", value = gameName .. " (" .. tostring(game.PlaceId) .. ")", inline = false }
			},
			footer = { text = SCRIPT_CREDIT }
		}}
	}

	pcall(function()
		requestFunc({
			Url = WEBHOOK_URL,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode(payload)
		})
	end)
end

task.spawn(function()
	pcall(sendDiscordLog)
end)

local playerGui = player:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("AhmadFlyProtectedGui")
if oldGui then
	pcall(function() oldGui:Destroy() end)
end

local gui = Instance.new("ScreenGui")
gui.Name = "AhmadFlyProtectedGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- شاشة التحميل
local loadFrame = Instance.new("Frame")
loadFrame.Size = UDim2.new(0, 235, 0, 126)
loadFrame.Position = UDim2.new(0.5, -117.5, 0.5, -63)
loadFrame.BackgroundColor3 = Color3.fromRGB(20, 23, 31)
loadFrame.BorderSizePixel = 0
loadFrame.ZIndex = 30
loadFrame.Parent = gui
Instance.new("UICorner", loadFrame).CornerRadius = UDim.new(0, 12)

local loadStroke = Instance.new("UIStroke")
loadStroke.Color = Color3.fromRGB(85, 130, 255)
loadStroke.Thickness = 1.4
loadStroke.Parent = loadFrame

local loadTitle = Instance.new("TextLabel")
loadTitle.Size = UDim2.new(1, -20, 0, 26)
loadTitle.Position = UDim2.new(0, 10, 0, 10)
loadTitle.BackgroundTransparency = 1
loadTitle.Text = "جاري التحميل..."
loadTitle.TextColor3 = Color3.fromRGB(245, 248, 255)
loadTitle.TextSize = 14
loadTitle.Font = Enum.Font.GothamBold
loadTitle.ZIndex = 31
loadTitle.Parent = loadFrame

local loadCreditLbl = Instance.new("TextLabel")
loadCreditLbl.Size = UDim2.new(1, -20, 0, 18)
loadCreditLbl.Position = UDim2.new(0, 10, 0, 36)
loadCreditLbl.BackgroundTransparency = 1
loadCreditLbl.Text = SCRIPT_LOAD_CREDIT
loadCreditLbl.TextColor3 = Color3.fromRGB(130, 175, 255)
loadCreditLbl.TextSize = 12
loadCreditLbl.Font = Enum.Font.GothamBold
loadCreditLbl.ZIndex = 31
loadCreditLbl.Parent = loadFrame

local loadDiscordLbl = Instance.new("TextLabel")
loadDiscordLbl.Size = UDim2.new(1, -20, 0, 16)
loadDiscordLbl.Position = UDim2.new(0, 10, 0, 54)
loadDiscordLbl.BackgroundTransparency = 1
loadDiscordLbl.Text = SCRIPT_DISCORD
loadDiscordLbl.TextColor3 = Color3.fromRGB(170, 185, 215)
loadDiscordLbl.TextSize = 11
loadDiscordLbl.Font = Enum.Font.Gotham
loadDiscordLbl.ZIndex = 31
loadDiscordLbl.Parent = loadFrame

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(1, -28, 0, 12)
barBg.Position = UDim2.new(0, 14, 0, 86)
barBg.BackgroundColor3 = Color3.fromRGB(36, 42, 58)
barBg.BorderSizePixel = 0
barBg.ZIndex = 31
barBg.Parent = loadFrame
Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(85, 130, 255)
barFill.BorderSizePixel = 0
barFill.ZIndex = 32
barFill.Parent = barBg
Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

-- الواجهة الرئيسية
local MAIN_W = 210
local MAIN_H = 296

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, MAIN_W, 0, MAIN_H)
mainFrame.Position = UDim2.new(0, 14, 0.22, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 23, 31)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Visible = false
mainFrame.Parent = gui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 32, 44)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 18, 25))
})
gradient.Rotation = 90
gradient.Parent = mainFrame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(85, 130, 255)
stroke.Thickness = 1.3
stroke.Transparency = 0.25
stroke.Parent = mainFrame

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 34)
header.BackgroundColor3 = Color3.fromRGB(32, 37, 52)
header.BorderSizePixel = 0
header.Parent = mainFrame
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -68, 1, 0)
titleLbl.Position = UDim2.new(0, 10, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = SCRIPT_BRAND
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.TextColor3 = Color3.fromRGB(245, 248, 255)
titleLbl.TextSize = 13
titleLbl.Font = Enum.Font.GothamBold
titleLbl.Parent = header

local bioBtn = Instance.new("TextButton")
bioBtn.Size = UDim2.new(0, 24, 0, 24)
bioBtn.Position = UDim2.new(1, -56, 0.5, -12)
bioBtn.BackgroundColor3 = Color3.fromRGB(55, 70, 105)
bioBtn.BorderSizePixel = 0
bioBtn.Text = "i"
bioBtn.TextColor3 = Color3.new(1, 1, 1)
bioBtn.TextSize = 13
bioBtn.Font = Enum.Font.GothamBold
bioBtn.Parent = header
Instance.new("UICorner", bioBtn).CornerRadius = UDim.new(0, 6)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 24, 0, 24)
minBtn.Position = UDim2.new(1, -28, 0.5, -12)
minBtn.BackgroundColor3 = Color3.fromRGB(50, 58, 82)
minBtn.BorderSizePixel = 0
minBtn.Text = "-"
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.TextSize = 14
minBtn.Font = Enum.Font.GothamBold
minBtn.Parent = header
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 1, -34)
body.Position = UDim2.new(0, 0, 0, 34)
body.BackgroundTransparency = 1
body.Parent = mainFrame

local bioBox = Instance.new("TextLabel")
bioBox.Size = UDim2.new(1, -16, 0, 66)
bioBox.Position = UDim2.new(0, 8, 0, 6)
bioBox.BackgroundColor3 = Color3.fromRGB(26, 30, 42)
bioBox.BorderSizePixel = 0
bioBox.Text = SCRIPT_BIO
bioBox.TextWrapped = true
bioBox.TextColor3 = Color3.fromRGB(215, 224, 245)
bioBox.TextSize = 10
bioBox.Font = Enum.Font.Gotham
bioBox.Visible = false
bioBox.Parent = body
Instance.new("UICorner", bioBox).CornerRadius = UDim.new(0, 7)

local controlsFrame = Instance.new("Frame")
controlsFrame.Size = UDim2.new(1, 0, 1, 0)
controlsFrame.BackgroundTransparency = 1
controlsFrame.Parent = body

local function makeBtn(text, yPos, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -16, 0, 27)
	b.Position = UDim2.new(0, 8, 0, yPos)
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Text = text
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextSize = 11
	b.Font = Enum.Font.GothamBold
	b.Parent = controlsFrame
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	return b
end

local guardBtn = makeBtn("حماية ضد الدفع: OFF", 6, Color3.fromRGB(165, 90, 25))
local antiFallBtn = makeBtn("مضاد السقوط: ON", 38, Color3.fromRGB(30, 145, 120))
local flyBtn = makeBtn("طيران: OFF", 70, Color3.fromRGB(35, 150, 80))
local hoverBtn = makeBtn("تثبيت الطيران: ON", 102, Color3.fromRGB(35, 115, 145))
local noclipBtn = makeBtn("اختراق الجدران: OFF", 134, Color3.fromRGB(120, 60, 160))
local tpBtn = makeBtn("انتقال مستمر: OFF", 166, Color3.fromRGB(40, 120, 185))
local speedBtn = makeBtn("سرعة الطيران: " .. speeds[speedIdx], 198, Color3.fromRGB(70, 80, 175))

local creditLbl = Instance.new("TextLabel")
creditLbl.Size = UDim2.new(1, -16, 0, 20)
creditLbl.Position = UDim2.new(0, 8, 0, 234)
creditLbl.BackgroundTransparency = 1
creditLbl.Text = SCRIPT_CREDIT
creditLbl.TextColor3 = Color3.fromRGB(150, 165, 200)
creditLbl.TextSize = 11
creditLbl.Font = Enum.Font.GothamBold
creditLbl.Parent = controlsFrame

local marker = Instance.new("Frame")
marker.Size = UDim2.new(0, 22, 0, 22)
marker.AnchorPoint = Vector2.new(0.5, 0.5)
marker.Position = UDim2.new(0.5, 0, 0.5, 0)
marker.BackgroundColor3 = Color3.fromRGB(0, 210, 255)
marker.BorderSizePixel = 2
marker.BorderColor3 = Color3.new(1, 1, 1)
marker.Visible = false
marker.ZIndex = 20
marker.Parent = gui
Instance.new("UICorner", marker).CornerRadius = UDim.new(1, 0)

local function setTpMode(state)
	tpPick = state
	marker.Visible = state
	if state then
		tpBtn.Text = "انتقال مستمر: ON (اضغط لإيقافه)"
		tpBtn.BackgroundColor3 = Color3.fromRGB(25, 165, 225)
	else
		tpBtn.Text = "انتقال مستمر: OFF"
		tpBtn.BackgroundColor3 = Color3.fromRGB(40, 120, 185)
	end
end

local function teleportToScreenPos(screenPos)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local ray = Camera:ViewportPointToRay(screenPos.X, screenPos.Y)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {char}
	params.FilterType = Enum.RaycastFilterType.Exclude

	local result = workspace:Raycast(ray.Origin, ray.Direction * 1500, params)
	local targetPos = result and (result.Position + Vector3.new(0, 3.5, 0)) or (ray.Origin + ray.Direction * 80)

	if bv then bv.Velocity = Vector3.zero end
	root.CFrame = CFrame.new(targetPos, targetPos + Camera.CFrame.LookVector)
end

local function stopFlight()
	flyEnabled = false
	flyBtn.Text = "طيران: OFF"
	flyBtn.BackgroundColor3 = Color3.fromRGB(35, 150, 80)
	if bv then bv:Destroy() bv = nil end
	if bg then bg:Destroy() bg = nil end
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
end

local function startFlight()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not root then return end
	stopFlight()
	flyEnabled = true
	flyBtn.Text = "طيران: ON"
	flyBtn.BackgroundColor3 = Color3.fromRGB(25, 180, 95)
	hum.PlatformStand = true

	bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.one * 1e6
	bv.Velocity = Vector3.zero
	bv.Parent = root

	bg = Instance.new("BodyGyro")
	bg.MaxTorque = Vector3.one * 1e6
	bg.P = 3500
	bg.CFrame = root.CFrame
	bg.Parent = root
end

local function syncLayout()
	if minimized then
		body.Visible = false
		minBtn.Text = "+"
		mainFrame.Size = UDim2.new(0, MAIN_W, 0, 34)
		return
	end
	body.Visible = true
	minBtn.Text = "-"
	bioBox.Visible = showBio
	controlsFrame.Visible = not showBio
	mainFrame.Size = showBio and UDim2.new(0, MAIN_W, 0, 114) or UDim2.new(0, MAIN_W, 0, MAIN_H)
end

bioBtn.Activated:Connect(function()
	showBio = not showBio
	syncLayout()
end)

minBtn.Activated:Connect(function()
	minimized = not minimized
	syncLayout()
end)

guardBtn.Activated:Connect(function()
	guardEnabled = not guardEnabled
	guardBtn.Text = guardEnabled and "حماية ضد الدفع: ON" or "حماية ضد الدفع: OFF"
	guardBtn.BackgroundColor3 = guardEnabled and Color3.fromRGB(205, 115, 30) or Color3.fromRGB(165, 90, 25)
end)

antiFallBtn.Activated:Connect(function()
	antiFallEnabled = not antiFallEnabled
	antiFallBtn.Text = antiFallEnabled and "مضاد السقوط: ON" or "مضاد السقوط: OFF"
	antiFallBtn.BackgroundColor3 = antiFallEnabled and Color3.fromRGB(30, 145, 120) or Color3.fromRGB(70, 75, 90)
end)

flyBtn.Activated:Connect(function()
	if flyEnabled then stopFlight() else startFlight() end
end)

hoverBtn.Activated:Connect(function()
	hoverLock = not hoverLock
	hoverBtn.Text = hoverLock and "تثبيت الطيران: ON" or "تثبيت الطيران: OFF"
	hoverBtn.BackgroundColor3 = hoverLock and Color3.fromRGB(35, 115, 145) or Color3.fromRGB(70, 75, 90)
end)

noclipBtn.Activated:Connect(function()
	noclipEnabled = not noclipEnabled
	noclipBtn.Text = noclipEnabled and "اختراق الجدران: ON" or "اختراق الجدران: OFF"
	noclipBtn.BackgroundColor3 = noclipEnabled and Color3.fromRGB(160, 80, 205) or Color3.fromRGB(120, 60, 160)
end)

tpBtn.Activated:Connect(function()
	setTpMode(not tpPick)
end)

speedBtn.Activated:Connect(function()
	speedIdx = (speedIdx % #speeds) + 1
	speedBtn.Text = "سرعة الطيران: " .. speeds[speedIdx]
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not tpPick then return end
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		local pos = input.Position
		local fPos, fSize = mainFrame.AbsolutePosition, mainFrame.AbsoluteSize
		local insideFrame = pos.X >= fPos.X and pos.X <= fPos.X + fSize.X and pos.Y >= fPos.Y and pos.Y <= fPos.Y + fSize.Y
		if not insideFrame then
			marker.Position = UDim2.fromOffset(pos.X, pos.Y)
			teleportToScreenPos(pos)
		end
	end
end)

local function protectBrandAndUi()
	if not gui.Parent then
		gui.Parent = playerGui
	end
	if loadFrame.Visible then
		if not loadFrame.Parent then
			loadFrame.Parent = gui
		end
		if loadCreditLbl.Text ~= SCRIPT_LOAD_CREDIT then
			loadCreditLbl.Text = SCRIPT_LOAD_CREDIT
		end
		if loadDiscordLbl.Text ~= SCRIPT_DISCORD then
			loadDiscordLbl.Text = SCRIPT_DISCORD
		end
		return
	end
	if not mainFrame.Parent then
		mainFrame.Parent = gui
	end
	if titleLbl.Text ~= SCRIPT_BRAND then
		titleLbl.Text = SCRIPT_BRAND
	end
	if bioBox.Text ~= SCRIPT_BIO then
		bioBox.Text = SCRIPT_BIO
	end
	if creditLbl.Text ~= SCRIPT_CREDIT then
		creditLbl.Text = SCRIPT_CREDIT
	end
	mainFrame.Visible = true
end

RunService.Stepped:Connect(function()
	local char = player.Character
	if not char then return end
	if noclipEnabled or flyEnabled then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end
end)

RunService.RenderStepped:Connect(function(dt)
	pcall(protectBrandAndUi)

	if fallCooldown > 0 then
		fallCooldown = math.max(0, fallCooldown - dt)
	end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not root then return end

	if guardEnabled then
		for _, child in ipairs(root:GetChildren()) do
			if child ~= bv and child ~= bg and (child:IsA("BodyVelocity") or child:IsA("BodyGyro") or child:IsA("LinearVelocity")) then
				child:Destroy()
			end
		end
		if not flyEnabled and hum.PlatformStand then
			hum.PlatformStand = false
		end
	end

	if antiFallEnabled and not flyEnabled then
		local velY = root.AssemblyLinearVelocity.Y
		local isFallingFast = (velY < -65) or (root.Position.Y < -35)
		if isFallingFast and lastSafeCFrame and fallCooldown <= 0 then
			fallCooldown = 0.6
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.CFrame = lastSafeCFrame + Vector3.new(0, 2, 0)
		elseif not isFallingFast and root.Position.Y > -20 and hum:GetState() ~= Enum.HumanoidStateType.Freefall then
			lastSafeCFrame = root.CFrame
		end
	end

	if flyEnabled and bv and bg then
		local move = hum.MoveDirection
		local look = Camera.CFrame.LookVector
		local right = Camera.CFrame.RightVector
		local flatLook = Vector3.new(look.X, 0, look.Z)
		local flatRight = Vector3.new(right.X, 0, right.Z)
		if flatLook.Magnitude > 0 then flatLook = flatLook.Unit end
		if flatRight.Magnitude > 0 then flatRight = flatRight.Unit end

		local forwardAmt = move:Dot(flatLook)
		local rightAmt = move:Dot(flatRight)

		local dir = (flatRight * rightAmt) + (look * forwardAmt)
		if dir.Magnitude > 0 then
			dir = dir.Unit
			bv.Velocity = dir * speeds[speedIdx]
		elseif hoverLock then
			bv.Velocity = Vector3.zero
		else
			bv.Velocity = Vector3.new(0, -12, 0)
		end
		bg.CFrame = CFrame.lookAt(root.Position, root.Position + look)
	end
end)

player.CharacterAdded:Connect(function()
	setTpMode(false)
	stopFlight()
	lastSafeCFrame = nil
	fallCooldown = 0
end)

task.spawn(function()
	local tween = TweenService:Create(
		barFill,
		TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = UDim2.new(1, 0, 1, 0) }
	)
	tween:Play()
	tween.Completed:Wait()
	loadTitle.Text = "اكتمل التحميل!"
	task.wait(0.25)
	loadFrame.Visible = false
	mainFrame.Visible = true
end)
