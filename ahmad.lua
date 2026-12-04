local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local Camera = workspace.CurrentCamera

local WEBHOOK_URL = "" -- ضع رابط Webhook هنا إذا أردت إشعار الديسكورد

local SCRIPT_BRAND = "أحمد • تايم بومب وطيران"
local SCRIPT_CREDIT = "حقوق احمد • ديسكورد: 8ypv"
local SCRIPT_LOAD_CREDIT = "حقوق احمد"
local SCRIPT_DISCORD = "Discord: 8ypv"
local SCRIPT_BIO = "سكربت متكامل بثلاث قوائم: قائمة الطيران وقائمة تايم بومب مع تقليل الجودة لتخفيف اللاج ومنع تكرار الأخطاء."

local player = Players.LocalPlayer

-- متغيرات الطيران والحركة
local speeds = {45, 75, 120, 180, 260}
local speedIdx = 2
local ultraSpeeds = {120, 180, 240, 300}
local ultraIdx = 1
local ultraEnabled = false
local flyEnabled = false
local hoverLock = true
local guardEnabled = true
local antiFallEnabled = true
local noclipEnabled = false
local tpPick = false
local bv, bg
local lastSafeCFrame = nil
local fallCooldown = 0
local defaultWalkSpeed = 16
local defaultJumpPower = 50
local defaultJumpHeight = 7.2

-- متغيرات تايم بومب، تقليل الجودة، ومنع التكرار
local tbAimbotEnabled = false
local tbAutoPassEnabled = false
local tbEscapeEnabled = false
local tbPassAndRunEnabled = false
local tbFastSpinEnabled = false
local tbSafeGuardEnabled = true
local antiRepeatEnabled = true
local lowQualityLagEnabled = false
local afkModeEnabled = false
local autoJoinPeopleEnabled = false

local aimFovRadius = 120
local aimSmoothness = 0.25
local aimMaxTurnDegPerSec = 430
local aimMaxDistance = 550
local aimLastStepClock = os.clock()
local aimCooldown = 0
local spinSpeedRadPerSec = 28
local passStepCooldown = 0
local passReachRange = 120
local escapeStrafeDir = 1
local escapeSwitchTimer = 0
local postPassFleeTimer = 0
local afkPulseTimer = 0
local rejoinCooldown = 0
local isTeleportingMatch = false
local lagSweepTimer = 0
local passedTargetCooldowns = {}
local hiddenVisualParts = {}
local disabledParticles = {}

-- حالة القوائم الثلاث
local minimized = false
local showBio = false
local activeView = "HUB" -- "HUB" | "FLY" | "TIMEBOMB"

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
local oldGui = playerGui:FindFirstChild("AhmadTimeBombFlyGui")
if oldGui then
	pcall(function() oldGui:Destroy() end)
end

local gui = Instance.new("ScreenGui")
gui.Name = "AhmadTimeBombFlyGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- دائرة الإيمبوت الملونة للعدو في تايم بومب
local aimCircle = Instance.new("Frame")
aimCircle.Name = "TimeBombAimCircle"
aimCircle.Size = UDim2.fromOffset(aimFovRadius * 2, aimFovRadius * 2)
aimCircle.AnchorPoint = Vector2.new(0.5, 0.5)
aimCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
aimCircle.BackgroundColor3 = Color3.fromRGB(0, 255, 200)
aimCircle.BackgroundTransparency = 0.92
aimCircle.BorderSizePixel = 0
aimCircle.Visible = false
aimCircle.ZIndex = 15
aimCircle.Parent = gui
Instance.new("UICorner", aimCircle).CornerRadius = UDim.new(1, 0)

local aimStroke = Instance.new("UIStroke")
aimStroke.Color = Color3.fromRGB(255, 65, 130)
aimStroke.Thickness = 2.2
aimStroke.Transparency = 0.1
aimStroke.Parent = aimCircle

local aimCenterDot = Instance.new("Frame")
aimCenterDot.Size = UDim2.fromOffset(6, 6)
aimCenterDot.AnchorPoint = Vector2.new(0.5, 0.5)
aimCenterDot.Position = UDim2.new(0.5, 0, 0.5, 0)
aimCenterDot.BackgroundColor3 = Color3.new(1, 1, 1)
aimCenterDot.BorderSizePixel = 0
aimCenterDot.Parent = aimCircle
Instance.new("UICorner", aimCenterDot).CornerRadius = UDim.new(1, 0)

-- شاشة التحميل
local loadFrame = Instance.new("Frame")
loadFrame.Size = UDim2.new(0, 240, 0, 128)
loadFrame.Position = UDim2.new(0.5, -120, 0.5, -64)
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

-- الإطار الرئيسي للثلاث قوائم
local MAIN_W = 232
local MAIN_H = 428

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, MAIN_W, 0, MAIN_H)
mainFrame.Position = UDim2.new(0, 14, 0.08, 0)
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
titleLbl.TextSize = 12
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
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
bioBox.Size = UDim2.new(1, -16, 0, 68)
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

-- شريط التنقل بين القوائم الثلاث
local navBar = Instance.new("Frame")
navBar.Size = UDim2.new(1, -16, 0, 26)
navBar.Position = UDim2.new(0, 8, 0, 6)
navBar.BackgroundColor3 = Color3.fromRGB(16, 19, 28)
navBar.BorderSizePixel = 0
navBar.Parent = body
Instance.new("UICorner", navBar).CornerRadius = UDim.new(0, 7)

