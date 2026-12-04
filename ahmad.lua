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
local SCRIPT_BIO = "سكربت طيران وتحكم بالسرعة والارتفاع واختراق الجدران والانتقال بالنقر مع حماية ضد الدفع ومضاد سقوط وإيمبوت للرأس محمي مع تحديد عضو وواجهة أوامر وانتقال الكوفي."

local player = Players.LocalPlayer
local speeds = {45, 75, 120, 180, 260}
local speedIdx = 2

local ultraSpeeds = {140, 220, 320, 450}
local ultraIdx = 1
local ultraEnabled = false

-- إعدادات الإيمبوت والحماية
local aimbotEnabled = false
local aimFovRadius = 115
local aimSmoothness = 0.24
local aimMaxTurnDegPerSec = 420
local aimRequireVisible = true
local aimMaxDistance = 650
local aimTargetMode = "ALL" -- "ALL" أو "SPECIFIC"
local specificTargetPlayer = nil
local aimLastStepClock = os.clock()
local aimCooldown = 0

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
local savedBeforeCafeCFrame = nil
local fallCooldown = 0
local cafeShieldTimer = 0
local defaultWalkSpeed = 16
local defaultJumpPower = 50
local defaultJumpHeight = 7.2

local CAFE_FALLBACK_POS = Vector3.new(-380, 75, 300)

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

-- دائرة الإيمبوت الملونة في منتصف الشاشة
local aimCircle = Instance.new("Frame")
aimCircle.Name = "AimbotFovCircle"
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
aimStroke.Color = Color3.fromRGB(255, 60, 140)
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
local MAIN_W = 222
local MAIN_H = 468

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, MAIN_W, 0, MAIN_H)
mainFrame.Position = UDim2.new(0, 14, 0.1, 0)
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
	b.Size = UDim2.new(1, -16, 0, 26)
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
local antiFallBtn = makeBtn("مضاد السقوط: ON", 36, Color3.fromRGB(30, 145, 120))
local flyBtn = makeBtn("طيران: OFF", 66, Color3.fromRGB(35, 150, 80))
local hoverBtn = makeBtn("تثبيت الطيران: ON", 96, Color3.fromRGB(35, 115, 145))
local noclipBtn = makeBtn("اختراق الجدران: OFF", 126, Color3.fromRGB(120, 60, 160))
local tpBtn = makeBtn("انتقال مستمر: OFF", 156, Color3.fromRGB(40, 120, 185))
local cafeBtn = makeBtn("انتقال للكوفي (محمي)", 186, Color3.fromRGB(140, 85, 35))
local speedBtn = makeBtn("سرعة الطيران: " .. speeds[speedIdx], 216, Color3.fromRGB(70, 80, 175))
local ultraBtn = makeBtn("سرعة فائقة: OFF (" .. ultraSpeeds[ultraIdx] .. ")", 246, Color3.fromRGB(190, 55, 85))
local aimBtn = makeBtn("إيمبوت (رأس محمي): OFF", 276, Color3.fromRGB(145, 45, 175))

local aimModeBtn = makeBtn("هدف الإيمبوت: الكل", 306, Color3.fromRGB(65, 95, 165))
local pickTargetBtn = makeBtn("اختيار عضو: تلقائي", 336, Color3.fromRGB(50, 125, 135))

-- تصميم واجهة الأوامر المدمجة
local cmdSection = Instance.new("Frame")
cmdSection.Size = UDim2.new(1, -16, 0, 44)
cmdSection.Position = UDim2.new(0, 8, 0, 366)
cmdSection.BackgroundColor3 = Color3.fromRGB(15, 18, 26)
cmdSection.BorderSizePixel = 0
cmdSection.Parent = controlsFrame
Instance.new("UICorner", cmdSection).CornerRadius = UDim.new(0, 8)

local cmdStroke = Instance.new("UIStroke")
cmdStroke.Color = Color3.fromRGB(70, 115, 220)
cmdStroke.Thickness = 1
cmdStroke.Transparency = 0.35
cmdStroke.Parent = cmdSection

