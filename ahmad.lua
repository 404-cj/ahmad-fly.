local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local Camera = workspace.CurrentCamera

local SCRIPT_BRAND = "أحمد • لوحة الأوامر"
local SCRIPT_CREDIT = "حقوق احمد • ديسكورد: 8ypv"
local SCRIPT_LOAD_CREDIT = "حقوق احمد"
local SCRIPT_DISCORD = "Discord: 8ypv"
local SCRIPT_BIO = "لوحة تحكم جانبية على اليسار: الرئيسية (بياناتك وصورتك)، الأوامر (ضرب عضو، AFK، حماية صفع وضرب، تخريب وتنشيب)، وتحديد عضو مع صورته."

local player = Players.LocalPlayer

-- حالة الأوامر والحماية
local hitTargetEnabled = false
local afkEnabled = false
local fullGuardEnabled = true
local griefPinEnabled = false
local selectedTarget = nil
local lastSafeCFrame = nil
local fallCooldown = 0
local afkTimer = 0
local spinPhase = 0

-- حالة الواجهة والتبويبات
local activeTab = "MAIN" -- "MAIN" | "CMD" | "TARGET"
local minimized = false

local function getPlayerAvatarUrl(targetPlr)
	if not targetPlr then return "" end
	local content, isReady = Players:GetUserThumbnailAsync(
		targetPlr.UserId,
		Enum.ThumbnailType.HeadShot,
		Enum.ThumbnailSize.Size150x150
	)
	if isReady and content then
		return content
	end
	return "rbxthumb://type=AvatarHeadShot&id=" .. tostring(targetPlr.UserId) .. "&w=150&h=150"
end

local playerGui = player:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("AhmadLeftSidePanelGui")
if oldGui then
	pcall(function() oldGui:Destroy() end)
end

local gui = Instance.new("ScreenGui")
gui.Name = "AhmadLeftSidePanelGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- 1) قائمة التحميل
local loadFrame = Instance.new("Frame")
loadFrame.Size = UDim2.new(0, 240, 0, 130)
loadFrame.Position = UDim2.new(0.5, -120, 0.5, -65)
loadFrame.BackgroundColor3 = Color3.fromRGB(19, 22, 31)
loadFrame.BorderSizePixel = 0
loadFrame.ZIndex = 40
loadFrame.Parent = gui
Instance.new("UICorner", loadFrame).CornerRadius = UDim.new(0, 12)

local loadStroke = Instance.new("UIStroke")
loadStroke.Color = Color3.fromRGB(80, 135, 255)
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
loadTitle.ZIndex = 41
loadTitle.Parent = loadFrame

local loadCredit = Instance.new("TextLabel")
loadCredit.Size = UDim2.new(1, -20, 0, 18)
loadCredit.Position = UDim2.new(0, 10, 0, 36)
loadCredit.BackgroundTransparency = 1
loadCredit.Text = SCRIPT_LOAD_CREDIT
loadCredit.TextColor3 = Color3.fromRGB(130, 175, 255)
loadCredit.TextSize = 12
loadCredit.Font = Enum.Font.GothamBold
loadCredit.ZIndex = 41
loadCredit.Parent = loadFrame

local loadDiscord = Instance.new("TextLabel")
loadDiscord.Size = UDim2.new(1, -20, 0, 16)
loadDiscord.Position = UDim2.new(0, 10, 0, 54)
loadDiscord.BackgroundTransparency = 1
loadDiscord.Text = SCRIPT_DISCORD
loadDiscord.TextColor3 = Color3.fromRGB(170, 185, 215)
loadDiscord.TextSize = 11
loadDiscord.Font = Enum.Font.Gotham
loadDiscord.ZIndex = 41
loadDiscord.Parent = loadFrame

local loadBarBg = Instance.new("Frame")
loadBarBg.Size = UDim2.new(1, -28, 0, 12)
loadBarBg.Position = UDim2.new(0, 14, 0, 88)
loadBarBg.BackgroundColor3 = Color3.fromRGB(36, 42, 58)
loadBarBg.BorderSizePixel = 0
loadBarBg.ZIndex = 41
loadBarBg.Parent = loadFrame
Instance.new("UICorner", loadBarBg).CornerRadius = UDim.new(1, 0)