local function makeNavTab(text, xScale, xOffset, wScale, wOffset, color)
	local t = Instance.new("TextButton")
	t.Size = UDim2.new(wScale, wOffset, 1, -4)
	t.Position = UDim2.new(xScale, xOffset, 0, 2)
	t.BackgroundColor3 = color
	t.BorderSizePixel = 0
	t.Text = text
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextSize = 10
	t.Font = Enum.Font.GothamBold
	t.Parent = navBar
	Instance.new("UICorner", t).CornerRadius = UDim.new(0, 6)
	return t
end

local tabHub = makeNavTab("القوائم", 0, 2, 0.33, -2, Color3.fromRGB(65, 110, 220))
local tabFly = makeNavTab("طيران", 0.33, 2, 0.33, -2, Color3.fromRGB(38, 46, 66))
local tabBomb = makeNavTab("تايم بومب", 0.66, 2, 0.34, -4, Color3.fromRGB(38, 46, 66))

local function makeBtn(parent, text, yPos, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -16, 0, 27)
	b.Position = UDim2.new(0, 8, 0, yPos)
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Text = text
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextSize = 11
	b.Font = Enum.Font.GothamBold
	b.Parent = parent
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	return b
end

-- 1) قائمة الاختيار (Hub)
local hubPage = Instance.new("Frame")
hubPage.Size = UDim2.new(1, 0, 1, -36)
hubPage.Position = UDim2.new(0, 0, 0, 36)
hubPage.BackgroundTransparency = 1
hubPage.Parent = body

local hubHint = Instance.new("TextLabel")
hubHint.Size = UDim2.new(1, -16, 0, 32)
hubHint.Position = UDim2.new(0, 8, 0, 4)
hubHint.BackgroundColor3 = Color3.fromRGB(25, 29, 41)
hubHint.BorderSizePixel = 0
hubHint.Text = "اختر القائمة أو فعّل تقليل اللاج / AFK:"
hubHint.TextColor3 = Color3.fromRGB(205, 218, 245)
hubHint.TextSize = 10
hubHint.Font = Enum.Font.GothamBold
hubHint.Parent = hubPage
Instance.new("UICorner", hubHint).CornerRadius = UDim.new(0, 7)

local openFlyMenuBtn = makeBtn(hubPage, "فتح قائمة الطيران", 42, Color3.fromRGB(35, 135, 175))
local openBombMenuBtn = makeBtn(hubPage, "فتح قائمة سكربت تايم بومب", 74, Color3.fromRGB(185, 65, 95))
local quickBombEnterBtn = makeBtn(hubPage, "دخول سريع: تفعيل تايم بومب", 106, Color3.fromRGB(145, 55, 180))
local hubLowQualityBtn = makeBtn(hubPage, "تقليل الجودة (مضاد لاج): OFF", 138, Color3.fromRGB(45, 125, 185))
local hubAfkBtn = makeBtn(hubPage, "وضع AFK: OFF", 170, Color3.fromRGB(95, 80, 165))
local hubJoinPeopleBtn = makeBtn(hubPage, "دخول مع الناس: OFF", 202, Color3.fromRGB(30, 135, 125))

-- 2) قائمة الطيران
local flyPage = Instance.new("Frame")
flyPage.Size = UDim2.new(1, 0, 1, -36)
flyPage.Position = UDim2.new(0, 0, 0, 36)
flyPage.BackgroundTransparency = 1
flyPage.Visible = false
flyPage.Parent = body

local guardBtn = makeBtn(flyPage, "حماية ضد الدفع: ON", 4, Color3.fromRGB(205, 115, 30))
local antiFallBtn = makeBtn(flyPage, "مضاد السقوط: ON", 34, Color3.fromRGB(30, 145, 120))
local flyBtn = makeBtn(flyPage, "طيران: OFF", 64, Color3.fromRGB(35, 150, 80))
local hoverBtn = makeBtn(flyPage, "تثبيت الطيران: ON", 94, Color3.fromRGB(35, 115, 145))
local noclipBtn = makeBtn(flyPage, "اختراق الجدران: OFF", 124, Color3.fromRGB(120, 60, 160))
local tpBtn = makeBtn(flyPage, "انتقال مستمر: OFF", 154, Color3.fromRGB(40, 120, 185))
local speedBtn = makeBtn(flyPage, "سرعة الطيران: " .. speeds[speedIdx], 184, Color3.fromRGB(70, 80, 175))
local ultraBtn = makeBtn(flyPage, "سرعة فائقة: OFF (" .. ultraSpeeds[ultraIdx] .. ")", 214, Color3.fromRGB(190, 55, 85))

-- 3) قائمة سكربت تايم بومب
local bombPage = Instance.new("Frame")
bombPage.Size = UDim2.new(1, 0, 1, -36)
bombPage.Position = UDim2.new(0, 0, 0, 36)
bombPage.BackgroundTransparency = 1
bombPage.Visible = false
bombPage.Parent = body

local tbAimBtn = makeBtn(bombPage, "إيمبوت على عدو (رأس): OFF", 4, Color3.fromRGB(145, 45, 175))
local tbPassBtn = makeBtn(bombPage, "إعطاء للعدو قنبلة: OFF", 33, Color3.fromRGB(200, 75, 55))
local tbEscapeBtn = makeBtn(bombPage, "هروب من قنبلة: OFF", 62, Color3.fromRGB(35, 155, 135))
local tbPassAndRunBtn = makeBtn(bombPage, "هروب مع إعطاء: OFF", 91, Color3.fromRGB(215, 110, 35))
local tbSpinBtn = makeBtn(bombPage, "سرعة لف (قنبلة سريعة): OFF", 120, Color3.fromRGB(45, 130, 195))
local tbLowQualityBtn = makeBtn(bombPage, "تقليل الجودة (مضاد لاج): OFF", 149, Color3.fromRGB(45, 125, 185))
local tbAfkBtn = makeBtn(bombPage, "وضع AFK: OFF", 178, Color3.fromRGB(95, 80, 165))
local tbJoinPeopleBtn = makeBtn(bombPage, "دخول مع الناس: OFF", 207, Color3.fromRGB(30, 135, 125))
local tbAntiRepeatBtn = makeBtn(bombPage, "منع تكرار الأخطاء: ON", 236, Color3.fromRGB(45, 135, 215))
local tbGuardBtn = makeBtn(bombPage, "حماية تايم بومب: ON", 265, Color3.fromRGB(30, 145, 115))