local cmdBox = Instance.new("TextBox")
cmdBox.Size = UDim2.new(1, -54, 0, 22)
cmdBox.Position = UDim2.new(0, 5, 0, 4)
cmdBox.BackgroundColor3 = Color3.fromRGB(25, 30, 42)
cmdBox.BorderSizePixel = 0
cmdBox.ClearTextOnFocus = false
cmdBox.Text = ""
cmdBox.PlaceholderText = "أمر (مثال: target اسم / aim)"
cmdBox.PlaceholderColor3 = Color3.fromRGB(130, 145, 175)
cmdBox.TextColor3 = Color3.new(1, 1, 1)
cmdBox.TextSize = 10
cmdBox.Font = Enum.Font.GothamBold
cmdBox.Parent = cmdSection
Instance.new("UICorner", cmdBox).CornerRadius = UDim.new(0, 5)

local cmdRunBtn = Instance.new("TextButton")
cmdRunBtn.Size = UDim2.new(0, 44, 0, 22)
cmdRunBtn.Position = UDim2.new(1, -48, 0, 4)
cmdRunBtn.BackgroundColor3 = Color3.fromRGB(55, 110, 215)
cmdRunBtn.BorderSizePixel = 0
cmdRunBtn.Text = "تنفيذ"
cmdRunBtn.TextColor3 = Color3.new(1, 1, 1)
cmdRunBtn.TextSize = 10
cmdRunBtn.Font = Enum.Font.GothamBold
cmdRunBtn.Parent = cmdSection
Instance.new("UICorner", cmdRunBtn).CornerRadius = UDim.new(0, 5)

local cmdStatusLbl = Instance.new("TextLabel")
cmdStatusLbl.Size = UDim2.new(1, -10, 0, 14)
cmdStatusLbl.Position = UDim2.new(0, 5, 0, 27)
cmdStatusLbl.BackgroundTransparency = 1
cmdStatusLbl.Text = "أوامر: aim, target all, target <اسم>, cafe"
cmdStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
cmdStatusLbl.TextColor3 = Color3.fromRGB(150, 170, 205)
cmdStatusLbl.TextSize = 9
cmdStatusLbl.Font = Enum.Font.Gotham
cmdStatusLbl.TextTruncate = Enum.TextTruncate.AtEnd
cmdStatusLbl.Parent = cmdSection

local creditLbl = Instance.new("TextLabel")
creditLbl.Size = UDim2.new(1, -16, 0, 18)
creditLbl.Position = UDim2.new(0, 8, 0, 413)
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

local function refreshTargetButtons()
	if aimTargetMode == "SPECIFIC" and specificTargetPlayer and specificTargetPlayer.Parent then
		aimModeBtn.Text = "هدف الإيمبوت: عضو محدد"
		aimModeBtn.BackgroundColor3 = Color3.fromRGB(185, 85, 45)
		pickTargetBtn.Text = "العضو: " .. specificTargetPlayer.Name
		pickTargetBtn.BackgroundColor3 = Color3.fromRGB(35, 145, 130)
	else
		aimTargetMode = "ALL"
		aimModeBtn.Text = "هدف الإيمبوت: الكل"
		aimModeBtn.BackgroundColor3 = Color3.fromRGB(65, 95, 165)
		pickTargetBtn.Text = "اختيار عضو: الكل (تلقائي)"
		pickTargetBtn.BackgroundColor3 = Color3.fromRGB(50, 125, 135)
	end
end

local function cycleSpecificTarget()
	local candidates = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character and plr.Character:FindFirstChild("Head") then
			table.insert(candidates, plr)
		end
	end

	if #candidates == 0 then
		specificTargetPlayer = nil
		aimTargetMode = "ALL"
		refreshTargetButtons()
		cmdStatusLbl.Text = "لا يوجد أعضاء آخرون متاحون حالياً"
		return
	end

	local nextIdx = 1
	if specificTargetPlayer then
		for i, plr in ipairs(candidates) do
			if plr == specificTargetPlayer then
				nextIdx = i + 1
				break
			end
		end
	end

	if nextIdx > #candidates then
		specificTargetPlayer = nil
		aimTargetMode = "ALL"
		refreshTargetButtons()
		cmdStatusLbl.Text = "تم ضبط الإيمبوت على: الكل"
	else
		specificTargetPlayer = candidates[nextIdx]
		aimTargetMode = "SPECIFIC"
		refreshTargetButtons()
		cmdStatusLbl.Text = "تم تحديد العضو: " .. specificTargetPlayer.Name
	end