local loadBarFill = Instance.new("Frame")
loadBarFill.Size = UDim2.new(0, 0, 1, 0)
loadBarFill.BackgroundColor3 = Color3.fromRGB(80, 135, 255)
loadBarFill.BorderSizePixel = 0
loadBarFill.ZIndex = 42
loadBarFill.Parent = loadBarBg
Instance.new("UICorner", loadBarFill).CornerRadius = UDim.new(1, 0)

-- 2) اللوحة الجانبية على يسار الشاشة
local PANEL_W = 248
local PANEL_H = 356

local sidePanel = Instance.new("Frame")
sidePanel.Name = "LeftSidePanel"
sidePanel.Size = UDim2.new(0, PANEL_W, 0, PANEL_H)
sidePanel.Position = UDim2.new(0, 12, 0.5, -(PANEL_H / 2))
sidePanel.BackgroundColor3 = Color3.fromRGB(19, 22, 31)
sidePanel.BorderSizePixel = 0
sidePanel.Active = true
sidePanel.Draggable = true
sidePanel.Visible = false
sidePanel.Parent = gui
Instance.new("UICorner", sidePanel).CornerRadius = UDim.new(0, 12)

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(80, 135, 255)
panelStroke.Thickness = 1.3
panelStroke.Transparency = 0.25
panelStroke.Parent = sidePanel

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 34)
topBar.BackgroundColor3 = Color3.fromRGB(30, 35, 50)
topBar.BorderSizePixel = 0
topBar.Parent = sidePanel
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 12)

local topTitle = Instance.new("TextLabel")
topTitle.Size = UDim2.new(1, -44, 1, 0)
topTitle.Position = UDim2.new(0, 10, 0, 0)
topTitle.BackgroundTransparency = 1
topTitle.Text = SCRIPT_BRAND
topTitle.TextXAlignment = Enum.TextXAlignment.Left
topTitle.TextColor3 = Color3.fromRGB(245, 248, 255)
topTitle.TextSize = 12
topTitle.Font = Enum.Font.GothamBold
topTitle.Parent = topBar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 24, 0, 24)
minBtn.Position = UDim2.new(1, -30, 0.5, -12)
minBtn.BackgroundColor3 = Color3.fromRGB(50, 58, 82)
minBtn.BorderSizePixel = 0
minBtn.Text = "-"
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.TextSize = 14
minBtn.Font = Enum.Font.GothamBold
minBtn.Parent = topBar
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, 0, 1, -34)
contentArea.Position = UDim2.new(0, 0, 0, 34)
contentArea.BackgroundTransparency = 1
contentArea.Parent = sidePanel

-- قوائم الخيارات في الأعلى: الرئيسية -> أوامر -> تحديد عضو
local menuTabs = Instance.new("Frame")
menuTabs.Size = UDim2.new(1, -16, 0, 28)
menuTabs.Position = UDim2.new(0, 8, 0, 6)
menuTabs.BackgroundColor3 = Color3.fromRGB(14, 17, 25)
menuTabs.BorderSizePixel = 0
menuTabs.Parent = contentArea
Instance.new("UICorner", menuTabs).CornerRadius = UDim.new(0, 8)

local function makeTabBtn(txt, xScale, xOff, wScale, wOff)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(wScale, wOff, 1, -4)
	b.Position = UDim2.new(xScale, xOff, 0, 2)
	b.BackgroundColor3 = Color3.fromRGB(36, 44, 64)
	b.BorderSizePixel = 0
	b.Text = txt
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextSize = 10
	b.Font = Enum.Font.GothamBold
	b.Parent = menuTabs
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	return b
end

local tabMain = makeTabBtn("الرئيسة", 0, 2, 0.33, -2)
local tabCmd = makeTabBtn("أوامر", 0.33, 2, 0.33, -2)
local tabTarget = makeTabBtn("تحديد عضو", 0.66, 2, 0.34, -4)

local function makeActionBtn(parent, txt, yPos, bgColor)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -16, 0, 28)
	b.Position = UDim2.new(0, 8, 0, yPos)
	b.BackgroundColor3 = bgColor
	b.BorderSizePixel = 0
	b.Text = txt
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextSize = 11
	b.Font = Enum.Font.GothamBold
	b.Parent = parent
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	return b
end