local tbStatusBox = Instance.new("TextLabel")
tbStatusBox.Size = UDim2.new(1, -16, 0, 34)
tbStatusBox.Position = UDim2.new(0, 8, 0, 296)
tbStatusBox.BackgroundColor3 = Color3.fromRGB(24, 28, 40)
tbStatusBox.BorderSizePixel = 0
tbStatusBox.Text = "تقليل الجودة يخفف اللاج ويقلل العناصر الثقيلة مع منع تكرار الأخطاء."
tbStatusBox.TextWrapped = true
tbStatusBox.TextColor3 = Color3.fromRGB(205, 220, 245)
tbStatusBox.TextSize = 9
tbStatusBox.Font = Enum.Font.Gotham
tbStatusBox.Parent = bombPage
Instance.new("UICorner", tbStatusBox).CornerRadius = UDim.new(0, 7)

local creditLbl = Instance.new("TextLabel")
creditLbl.Size = UDim2.new(1, -16, 0, 18)
creditLbl.Position = UDim2.new(0, 8, 1, -20)
creditLbl.BackgroundTransparency = 1
creditLbl.Text = SCRIPT_CREDIT
creditLbl.TextColor3 = Color3.fromRGB(150, 165, 200)
creditLbl.TextSize = 11
creditLbl.Font = Enum.Font.GothamBold
creditLbl.Parent = body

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

-- دوال تحديث الواجهة والقوائم الثلاث
local function setActiveView(viewName)
	activeView = viewName
	hubPage.Visible = (viewName == "HUB")
	flyPage.Visible = (viewName == "FLY")
	bombPage.Visible = (viewName == "TIMEBOMB")

	tabHub.BackgroundColor3 = (viewName == "HUB") and Color3.fromRGB(65, 110, 220) or Color3.fromRGB(38, 46, 66)
	tabFly.BackgroundColor3 = (viewName == "FLY") and Color3.fromRGB(35, 135, 175) or Color3.fromRGB(38, 46, 66)
	tabBomb.BackgroundColor3 = (viewName == "TIMEBOMB") and Color3.fromRGB(185, 65, 95) or Color3.fromRGB(38, 46, 66)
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
	navBar.Visible = not showBio
	creditLbl.Visible = not showBio

	if showBio then
		hubPage.Visible = false
		flyPage.Visible = false
		bombPage.Visible = false
		mainFrame.Size = UDim2.new(0, MAIN_W, 0, 116)
		return
	end

	setActiveView(activeView)
	if activeView == "FLY" then
		mainFrame.Size = UDim2.new(0, MAIN_W, 0, 326)
	elseif activeView == "TIMEBOMB" then
		mainFrame.Size = UDim2.new(0, MAIN_W, 0, 424)
	else
		mainFrame.Size = UDim2.new(0, MAIN_W, 0, 324)
	end
end

-- دوال تقليل الجودة وتخفيف اللاج بشكل آمن
local function applyUltraLowQualityMode()
	pcall(function()
		local okSettings, userSettings = pcall(function() return UserSettings() end)
		if okSettings and userSettings then
			local gameSettings = userSettings:FindFirstChildOfClass("UserGameSettings") or userSettings:FindFirstChild("GameSettings")
			if gameSettings then
				pcall(function() gameSettings.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1 end)
			end
		end
	end)

	pcall(function()
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
	end)

	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 1e6
		for _, eff in ipairs(Lighting:GetChildren()) do
			if eff:IsA("PostEffect") or eff:IsA("Atmosphere") then
				eff.Enabled = false
			end
		end
	end)

	pcall(function()
		if workspace.Terrain then
			workspace.Terrain.Decoration = false
			workspace.Terrain.WaterWaveSize = 0
			workspace.Terrain.WaterWaveSpeed = 0
			workspace.Terrain.WaterReflectance = 0
			workspace.Terrain.WaterTransparency = 1
		end
	end)

	local processedCount = 0
	for _, obj in ipairs(workspace:GetDescendants()) do
		processedCount += 1
		if processedCount > 1200 then
			break
		end

		if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
			if obj.Enabled then
				disabledParticles[obj] = true
				obj.Enabled = false
			end
		elseif obj:IsA("BasePart") then
			local char = player.Character
			if not (char and obj:IsDescendantOf(char)) and not obj.Anchored then
				local n = string.lower(obj.Name)
				if n:find("decor") or n:find("leaf") or n:find("foliage") or n:find("prop") or n:find("effect") then
					if obj.LocalTransparencyModifier < 1 and hiddenVisualParts[obj] == nil then
						hiddenVisualParts[obj] = obj.LocalTransparencyModifier
						obj.LocalTransparencyModifier = 1
						obj.CanCollide = false
					end
				end
			end
		end
	end
end

local function restoreQualityMode()
	for effObj, wasEnabled in pairs(disabledParticles) do
		if wasEnabled and effObj and effObj.Parent then
			pcall(function() effObj.Enabled = true end)
		end
	end
	disabledParticles = {}

	for partObj, oldMod in pairs(hiddenVisualParts) do
		if partObj and partObj.Parent then
			pcall(function() partObj.LocalTransparencyModifier = oldMod end)
		end
	end
	hiddenVisualParts = {}

	pcall(function()
		Lighting.GlobalShadows = true
		if workspace.Terrain then
			workspace.Terrain.Decoration = true
		end
	end)