end

local function findPlayerByPartialName(queryText)
	local q = string.lower(queryText or "")
	if q == "" then return nil end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			local uname = string.lower(plr.Name)
			local dname = string.lower(plr.DisplayName)
			if uname:find(q, 1, true) or dname:find(q, 1, true) then
				return plr
			end
		end
	end
	return nil
end

local function findCafeCFrame()
	local mapFolder = workspace:FindFirstChild("Map")
	if mapFolder then
		local cafeObj = mapFolder:FindFirstChild("Cafe", true)
		if cafeObj then
			if cafeObj:IsA("BasePart") then
				return cafeObj.CFrame + Vector3.new(0, 5, 0)
			elseif cafeObj:IsA("Model") then
				return cafeObj:GetPivot() + Vector3.new(0, 5, 0)
			end
		end
	end

	local found = workspace:FindFirstChild("Cafe", true)
	if found then
		if found:IsA("BasePart") then
			return found.CFrame + Vector3.new(0, 5, 0)
		elseif found:IsA("Model") then
			return found:GetPivot() + Vector3.new(0, 5, 0)
		end
	end

	return CFrame.new(CAFE_FALLBACK_POS)
end

local function setGuardState(state)
	guardEnabled = state
	guardBtn.Text = guardEnabled and "حماية ضد الدفع: ON" or "حماية ضد الدفع: OFF"
	guardBtn.BackgroundColor3 = guardEnabled and Color3.fromRGB(205, 115, 30) or Color3.fromRGB(165, 90, 25)
end

local function setAntiFallState(state)
	antiFallEnabled = state
	antiFallBtn.Text = antiFallEnabled and "مضاد السقوط: ON" or "مضاد السقوط: OFF"
	antiFallBtn.BackgroundColor3 = antiFallEnabled and Color3.fromRGB(30, 145, 120) or Color3.fromRGB(70, 75, 90)
end

local function applyMoveSpeed()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if ultraEnabled then
		hum.WalkSpeed = ultraSpeeds[ultraIdx]
		hum.JumpPower = math.max(defaultJumpPower, 75)
		hum.JumpHeight = math.max(defaultJumpHeight, 12)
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

local function setAimbotState(state)
	aimbotEnabled = state
	aimCircle.Visible = aimbotEnabled
	aimLastStepClock = os.clock()
	if aimbotEnabled then
		aimBtn.Text = "إيمبوت (رأس محمي): ON"
		aimBtn.BackgroundColor3 = Color3.fromRGB(190, 60, 225)
	else
		aimBtn.Text = "إيمبوت (رأس محمي): OFF"
		aimBtn.BackgroundColor3 = Color3.fromRGB(145, 45, 175)
	end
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