-- القائمة 1: الرئيسة (تعريف + صورة الشخص + اسم حسابه + زر سريع للأوامر)
local mainPage = Instance.new("Frame")
mainPage.Size = UDim2.new(1, 0, 1, -38)
mainPage.Position = UDim2.new(0, 0, 0, 38)
mainPage.BackgroundTransparency = 1
mainPage.Parent = contentArea

local profileCard = Instance.new("Frame")
profileCard.Size = UDim2.new(1, -16, 0, 76)
profileCard.Position = UDim2.new(0, 8, 0, 4)
profileCard.BackgroundColor3 = Color3.fromRGB(26, 30, 42)
profileCard.BorderSizePixel = 0
profileCard.Parent = mainPage
Instance.new("UICorner", profileCard).CornerRadius = UDim.new(0, 9)

local myAvatar = Instance.new("ImageLabel")
myAvatar.Size = UDim2.new(0, 58, 0, 58)
myAvatar.Position = UDim2.new(0, 9, 0.5, -29)
myAvatar.BackgroundColor3 = Color3.fromRGB(38, 44, 62)
myAvatar.BorderSizePixel = 0
myAvatar.Image = getPlayerAvatarUrl(player)
myAvatar.Parent = profileCard
Instance.new("UICorner", myAvatar).CornerRadius = UDim.new(1, 0)

local myDisplayLbl = Instance.new("TextLabel")
myDisplayLbl.Size = UDim2.new(1, -78, 0, 22)
myDisplayLbl.Position = UDim2.new(0, 74, 0, 12)
myDisplayLbl.BackgroundTransparency = 1
myDisplayLbl.Text = player.DisplayName
myDisplayLbl.TextXAlignment = Enum.TextXAlignment.Left
myDisplayLbl.TextColor3 = Color3.fromRGB(245, 248, 255)
myDisplayLbl.TextSize = 13
myDisplayLbl.Font = Enum.Font.GothamBold
myDisplayLbl.TextTruncate = Enum.TextTruncate.AtEnd
myDisplayLbl.Parent = profileCard

local myUserLbl = Instance.new("TextLabel")
myUserLbl.Size = UDim2.new(1, -78, 0, 18)
myUserLbl.Position = UDim2.new(0, 74, 0, 34)
myUserLbl.BackgroundTransparency = 1
myUserLbl.Text = "@" .. player.Name
myUserLbl.TextXAlignment = Enum.TextXAlignment.Left
myUserLbl.TextColor3 = Color3.fromRGB(130, 175, 255)
myUserLbl.TextSize = 11
myUserLbl.Font = Enum.Font.Gotham
myUserLbl.TextTruncate = Enum.TextTruncate.AtEnd
myUserLbl.Parent = profileCard

local myIdLbl = Instance.new("TextLabel")
myIdLbl.Size = UDim2.new(1, -78, 0, 16)
myIdLbl.Position = UDim2.new(0, 74, 0, 52)
myIdLbl.BackgroundTransparency = 1
myIdLbl.Text = "ID: " .. tostring(player.UserId)
myIdLbl.TextXAlignment = Enum.TextXAlignment.Left
myIdLbl.TextColor3 = Color3.fromRGB(165, 180, 210)
myIdLbl.TextSize = 10
myIdLbl.Font = Enum.Font.Gotham
myIdLbl.Parent = profileCard

local aboutBox = Instance.new("TextLabel")
aboutBox.Size = UDim2.new(1, -16, 0, 74)
aboutBox.Position = UDim2.new(0, 8, 0, 86)
aboutBox.BackgroundColor3 = Color3.fromRGB(24, 28, 39)
aboutBox.BorderSizePixel = 0
aboutBox.Text = SCRIPT_BIO
aboutBox.TextWrapped = true
aboutBox.TextColor3 = Color3.fromRGB(210, 222, 245)
aboutBox.TextSize = 10
aboutBox.Font = Enum.Font.Gotham
aboutBox.Parent = mainPage
Instance.new("UICorner", aboutBox).CornerRadius = UDim.new(0, 8)

-- زر تحت الرئيسة يفتح قائمة الأوامر مباشرة
local goCommandsBtn = makeActionBtn(mainPage, "قائمة الأوامر", 168, Color3.fromRGB(65, 115, 225))
local goTargetBtn = makeActionBtn(mainPage, "تحديد عضو مع صورته", 202, Color3.fromRGB(45, 130, 165))