end

local function syncLowQualityButtons()
	local txt = lowQualityLagEnabled and "تقليل الجودة (مضاد لاج): ON" or "تقليل الجودة (مضاد لاج): OFF"
	local col = lowQualityLagEnabled and Color3.fromRGB(35, 165, 225) or Color3.fromRGB(45, 125, 185)
	hubLowQualityBtn.Text = txt
	hubLowQualityBtn.BackgroundColor3 = col
	tbLowQualityBtn.Text = txt
	tbLowQualityBtn.BackgroundColor3 = col
end

local function setLowQualityLagState(state)
	lowQualityLagEnabled = state
	syncLowQualityButtons()
	if lowQualityLagEnabled then
		lagSweepTimer = 0
		applyUltraLowQualityMode()
		tbStatusBox.Text = "تقليل الجودة مفعّل: جودة ضعيفة جداً وتخفيف العناصر الثقيلة لتقليل اللاج."
	else
		restoreQualityMode()
		tbStatusBox.Text = "تم إرجاع إعدادات الجودة الطبيعية."
	end
end

-- دوال الحركة والحماية
local function applyMoveSpeed()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if ultraEnabled then
		hum.WalkSpeed = ultraSpeeds[ultraIdx]
		hum.JumpPower = math.max(defaultJumpPower, 70)
		hum.JumpHeight = math.max(defaultJumpHeight, 11)
	else
		hum.WalkSpeed = defaultWalkSpeed
		hum.JumpPower = defaultJumpPower
		hum.JumpHeight = defaultJumpHeight
	end
end

local function setUltraSpeedState(state)
	ultraEnabled = state
	if ultraEnabled then
		ultraBtn.Text = "سرعة فائقة: ON (" .. ultraSpeeds[ultraIdx] .. ")"
		ultraBtn.BackgroundColor3 = Color3.fromRGB(235, 65, 100)
	else
		ultraBtn.Text = "سرعة فائقة: OFF (" .. ultraSpeeds[ultraIdx] .. ")"
		ultraBtn.BackgroundColor3 = Color3.fromRGB(190, 55, 85)
	end
	applyMoveSpeed()
end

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

-- دخول تلقائي محمي من التكرار المتلاحق
local function joinPeopleMatchNow()
	if isTeleportingMatch then return end
	if antiRepeatEnabled and rejoinCooldown > 0 then return end

	isTeleportingMatch = true
	rejoinCooldown = antiRepeatEnabled and 8.0 or 3.0

	task.spawn(function()
		pcall(function()
			if #Players:GetPlayers() > 1 and game.JobId and game.JobId ~= "" then
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
			else
				TeleportService:Teleport(game.PlaceId, player)
			end
		end)
		task.wait(4.0)
		isTeleportingMatch = false
	end)
end

local function syncAfkButtons()
	local txt = afkModeEnabled and "وضع AFK: ON" or "وضع AFK: OFF"
	local col = afkModeEnabled and Color3.fromRGB(125, 95, 220) or Color3.fromRGB(95, 80, 165)
	hubAfkBtn.Text = txt
	hubAfkBtn.BackgroundColor3 = col
	tbAfkBtn.Text = txt
	tbAfkBtn.BackgroundColor3 = col
end

local function syncJoinPeopleButtons()
	local txt = autoJoinPeopleEnabled and "دخول مع الناس: ON" or "دخول مع الناس: OFF"
	local col = autoJoinPeopleEnabled and Color3.fromRGB(35, 175, 155) or Color3.fromRGB(30, 135, 125)
	hubJoinPeopleBtn.Text = txt
	hubJoinPeopleBtn.BackgroundColor3 = col
	tbJoinPeopleBtn.Text = txt
	tbJoinPeopleBtn.BackgroundColor3 = col
end

local function setAntiRepeatState(state)
	antiRepeatEnabled = state
	if antiRepeatEnabled then
		tbAntiRepeatBtn.Text = "منع تكرار الأخطاء: ON"
		tbAntiRepeatBtn.BackgroundColor3 = Color3.fromRGB(45, 135, 215)
		tbStatusBox.Text = "منع تكرار الأخطاء مفعّل: يمنع تكرار المحاولات الفاشلة والقفزات العشوائية."
	else
		tbAntiRepeatBtn.Text = "منع تكرار الأخطاء: OFF"
		tbAntiRepeatBtn.BackgroundColor3 = Color3.fromRGB(75, 80, 95)
		tbStatusBox.Text = "منع تكرار الأخطاء متوقف."
	end
end

local function setAfkModeState(state)
	afkModeEnabled = state
	syncAfkButtons()
	if afkModeEnabled then
		guardEnabled = true
		antiFallEnabled = true
		guardBtn.Text = "حماية ضد الدفع: ON"
		guardBtn.BackgroundColor3 = Color3.fromRGB(205, 115, 30)
		antiFallBtn.Text = "مضاد السقوط: ON"
		antiFallBtn.BackgroundColor3 = Color3.fromRGB(30, 145, 120)
		tbStatusBox.Text = "وضع AFK مفعّل: حماية ضد الخمول والسقوط والدفع."
	end
end

local function setAutoJoinPeopleState(state)
	autoJoinPeopleEnabled = state
	syncJoinPeopleButtons()
	if autoJoinPeopleEnabled then
		tbStatusBox.Text = "دخول مع الناس مفعّل مع حماية من تكرار محاولات الانتقال."
	end