local function teleportToCafeSafe()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not hum or not root then
		cmdStatusLbl.Text = "شخصيتك غير جاهزة حالياً"
		return
	end

	savedBeforeCafeCFrame = root.CFrame
	setGuardState(true)
	setAntiFallState(true)
	cafeShieldTimer = 4.0

	local targetCf = findCafeCFrame()
	lastSafeCFrame = targetCf

	if not flyEnabled then
		startFlight()
	end

	task.spawn(function()
		for _ = 1, 4 do
			local cNow = player.Character
			local rNow = cNow and cNow:FindFirstChild("HumanoidRootPart")
			local hNow = cNow and cNow:FindFirstChildOfClass("Humanoid")
			if not rNow or not hNow then break end

			for _, part in ipairs(cNow:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
				end
			end

			rNow.AssemblyLinearVelocity = Vector3.zero
			rNow.AssemblyAngularVelocity = Vector3.zero
			if bv then bv.Velocity = Vector3.zero end
			rNow.CFrame = targetCf
			task.wait(0.05)
		end
	end)

	cmdStatusLbl.Text = "تم الانتقال للكوفي مع حماية ضد السقوط والدفع"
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

local function isHeadProtectedVisible(targetChar, headPart)
	if not aimRequireVisible then
		return true
	end
	local origin = Camera.CFrame.Position
	local delta = headPart.Position - origin
	local dist = delta.Magnitude
	if dist <= 0.1 or dist > aimMaxDistance then
		return false
	end

	local rayParams = RaycastParams.new()
	local filter = {}
	if player.Character then
		table.insert(filter, player.Character)
	end
	if Camera then
		table.insert(filter, Camera)
	end
	rayParams.FilterDescendantsInstances = filter
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.IgnoreWater = true

	local hit = workspace:Raycast(origin, delta.Unit * dist, rayParams)
	if not hit or not hit.Instance then
		return true
	end

	return hit.Instance:IsDescendantOf(targetChar)
end

local function evaluatePlayerHead(plr, center, maxDist)
	if not plr or plr == player or not plr.Parent then
		return nil, nil
	end
	local char = plr.Character
	if not char or not char.Parent then
		return nil, nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local head = char:FindFirstChild("Head")
	local root = char:FindFirstChild("HumanoidRootPart")
	if not hum or hum.Health <= 0 or not head or not head:IsA("BasePart") or not root then
		return nil, nil
	end

	local camDist = (head.Position - Camera.CFrame.Position).Magnitude
	if camDist > aimMaxDistance then
		return nil, nil
	end

	local screenPoint, onScreen = Camera:WorldToViewportPoint(head.Position)
	if not onScreen or screenPoint.Z <= 0 then
		return nil, nil
	end

	local fovDist = (Vector2.new(screenPoint.X, screenPoint.Y) - center).Magnitude
	if fovDist > maxDist then
		return nil, nil
	end

	if not isHeadProtectedVisible(char, head) then
		return nil, nil
	end

	return head, fovDist
end

local function getProtectedAimHead()
	local myHum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not myHum or myHum.Health <= 0 then
		return nil
	end

	local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)

	if aimTargetMode == "SPECIFIC" and specificTargetPlayer then
		local head = evaluatePlayerHead(specificTargetPlayer, center, aimFovRadius * 1.45)
		return head
	end

	local bestHead = nil
	local bestDist = aimFovRadius

	for _, plr in ipairs(Players:GetPlayers()) do
		local head, fovDist = evaluatePlayerHead(plr, center, bestDist)
		if head and fovDist and fovDist <= bestDist then
			bestDist = fovDist
			bestHead = head
		end
	end

	return bestHead
end

local function applyProtectedAimStep(targetHead, dt)
	local safeDt = math.clamp(dt or 0.016, 0.001, 0.05)
	local camPos = Camera.CFrame.Position
	local jitter = Vector3.new(
		math.sin(os.clock() * 19.3) * 0.03,
		math.cos(os.clock() * 23.7) * 0.03,
		math.sin(os.clock() * 17.1) * 0.03
	)
	local aimPoint = targetHead.Position + jitter
	local desiredCFrame = CFrame.lookAt(camPos, aimPoint)

	local maxStepRad = math.rad(aimMaxTurnDegPerSec * safeDt)
	local currentLook = Camera.CFrame.LookVector
	local desiredLook = desiredCFrame.LookVector
	local dotVal = math.clamp(currentLook:Dot(desiredLook), -1, 1)
	local angleRad = math.acos(dotVal)

	if angleRad <= 1e-4 then
		Camera.CFrame = CFrame.lookAt(camPos, aimPoint)
		return
	end

	local alpha = math.clamp(aimSmoothness * (safeDt * 60), 0.05, 0.85)
	if angleRad > maxStepRad then
		alpha = math.min(alpha, maxStepRad / angleRad)
	end

	local blendedLook = currentLook:Lerp(desiredLook, alpha)
	if blendedLook.Magnitude > 1e-4 then
		Camera.CFrame = CFrame.lookAt(camPos, camPos + blendedLook.Unit)
	end
end