-- القائمة 2: أوامر (ضرب عضو يجي بالظهر ويلصق ويدبل + AFK + حماية صفع وضرب وكل شيء + تخريب وتنشيب عضو)
local cmdPage = Instance.new("Frame")
cmdPage.Size = UDim2.new(1, 0, 1, -38)
cmdPage.Position = UDim2.new(0, 0, 0, 38)
cmdPage.BackgroundTransparency = 1
cmdPage.Visible = false
cmdPage.Parent = contentArea

local hitBtn = makeActionBtn(cmdPage, "ضرب عضو (ظهر ولصق وتدبيل): OFF", 4, Color3.fromRGB(205, 65, 75))
local afkBtn = makeActionBtn(cmdPage, "وضع AFK: OFF", 36, Color3.fromRGB(95, 80, 165))
local guardAllBtn = makeActionBtn(cmdPage, "حماية صفع وضرب وكل شيء: ON", 68, Color3.fromRGB(30, 145, 115))
local griefPinBtn = makeActionBtn(cmdPage, "تخريب وتنشيب عضو: OFF", 100, Color3.fromRGB(185, 95, 30))

local cmdTargetHint = Instance.new("TextLabel")
cmdTargetHint.Size = UDim2.new(1, -16, 0, 56)
cmdTargetHint.Position = UDim2.new(0, 8, 0, 136)
cmdTargetHint.BackgroundColor3 = Color3.fromRGB(24, 28, 40)
cmdTargetHint.BorderSizePixel = 0
cmdTargetHint.Text = "العضو المحدد: غير محدد (اختره من تبويب تحديد عضو)"
cmdTargetHint.TextWrapped = true
cmdTargetHint.TextColor3 = Color3.fromRGB(205, 220, 245)
cmdTargetHint.TextSize = 10
cmdTargetHint.Font = Enum.Font.GothamBold
cmdTargetHint.Parent = cmdPage
Instance.new("UICorner", cmdTargetHint).CornerRadius = UDim.new(0, 8)

-- القائمة 3: تحديد عضو مع صورته
local targetPage = Instance.new("Frame")
targetPage.Size = UDim2.new(1, 0, 1, -38)
targetPage.Position = UDim2.new(0, 0, 0, 38)
targetPage.BackgroundTransparency = 1
targetPage.Visible = false
targetPage.Parent = contentArea

local targetCard = Instance.new("Frame")
targetCard.Size = UDim2.new(1, -16, 0, 72)
targetCard.Position = UDim2.new(0, 8, 0, 4)
targetCard.BackgroundColor3 = Color3.fromRGB(26, 30, 42)
targetCard.BorderSizePixel = 0
targetCard.Parent = targetPage
Instance.new("UICorner", targetCard).CornerRadius = UDim.new(0, 9)

local targetAvatar = Instance.new("ImageLabel")
targetAvatar.Size = UDim2.new(0, 54, 0, 54)
targetAvatar.Position = UDim2.new(0, 9, 0.5, -27)
targetAvatar.BackgroundColor3 = Color3.fromRGB(38, 44, 62)
targetAvatar.BorderSizePixel = 0
targetAvatar.Image = ""
targetAvatar.Parent = targetCard
Instance.new("UICorner", targetAvatar).CornerRadius = UDim.new(1, 0)

local targetNameLbl = Instance.new("TextLabel")
targetNameLbl.Size = UDim2.new(1, -74, 0, 22)
targetNameLbl.Position = UDim2.new(0, 70, 0, 12)
targetNameLbl.BackgroundTransparency = 1
targetNameLbl.Text = "لم يتم تحديد عضو"
targetNameLbl.TextXAlignment = Enum.TextXAlignment.Left
targetNameLbl.TextColor3 = Color3.fromRGB(245, 248, 255)
targetNameLbl.TextSize = 12
targetNameLbl.Font = Enum.Font.GothamBold
targetNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
targetNameLbl.Parent = targetCard