end

-- دوال تايم بومب
local function doesCharacterHaveBomb(char)
	if not char then return false end
	for _, obj in ipairs(char:GetDescendants()) do
		if obj:IsA("Tool") or obj:IsA("BasePart") or obj:IsA("BillboardGui") or obj:IsA("Highlight") or obj:IsA("ParticleEmitter") then
			local n = string.lower(obj.Name)
			if n:find("bomb") or n:find("tnt") or n:find("time") or n:find("爆") or n:find("قنبلة") then
				return true
			end
		end
	end
	local plr = Players:GetPlayerFromCharacter(char)
	if plr and plr:FindFirstChild("Backpack") then
		for _, tool in ipairs(plr.Backpack:GetChildren()) do
			if tool:IsA("Tool") then
				local n = string.lower(tool.Name)
				if n:find("bomb") or n:find("time") or n:find("tnt") then
					return true
				end
			end
		end
	end
	return false
end

local function isEnemyPlayer(plr)
	if not plr or plr == player then return false end
	if player.Team and plr.Team and player.Team == plr.Team then
		return false
	end
	return true
end

local function isEnemyHeadVisible(targetChar, headPart)
	local origin = Camera.CFrame.Position
	local delta = headPart.Position - origin
	local dist = delta.Magnitude
	if dist <= 0.1 or dist > aimMaxDistance then return false end

	local rayParams = RaycastParams.new()
	local filter = {}
	if player.Character then table.insert(filter, player.Character) end
	if Camera then table.insert(filter, Camera) end
	rayParams.FilterDescendantsInstances = filter
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.IgnoreWater = true

	local hit = workspace:Raycast(origin, delta.Unit * dist, rayParams)
	if not hit or not hit.Instance then return true end
	return hit.Instance:IsDescendantOf(targetChar)
end

local function getBestEnemyHeadInFov()
	local myHum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not myHum or myHum.Health <= 0 then return nil end

	local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
	local bestHead = nil
	local bestDist = aimFovRadius

	for _, plr in ipairs(Players:GetPlayers()) do
		if isEnemyPlayer(plr) and plr.Character then
			local char = plr.Character
			local hum = char:FindFirstChildOfClass("Humanoid")
			local head = char:FindFirstChild("Head")
			if hum and hum.Health > 0 and head and head:IsA("BasePart") then
				local camDist = (head.Position - Camera.CFrame.Position).Magnitude
				if camDist <= aimMaxDistance then
					local screenPoint, onScreen = Camera:WorldToViewportPoint(head.Position)
					if onScreen and screenPoint.Z > 0 then
						local fovDist = (Vector2.new(screenPoint.X, screenPoint.Y) - center).Magnitude
						if fovDist <= bestDist and isEnemyHeadVisible(char, head) then
							bestDist = fovDist
							bestHead = head
						end
					end
				end
			end
		end
	end

	return bestHead
end

local function applyProtectedEnemyAim(targetHead, dt)
	local safeDt = math.clamp(dt or 0.016, 0.001, 0.05)
	local camPos = Camera.CFrame.Position
	local microJitter = Vector3.new(
		math.sin(os.clock() * 18.4) * 0.025,
		math.cos(os.clock() * 22.1) * 0.025,
		math.sin(os.clock() * 16.7) * 0.025
	)
	local aimPos = targetHead.Position + microJitter
	local desired = CFrame.lookAt(camPos, aimPos)

	local maxRad = math.rad(aimMaxTurnDegPerSec * safeDt)
	local curLook = Camera.CFrame.LookVector
	local desLook = desired.LookVector
	local angleRad = math.acos(math.clamp(curLook:Dot(desLook), -1, 1))

	if angleRad <= 1e-4 then
		Camera.CFrame = desired
		return
	end

	local alpha = math.clamp(aimSmoothness * (safeDt * 60), 0.05, 0.8)
	if angleRad > maxRad then
		alpha = math.min(alpha, maxRad / angleRad)
	end

	local blended = curLook:Lerp(desLook, alpha)
	if blended.Magnitude > 1e-4 then
		Camera.CFrame = CFrame.lookAt(camPos, camPos + blended.Unit)
	end
end

local function isPlayerInRepeatCooldown(plr)
	if not antiRepeatEnabled or not plr then return false end
	local untilTime = passedTargetCooldowns[plr.UserId]
	return untilTime and os.clock() < untilTime
end

local function markPlayerPassedCooldown(plr)
	if not antiRepeatEnabled or not plr then return end
	passedTargetCooldowns[plr.UserId] = os.clock() + 1.2
end

local function getNearestEnemyCandidate(myRoot, maxRange)
	local bestRoot, bestPlr = nil, nil
	local bestDist = maxRange or math.huge
	local fallbackRoot, fallbackPlr = nil, nil
	local fallbackDist = maxRange or math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if isEnemyPlayer(plr) and plr.Character then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			local r = plr.Character:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and r then
				local d = (r.Position - myRoot.Position).Magnitude
				if d <= (maxRange or math.huge) then
					if d < fallbackDist then
						fallbackDist = d
						fallbackRoot = r
						fallbackPlr = plr
					end
					if not isPlayerInRepeatCooldown(plr) and d < bestDist then
						bestDist = d
						bestRoot = r
						bestPlr = plr
					end
				end
			end
		end
	end

	if bestRoot then
		return bestRoot, bestDist, bestPlr
	end
	return fallbackRoot, fallbackDist, fallbackPlr
end

local function getNearestBombCarrierRoot(myRoot)
	local nearestRoot = nil
	local nearestDist = math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if isEnemyPlayer(plr) and plr.Character and doesCharacterHaveBomb(plr.Character) then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			local r = plr.Character:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and r then
				local d = (r.Position - myRoot.Position).Magnitude
				if d < nearestDist then
					nearestDist = d
					nearestRoot = r
				end
			end
		end
	end
	return nearestRoot, nearestDist