local function runCommand(rawText)
	local cleaned = string.lower((rawText or ""):match("^%s*(.-)%s*$") or "")
	if cleaned == "" then
		cmdStatusLbl.Text = "اكتب أمراً أولاً"
		return
	end

	local args = {}
	for token in string.gmatch(cleaned, "%S+") do
		table.insert(args, token)
	end

	local cmd = args[1]
	local val = args[2]

	if cmd == "cafe" or cmd == "kofi" then
		teleportToCafeSafe()
	elseif cmd == "back" then
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root and savedBeforeCafeCFrame then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.CFrame = savedBeforeCafeCFrame
			cmdStatusLbl.Text = "تمت العودة لمكانك السابق"
		else
			cmdStatusLbl.Text = "لا يوجد موقع سابق محفوظ"
		end
	elseif cmd == "target" then
		if not val or val == "all" or val == "clear" then
			specificTargetPlayer = nil
			aimTargetMode = "ALL"
			refreshTargetButtons()
			cmdStatusLbl.Text = "تم ضبط الإيمبوت على: الكل"
		elseif val == "next" then
			cycleSpecificTarget()
		else
			local foundPlr = findPlayerByPartialName(val)
			if foundPlr then
				specificTargetPlayer = foundPlr
				aimTargetMode = "SPECIFIC"
				refreshTargetButtons()
				cmdStatusLbl.Text = "تم تحديد العضو: " .. foundPlr.Name
			else
				cmdStatusLbl.Text = "لم يتم العثور على العضو"
			end
		end
	elseif cmd == "nexttarget" then
		cycleSpecificTarget()
	elseif cmd == "fly" then
		if val == "off" then
			stopFlight()
			cmdStatusLbl.Text = "تم إيقاف الطيران"
		else
			startFlight()
			cmdStatusLbl.Text = "تم تفعيل الطيران"
		end
	elseif cmd == "unfly" then
		stopFlight()
		cmdStatusLbl.Text = "تم إيقاف الطيران"
	elseif cmd == "aim" or cmd == "aimbot" then
		if val == "off" then
			setAimbotState(false)
			cmdStatusLbl.Text = "تم إيقاف الإيمبوت"
		else
			setAimbotState(true)
			cmdStatusLbl.Text = "تم تفعيل الإيمبوت المحمي"
		end
	elseif cmd == "unaim" then
		setAimbotState(false)
		cmdStatusLbl.Text = "تم إيقاف الإيمبوت"
	elseif cmd == "tp" then
		if val == "off" then
			setTpMode(false)
			cmdStatusLbl.Text = "تم إيقاف الانتقال"
		else
			setTpMode(true)
			cmdStatusLbl.Text = "تم تفعيل الانتقال المستمر"
		end
	elseif cmd == "untp" then
		setTpMode(false)
		cmdStatusLbl.Text = "تم إيقاف الانتقال"
	elseif cmd == "guard" then
		setGuardState((val == "on") and true or (val == "off" and false or not guardEnabled))
		cmdStatusLbl.Text = guardEnabled and "حماية الدفع: ON" or "حماية الدفع: OFF"
	elseif cmd == "noclip" then
		noclipEnabled = (val == "on") and true or (val == "off" and false or not noclipEnabled)
		noclipBtn.Text = noclipEnabled and "اختراق الجدران: ON" or "اختراق الجدران: OFF"
		noclipBtn.BackgroundColor3 = noclipEnabled and Color3.fromRGB(160, 80, 205) or Color3.fromRGB(120, 60, 160)
		cmdStatusLbl.Text = noclipEnabled and "اختراق الجدران: ON" or "اختراق الجدران: OFF"
	elseif cmd == "fall" then
		setAntiFallState((val == "on") and true or (val == "off" and false or not antiFallEnabled))
		cmdStatusLbl.Text = antiFallEnabled and "مضاد السقوط: ON" or "مضاد السقوط: OFF"
	elseif cmd == "ultra" or cmd == "fast" then
		if val == "off" then
			setUltraSpeedState(false)
			cmdStatusLbl.Text = "تم إيقاف السرعة الفائقة"
		else
			local num = tonumber(val)
			if num and num > 0 then
				ultraSpeeds[ultraIdx] = math.clamp(num, 20, 1000)
			end
			setUltraSpeedState(true)
			cmdStatusLbl.Text = "سرعة فائقة: " .. ultraSpeeds[ultraIdx]
		end
	elseif cmd == "speed" then
		local num = tonumber(val)
		if num and num > 0 then
			speeds[speedIdx] = math.clamp(num, 15, 1000)
			speedBtn.Text = "سرعة الطيران: " .. speeds[speedIdx]
			cmdStatusLbl.Text = "سرعة الطيران: " .. speeds[speedIdx]
		else
			speedIdx = (speedIdx % #speeds) + 1
			speedBtn.Text = "سرعة الطيران: " .. speeds[speedIdx]
			cmdStatusLbl.Text = "سرعة الطيران: " .. speeds[speedIdx]
		end
	elseif cmd == "min" then
		minimized = not minimized
		syncLayout()
		cmdStatusLbl.Text = minimized and "تم تصغير الواجهة" or "تم تكبير الواجهة"
	elseif cmd == "help" then
		cmdStatusLbl.Text = "aim, target all, target <اسم>, cafe, fly, tp"
	else
		cmdStatusLbl.Text = "أمر غير معروف (اكتب help)"
	end
end

cmdRunBtn.Activated:Connect(function()
	runCommand(cmdBox.Text)
end)

cmdBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		runCommand(cmdBox.Text)
	end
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
	setGuardState(not guardEnabled)
end)