local targetUserLbl = Instance.new("TextLabel")
targetUserLbl.Size = UDim2.new(1, -74, 0, 20)
targetUserLbl.Position = UDim2.new(0, 70, 0, 35)
targetUserLbl.BackgroundTransparency = 1
targetUserLbl.Text = "@---"
targetUserLbl.TextXAlignment = Enum.TextXAlignment.Left
targetUserLbl.TextColor3 = Color3.fromRGB(130, 175, 255)
targetUserLbl.TextSize = 11
targetUserLbl.Font = Enum.Font.Gotham
targetUserLbl.TextTruncate = Enum.TextTruncate.AtEnd
targetUserLbl.Parent = targetCard

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -16, 0, 26)
searchBox.Position = UDim2.new(0, 8, 0, 82)
searchBox.BackgroundColor3 = Color3.fromRGB(16, 19, 28)
searchBox.BorderSizePixel = 0
searchBox.ClearTextOnFocus = false
searchBox.Text = ""
searchBox.PlaceholderText = "اكتب اسم عضو للبحث والتحديد..."
searchBox.PlaceholderColor3 = Color3.fromRGB(130, 145, 175)
searchBox.TextColor3 = Color3.new(1, 1, 1)
searchBox.TextSize = 10
searchBox.Font = Enum.Font.GothamBold
searchBox.Parent = targetPage
Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 7)

local cycleBtn = makeActionBtn(targetPage, "تبديل العضو التالي", 114, Color3.fromRGB(55, 125, 195))
local clearTargetBtn = makeActionBtn(targetPage, "إلغاء تحديد العضو", 146, Color3.fromRGB(85, 60, 75))

local creditFooter = Instance.new("TextLabel")
creditFooter.Size = UDim2.new(1, -16, 0, 18)
creditFooter.Position = UDim2.new(0, 8, 1, -20)
creditFooter.BackgroundTransparency = 1
creditFooter.Text = SCRIPT_CREDIT
creditFooter.TextColor3 = Color3.fromRGB(150, 165, 200)
creditFooter.TextSize = 11
creditFooter.Font = Enum.Font.GothamBold
creditFooter.Parent = contentArea

-- دوال التحديث والتحديد
local function refreshTargetDisplay()
	if selectedTarget and selectedTarget.Parent then
		targetNameLbl.Text = selectedTarget.DisplayName
		targetUserLbl.Text = "@" .. selectedTarget.Name
		targetAvatar.Image = getPlayerAvatarUrl(selectedTarget)
		cmdTargetHint.Text = "العضو المحدد: " .. selectedTarget.DisplayName .. " (@" .. selectedTarget.Name .. ")"
	else
		selectedTarget = nil
		targetNameLbl.Text = "لم يتم تحديد عضو"
		targetUserLbl.Text = "@---"
		targetAvatar.Image = ""
		cmdTargetHint.Text = "العضو المحدد: غير محدد (اختره من تبويب تحديد عضو)"
	end
end

local function setActiveTab(tabName)
	activeTab = tabName
	mainPage.Visible = (tabName == "MAIN")
	cmdPage.Visible = (tabName == "CMD")
	targetPage.Visible = (tabName == "TARGET")

	tabMain.BackgroundColor3 = (tabName == "MAIN") and Color3.fromRGB(65, 115, 225) or Color3.fromRGB(36, 44, 64)
	tabCmd.BackgroundColor3 = (tabName == "CMD") and Color3.fromRGB(195, 65, 85) or Color3.fromRGB(36, 44, 64)
	tabTarget.BackgroundColor3 = (tabName == "TARGET") and Color3.fromRGB(45, 130, 165) or Color3.fromRGB(36, 44, 64)
end

local function syncPanelLayout()
	if minimized then
		contentArea.Visible = false
		minBtn.Text = "+"
		sidePanel.Size = UDim2.new(0, PANEL_W, 0, 34)
	else
		contentArea.Visible = true
		minBtn.Text = "-"
		sidePanel.Size = UDim2.new(0, PANEL_W, 0, PANEL_H)
		setActiveTab(activeTab)
	end
end