end

local function performEscapeStep(root, hum, safeDt)
	local carrierRoot, carrierDist = getNearestBombCarrierRoot(root)
	local enemyRoot, enemyDist = getNearestEnemyCandidate(root, 85)
	local threatRoot = carrierRoot or ((enemyDist and enemyDist < 30) and enemyRoot or nil)
	local moveSpeed = math.max(hum.WalkSpeed, 36)
	local moveDir

	if threatRoot then
		local away = Vector3.new(root.Position.X - threatRoot.Position.X, 0, root.Position.Z - threatRoot.Position.Z)
		if away.Magnitude < 0.1 then
			away = Camera.CFrame.LookVector * Vector3.new(1, 0, 1)
		end
		away = away.Unit
		local side = Vector3.new(-away.Z, 0, away.X) * escapeStrafeDir
		moveDir = (away * 0.8 + side * 0.45).Unit
	else
		local angle = os.clock() * 1.75 * escapeStrafeDir
		moveDir = Vector3.new(math.cos(angle), 0, math.sin(angle)).Unit
	end

	local nextPos = root.Position + (moveDir * moveSpeed * safeDt)
	hum:Move(moveDir, false)
	root.CFrame = CFrame.lookAt(nextPos, nextPos + moveDir)
	root.AssemblyLinearVelocity = Vector3.new(moveDir.X * moveSpeed, math.max(root.AssemblyLinearVelocity.Y, -10), moveDir.Z * moveSpeed)
end

local function applyTimeBombActions(char, hum, root, dt)
	local safeDt = math.clamp(dt or 0.016, 0.001, 0.05)
	local hasBomb = doesCharacterHaveBomb(char)

	escapeSwitchTimer += safeDt
	if escapeSwitchTimer >= 0.6 then
		escapeSwitchTimer = 0
		escapeStrafeDir = -escapeStrafeDir
	end

	if tbPassAndRunEnabled and hasBomb then
		postPassFleeTimer = 1.35
	end

	if tbFastSpinEnabled and (hasBomb or tbAutoPassEnabled or tbPassAndRunEnabled) then
		local currentPos = root.Position
		local _, yaw, _ = root.CFrame:ToEulerAnglesYXZ()
		local nextYaw = yaw + (spinSpeedRadPerSec * safeDt)
		local targetFlat = CFrame.new(currentPos) * CFrame.Angles(0, nextYaw, 0)
		root.CFrame = root.CFrame:Lerp(targetFlat, math.clamp(safeDt * 26, 0.25, 0.92))
		root.AssemblyAngularVelocity = Vector3.new(0, math.clamp(spinSpeedRadPerSec, 0, 36), 0)
	end

	if tbPassAndRunEnabled then
		if hasBomb then
			local enemyRoot, enemyDist, enemyPlr = getNearestEnemyCandidate(root, passReachRange)
			if enemyRoot then
				local toEnemy = enemyRoot.Position - root.Position
				local flatDir = Vector3.new(toEnemy.X, 0, toEnemy.Z)
				if flatDir.Magnitude > 0.2 then
					flatDir = flatDir.Unit
					local passSpeed = math.max(hum.WalkSpeed, 48)
					if enemyDist > 3.0 then
						local stepDist = math.min(enemyDist - 1.6, passSpeed * safeDt * 1.35)
						local desiredPos = root.Position + (flatDir * stepDist)
						root.CFrame = CFrame.lookAt(desiredPos, Vector3.new(enemyRoot.Position.X, desiredPos.Y, enemyRoot.Position.Z))
						root.AssemblyLinearVelocity = Vector3.new(flatDir.X * passSpeed, math.max(root.AssemblyLinearVelocity.Y, -8), flatDir.Z * passSpeed)
					else
						local passPos = enemyRoot.Position - (flatDir * 1.6)
						root.CFrame = CFrame.lookAt(passPos, Vector3.new(enemyRoot.Position.X, passPos.Y, enemyRoot.Position.Z))
						markPlayerPassedCooldown(enemyPlr)
						postPassFleeTimer = 1.35
					end
					return
				end
			end
		elseif postPassFleeTimer > 0 then
			performEscapeStep(root, hum, safeDt)
			return
		end
	end

	if tbAutoPassEnabled and hasBomb and passStepCooldown <= 0 then
		local enemyRoot, enemyDist, enemyPlr = getNearestEnemyCandidate(root, passReachRange)
		if enemyRoot then
			local toEnemy = enemyRoot.Position - root.Position
			local flatDir = Vector3.new(toEnemy.X, 0, toEnemy.Z)
			if flatDir.Magnitude > 0.2 then
				flatDir = flatDir.Unit
				local passSpeed = math.max(hum.WalkSpeed, 46)
				if enemyDist > 3.2 then
					local stepDist = math.min(enemyDist - 1.8, passSpeed * safeDt * 1.35)
					local desiredPos = root.Position + (flatDir * stepDist)
					root.CFrame = CFrame.lookAt(desiredPos, Vector3.new(enemyRoot.Position.X, desiredPos.Y, enemyRoot.Position.Z))
					root.AssemblyLinearVelocity = Vector3.new(flatDir.X * passSpeed, math.max(root.AssemblyLinearVelocity.Y, -8), flatDir.Z * passSpeed)
				else
					local passPos = enemyRoot.Position - (flatDir * 1.8)
					root.CFrame = CFrame.lookAt(passPos, Vector3.new(enemyRoot.Position.X, passPos.Y, enemyRoot.Position.Z))
					markPlayerPassedCooldown(enemyPlr)
					passStepCooldown = antiRepeatEnabled and 0.14 or 0.03
				end
				return
			end
		end
	end

	if tbEscapeEnabled and not hasBomb then
		performEscapeStep(root, hum, safeDt)
	end