antiFallBtn.Activated:Connect(function()
	setAntiFallState(not antiFallEnabled)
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

cafeBtn.Activated:Connect(function()
	teleportToCafeSafe()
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

aimBtn.Activated:Connect(function()
	setAimbotState(not aimbotEnabled)
end)

aimModeBtn.Activated:Connect(function()
	if aimTargetMode == "ALL" then
		cycleSpecificTarget()
	else
		specificTargetPlayer = nil
		aimTargetMode = "ALL"
		refreshTargetButtons()
		cmdStatusLbl.Text = "تم ضبط الإيمبوت على: الكل"
	end
end)

pickTargetBtn.Activated:Connect(function()
	cycleSpecificTarget()
end)

Players.PlayerRemoving:Connect(function(removedPlr)
	if specificTargetPlayer == removedPlr then
		specificTargetPlayer = nil
		aimTargetMode = "ALL"
		refreshTargetButtons()
	end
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
	aimCircle.Visible = aimbotEnabled
	mainFrame.Visible = true
end

RunService.Stepped:Connect(function()
	local char = player.Character
	if not char then return end
	if noclipEnabled or flyEnabled or cafeShieldTimer > 0 then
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
	if cafeShieldTimer > 0 then
		cafeShieldTimer = math.max(0, cafeShieldTimer - dt)
	end
	if aimCooldown > 0 then
		aimCooldown = math.max(0, aimCooldown - dt)
	end

	if aimbotEnabled then
		local hue = (os.clock() * 0.45) % 1
		local rainbowColor = Color3.fromHSV(hue, 0.9, 1)
		aimStroke.Color = rainbowColor
		aimCircle.BackgroundColor3 = rainbowColor

		local nowClock = os.clock()
		local stepDt = math.min(dt or 0.016, nowClock - aimLastStepClock)
		aimLastStepClock = nowClock

		local okAim, targetHead = pcall(getProtectedAimHead)
		if okAim and targetHead and aimCooldown <= 0 then
			aimStroke.Color = Color3.fromRGB(255, 230, 50)
			pcall(applyProtectedAimStep, targetHead, stepDt)
		end
	end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not root then return end

	if ultraEnabled and hum.WalkSpeed ~= ultraSpeeds[ultraIdx] then
		applyMoveSpeed()
	end

	if guardEnabled or cafeShieldTimer > 0 then
		for _, child in ipairs(root:GetChildren()) do
			if child ~= bv and child ~= bg and (child:IsA("BodyVelocity") or child:IsA("BodyGyro") or child:IsA("LinearVelocity")) then
				child:Destroy()
			end
		end
		if not flyEnabled and hum.PlatformStand then
			hum.PlatformStand = false
		end
	end

	if (antiFallEnabled or cafeShieldTimer > 0) and not flyEnabled then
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
	aimCooldown = 0.75
	lastSafeCFrame = nil
	fallCooldown = 0
	cafeShieldTimer = 0
	task.wait(0.2)
	applyMoveSpeed()
end)

refreshTargetButtons()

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