local function cycleNextPlayer()
	local list = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			table.insert(list, plr)
		end
	end
	if #list == 0 then
		selectedTarget = nil
		refreshTargetDisplay()
		return
	end
	local idx = 1
	if selectedTarget then
		for i, plr in ipairs(list) do
			if plr == selectedTarget then
				idx = (i % #list) + 1
				break
			end
		end
	end
	selectedTarget = list[idx]
	refreshTargetDisplay()
end

local function findTargetByQuery(qText)
	local q = string.lower((qText or ""):match("^%s*(.-)%s*$") or "")
	if q == "" then return nil end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			if string.lower(plr.Name):find(q, 1, true) or string.lower(plr.DisplayName):find(q, 1, true) then
				return plr
			end
		end
	end
	return nil
end

local function applyFullProtection(char, hum, root, dt)
	if not fullGuardEnabled or not char or not hum or not root then return end

	if fallCooldown > 0 then
		fallCooldown = math.max(0, fallCooldown - dt)
	end

	-- إزالة أي قوى دفع خارجية
	for _, child in ipairs(root:GetChildren()) do
		if child:IsA("BodyVelocity") or child:IsA("BodyGyro") or child:IsA("BodyThrust") or child:IsA("LinearVelocity") or child:IsA("VectorForce") then
			child:Destroy()
		end
	end

	-- منع فقدان الاتزان والصفع المفرط
	hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	if hum.PlatformStand and not hitTargetEnabled and not griefPinEnabled then
		hum.PlatformStand = false
	end

	local vel = root.AssemblyLinearVelocity
	if vel.Magnitude > 260 then
		root.AssemblyLinearVelocity = vel.Unit * 140
	end
	if root.AssemblyAngularVelocity.Magnitude > 65 then
		root.AssemblyAngularVelocity = Vector3.zero
	end

	-- حماية من السقوط
	local isFallingFast = (vel.Y < -65) or (root.Position.Y < -35)
	if isFallingFast and lastSafeCFrame and fallCooldown <= 0 then
		fallCooldown = 0.8
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.CFrame = lastSafeCFrame + Vector3.new(0, 2, 0)
	elseif not isFallingFast and root.Position.Y > -20 and hum.FloorMaterial ~= Enum.Material.Air then
		lastSafeCFrame = root.CFrame
	end
end

local function applyHitAndPinCommands(char, hum, root, dt)
	if not selectedTarget or not selectedTarget.Parent or selectedTarget == player then
		return
	end
	local tChar = selectedTarget.Character
	local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
	local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
	if not tRoot or not tHum or tHum.Health <= 0 then
		return
	end

	spinPhase += (dt or 0.016) * 24

	if hitTargetEnabled then
		-- أول ما يضغط يجي عند ظهر العضو ويلصق فيه ويدبل ورا بعض
		local behindDir = -tRoot.CFrame.LookVector
		local flatBehind = Vector3.new(behindDir.X, 0, behindDir.Z)
		if flatBehind.Magnitude < 0.1 then
			flatBehind = Vector3.new(0, 0, -1)
		else
			flatBehind = flatBehind.Unit
		end

		local doublePulse = math.sin(spinPhase * 1.4) * 1.15
		local stickPos = tRoot.Position + (flatBehind * (1.85 + math.max(0, doublePulse)))
		root.CFrame = CFrame.lookAt(stickPos, Vector3.new(tRoot.Position.X, stickPos.Y, tRoot.Position.Z))
		root.AssemblyLinearVelocity = Vector3.new(flatBehind.X * 42, 0, flatBehind.Z * 42)
	elseif griefPinEnabled then
		-- تخريب وتنشيب عضو: يلتصق بالعضو ويدور حوله ليحشره ويعطله
		local offsetAngle = spinPhase
		local ringOffset = Vector3.new(math.cos(offsetAngle) * 1.6, 0, math.sin(offsetAngle) * 1.6)
		local pinPos = tRoot.Position + ringOffset
		root.CFrame = CFrame.lookAt(pinPos, Vector3.new(tRoot.Position.X, pinPos.Y, tRoot.Position.Z))
		root.AssemblyLinearVelocity = (tRoot.Position - root.Position) * 6
	end
end

-- أحداث التبويبات والأزرار
tabMain.Activated:Connect(function()
	setActiveTab("MAIN")
end)

tabCmd.Activated:Connect(function()
	setActiveTab("CMD")
end)

tabTarget.Activated:Connect(function()
	setActiveTab("TARGET")
end)

goCommandsBtn.Activated:Connect(function()
	setActiveTab("CMD")
end)

goTargetBtn.Activated:Connect(function()
	setActiveTab("TARGET")
end)

minBtn.Activated:Connect(function()
	minimized = not minimized
	syncPanelLayout()
end)

hitBtn.Activated:Connect(function()
	hitTargetEnabled = not hitTargetEnabled
	if hitTargetEnabled then
		griefPinEnabled = false
		griefPinBtn.Text = "تخريب وتنشيب عضو: OFF"
		griefPinBtn.BackgroundColor3 = Color3.fromRGB(185, 95, 30)
		hitBtn.Text = "ضرب عضو (ظهر ولصق وتدبيل): ON"
		hitBtn.BackgroundColor3 = Color3.fromRGB(235, 75, 90)
	else
		hitBtn.Text = "ضرب عضو (ظهر ولصق وتدبيل): OFF"
		hitBtn.BackgroundColor3 = Color3.fromRGB(205, 65, 75)
	end
end)

afkBtn.Activated:Connect(function()
	afkEnabled = not afkEnabled
	if afkEnabled then
		afkBtn.Text = "وضع AFK: ON"
		afkBtn.BackgroundColor3 = Color3.fromRGB(125, 100, 225)
	else
		afkBtn.Text = "وضع AFK: OFF"
		afkBtn.BackgroundColor3 = Color3.fromRGB(95, 80, 165)
	end
end)

guardAllBtn.Activated:Connect(function()
	fullGuardEnabled = not fullGuardEnabled
	if fullGuardEnabled then
		guardAllBtn.Text = "حماية صفع وضرب وكل شيء: ON"
		guardAllBtn.BackgroundColor3 = Color3.fromRGB(30, 145, 115)
	else
		guardAllBtn.Text = "حماية صفع وضرب وكل شيء: OFF"
		guardAllBtn.BackgroundColor3 = Color3.fromRGB(75, 80, 95)
	end
end)

griefPinBtn.Activated:Connect(function()
	griefPinEnabled = not griefPinEnabled
	if griefPinEnabled then
		hitTargetEnabled = false
		hitBtn.Text = "ضرب عضو (ظهر ولصق وتدبيل): OFF"
		hitBtn.BackgroundColor3 = Color3.fromRGB(205, 65, 75)
		griefPinBtn.Text = "تخريب وتنشيب عضو: ON"
		griefPinBtn.BackgroundColor3 = Color3.fromRGB(225, 125, 35)
	else
		griefPinBtn.Text = "تخريب وتنشيب عضو: OFF"
		griefPinBtn.BackgroundColor3 = Color3.fromRGB(185, 95, 30)
	end
end)

cycleBtn.Activated:Connect(function()
	cycleNextPlayer()
end)

clearTargetBtn.Activated:Connect(function()
	selectedTarget = nil
	hitTargetEnabled = false
	griefPinEnabled = false
	hitBtn.Text = "ضرب عضو (ظهر ولصق وتدبيل): OFF"
	hitBtn.BackgroundColor3 = Color3.fromRGB(205, 65, 75)
	griefPinBtn.Text = "تخريب وتنشيب عضو: OFF"
	griefPinBtn.BackgroundColor3 = Color3.fromRGB(185, 95, 30)
	refreshTargetDisplay()
end)

searchBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		local found = findTargetByQuery(searchBox.Text)
		if found then
			selectedTarget = found
			refreshTargetDisplay()
		end
	end
end)

player.Idled:Connect(function()
	if afkEnabled then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	if selectedTarget == plr then
		selectedTarget = nil
		refreshTargetDisplay()
	end
end)

RunService.RenderStepped:Connect(function(dt)
	if afkEnabled then
		afkTimer += dt
		if afkTimer >= 45 then
			afkTimer = 0
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end
	end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not hum or not root then return end

	pcall(applyFullProtection, char, hum, root, dt)
	if hitTargetEnabled or griefPinEnabled then
		pcall(applyHitAndPinCommands, char, hum, root, dt)
	end
end)

refreshTargetDisplay()
setActiveTab("MAIN")

task.spawn(function()
	local tw = TweenService:Create(
		loadBarFill,
		TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = UDim2.new(1, 0, 1, 0) }
	)
	tw:Play()
	tw.Completed:Wait()
	loadTitle.Text = "اكتمل التحميل!"
	task.wait(0.2)
	loadFrame.Visible = false
	sidePanel.Visible = true
end)