end

local function setTimeBombAimState(state)
	tbAimbotEnabled = state
	aimCircle.Visible = tbAimbotEnabled
	aimLastStepClock = os.clock()
	if tbAimbotEnabled then
		tbAimBtn.Text = "إيمبوت على عدو (رأس): ON"
		tbAimBtn.BackgroundColor3 = Color3.fromRGB(190, 60, 225)
	else
		tbAimBtn.Text = "إيمبوت على عدو (رأس): OFF"
		tbAimBtn.BackgroundColor3 = Color3.fromRGB(145, 45, 175)
	end
end

local function setTimeBombPassState(state)
	tbAutoPassEnabled = state
	if tbAutoPassEnabled then
		tbPassBtn.Text = "إعطاء للعدو قنبلة: ON"
		tbPassBtn.BackgroundColor3 = Color3.fromRGB(235, 95, 55)
	else
		tbPassBtn.Text = "إعطاء للعدو قنبلة: OFF"
		tbPassBtn.BackgroundColor3 = Color3.fromRGB(200, 75, 55)
	end
end

local function setTimeBombEscapeState(state)
	tbEscapeEnabled = state
	if tbEscapeEnabled then
		tbEscapeBtn.Text = "هروب من قنبلة: ON"
		tbEscapeBtn.BackgroundColor3 = Color3.fromRGB(35, 185, 155)
	else
		tbEscapeBtn.Text = "هروب من قنبلة: OFF"
		tbEscapeBtn.BackgroundColor3 = Color3.fromRGB(35, 155, 135)
	end
end

local function setTimeBombPassAndRunState(state)
	tbPassAndRunEnabled = state
	if tbPassAndRunEnabled then
		tbPassAndRunBtn.Text = "هروب مع إعطاء: ON"
		tbPassAndRunBtn.BackgroundColor3 = Color3.fromRGB(245, 130, 40)
	else
		tbPassAndRunBtn.Text = "هروب مع إعطاء: OFF"
		tbPassAndRunBtn.BackgroundColor3 = Color3.fromRGB(215, 110, 35)
	end
end

local function setTimeBombSpinState(state)
	tbFastSpinEnabled = state
	if tbFastSpinEnabled then
		tbSpinBtn.Text = "سرعة لف (قنبلة سريعة): ON"
		tbSpinBtn.BackgroundColor3 = Color3.fromRGB(35, 165, 225)
	else
		tbSpinBtn.Text = "سرعة لف (قنبلة سريعة): OFF"
		tbSpinBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 195)
	end
end

local function setTimeBombGuardState(state)
	tbSafeGuardEnabled = state
	if tbSafeGuardEnabled then
		tbGuardBtn.Text = "حماية تايم بومب: ON"
		tbGuardBtn.BackgroundColor3 = Color3.fromRGB(30, 145, 115)
	else
		tbGuardBtn.Text = "حماية تايم بومب: OFF"
		tbGuardBtn.BackgroundColor3 = Color3.fromRGB(75, 80, 95)
	end
end

local function activateTimeBombSuite()
	setActiveView("TIMEBOMB")
	setTimeBombAimState(true)
	setTimeBombPassAndRunState(true)
	setTimeBombSpinState(true)
	setTimeBombGuardState(true)
	setAntiRepeatState(true)
	guardEnabled = true
	antiFallEnabled = true
	guardBtn.Text = "حماية ضد الدفع: ON"
	guardBtn.BackgroundColor3 = Color3.fromRGB(205, 115, 30)
	antiFallBtn.Text = "مضاد السقوط: ON"
	antiFallBtn.BackgroundColor3 = Color3.fromRGB(30, 145, 120)
	tbStatusBox.Text = "تم تفعيل وضع تايم بومب بالكامل مع منع تكرار الأخطاء."
end

player.Idled:Connect(function()
	if afkModeEnabled then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end)

-- أحداث الأزرار
tabHub.Activated:Connect(function()
	showBio = false
	setActiveView("HUB")
	syncLayout()
end)

tabFly.Activated:Connect(function()
	showBio = false
	setActiveView("FLY")
	syncLayout()
end)

tabBomb.Activated:Connect(function()
	showBio = false
	setActiveView("TIMEBOMB")
	syncLayout()
end)

openFlyMenuBtn.Activated:Connect(function()
	showBio = false
	setActiveView("FLY")
	syncLayout()
end)

openBombMenuBtn.Activated:Connect(function()
	showBio = false
	setActiveView("TIMEBOMB")
	syncLayout()
end)

quickBombEnterBtn.Activated:Connect(function()
	showBio = false
	activateTimeBombSuite()
	syncLayout()
end)

hubLowQualityBtn.Activated:Connect(function()
	setLowQualityLagState(not lowQualityLagEnabled)
end)

tbLowQualityBtn.Activated:Connect(function()
	setLowQualityLagState(not lowQualityLagEnabled)
end)

hubAfkBtn.Activated:Connect(function()
	setAfkModeState(not afkModeEnabled)
end)

tbAfkBtn.Activated:Connect(function()
	setAfkModeState(not afkModeEnabled)
end)

hubJoinPeopleBtn.Activated:Connect(function()
	local nextState = not autoJoinPeopleEnabled
	setAutoJoinPeopleState(nextState)
	if nextState then
		joinPeopleMatchNow()
	end
end)

tbJoinPeopleBtn.Activated:Connect(function()
	local nextState = not autoJoinPeopleEnabled
	setAutoJoinPeopleState(nextState)
	if nextState then
		joinPeopleMatchNow()
	end
end)

tbAntiRepeatBtn.Activated:Connect(function()
	setAntiRepeatState(not antiRepeatEnabled)
end)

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

ultraBtn.Activated:Connect(function()
	if not ultraEnabled then
		setUltraSpeedState(true)
	else
		if ultraIdx < #ultraSpeeds then
			ultraIdx += 1
			setUltraSpeedState(true)
		else
			ultraIdx = 1
			setUltraSpeedState(false)
		end
	end
end)

tbAimBtn.Activated:Connect(function()
	setTimeBombAimState(not tbAimbotEnabled)
end)

tbPassBtn.Activated:Connect(function()
	setTimeBombPassState(not tbAutoPassEnabled)
end)

tbEscapeBtn.Activated:Connect(function()
	setTimeBombEscapeState(not tbEscapeEnabled)
end)

tbPassAndRunBtn.Activated:Connect(function()
	setTimeBombPassAndRunState(not tbPassAndRunEnabled)
end)

tbSpinBtn.Activated:Connect(function()
	setTimeBombSpinState(not tbFastSpinEnabled)
end)

tbGuardBtn.Activated:Connect(function()
	setTimeBombGuardState(not tbSafeGuardEnabled)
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
	aimCircle.Visible = tbAimbotEnabled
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
	if aimCooldown > 0 then
		aimCooldown = math.max(0, aimCooldown - dt)
	end
	if passStepCooldown > 0 then
		passStepCooldown = math.max(0, passStepCooldown - dt)
	end
	if postPassFleeTimer > 0 then
		postPassFleeTimer = math.max(0, postPassFleeTimer - dt)
	end
	if rejoinCooldown > 0 then
		rejoinCooldown = math.max(0, rejoinCooldown - dt)
	end

	-- تحديث دوري خفيف لتقليل الجودة وتخفيف اللاج
	if lowQualityLagEnabled then
		lagSweepTimer += dt
		local sweepInterval = antiRepeatEnabled and 6.0 or 2.5
		if lagSweepTimer >= sweepInterval then
			lagSweepTimer = 0
			applyUltraLowQualityMode()
		end
	end

	if afkModeEnabled then
		afkPulseTimer += dt
		if afkPulseTimer >= 45 then
			afkPulseTimer = 0
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end
	end

	if autoJoinPeopleEnabled and #Players:GetPlayers() <= 1 and not isTeleportingMatch and (not antiRepeatEnabled or rejoinCooldown <= 0) then
		joinPeopleMatchNow()
	end

	if tbAimbotEnabled then
		local hue = (os.clock() * 0.45) % 1
		local rainbowColor = Color3.fromHSV(hue, 0.9, 1)
		aimStroke.Color = rainbowColor
		aimCircle.BackgroundColor3 = rainbowColor

		local nowClock = os.clock()
		local stepDt = math.min(dt or 0.016, nowClock - aimLastStepClock)
		aimLastStepClock = nowClock

		local okEnemy, enemyHead = pcall(getBestEnemyHeadInFov)
		if okEnemy and enemyHead and aimCooldown <= 0 then
			aimStroke.Color = Color3.fromRGB(255, 230, 50)
			pcall(applyProtectedEnemyAim, enemyHead, stepDt)
		end
	end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not root then return end

	if ultraEnabled and hum.WalkSpeed ~= ultraSpeeds[ultraIdx] then
		applyMoveSpeed()
	end

	if tbAutoPassEnabled or tbEscapeEnabled or tbPassAndRunEnabled or tbFastSpinEnabled then
		pcall(applyTimeBombActions, char, hum, root, dt)
	end

	if guardEnabled or afkModeEnabled or (tbSafeGuardEnabled and (tbAutoPassEnabled or tbEscapeEnabled or tbPassAndRunEnabled or tbFastSpinEnabled)) then
		for _, child in ipairs(root:GetChildren()) do
			if child ~= bv and child ~= bg and (child:IsA("BodyVelocity") or child:IsA("BodyGyro") or child:IsA("LinearVelocity")) then
				child:Destroy()
			end
		end
		if not flyEnabled and hum.PlatformStand then
			hum.PlatformStand = false
		end
		if root.AssemblyLinearVelocity.Magnitude > 380 then
			root.AssemblyLinearVelocity = root.AssemblyLinearVelocity.Unit * 180
		end
	end

	if (antiFallEnabled or afkModeEnabled or tbSafeGuardEnabled) and not flyEnabled then
		local velY = root.AssemblyLinearVelocity.Y
		local isFallingFast = (velY < -65) or (root.Position.Y < -35)
		local recoveryCooldown = antiRepeatEnabled and 1.1 or 0.5
		if isFallingFast and lastSafeCFrame and fallCooldown <= 0 then
			fallCooldown = recoveryCooldown
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.CFrame = lastSafeCFrame + Vector3.new(0, 2, 0)
		elseif not isFallingFast and root.Position.Y > -20 and hum.FloorMaterial ~= Enum.Material.Air then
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
	aimCooldown = 0.75
	postPassFleeTimer = 0
	isTeleportingMatch = false
	passedTargetCooldowns = {}
	lastSafeCFrame = nil
	fallCooldown = 0
	if lowQualityLagEnabled then
		task.delay(0.5, applyUltraLowQualityMode)
	end
	task.wait(0.2)
	applyMoveSpeed()
end)

setActiveView("HUB")
syncAfkButtons()
syncJoinPeopleButtons()
syncLowQualityButtons()
setAntiRepeatState(true)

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
