local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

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
local MAIN_W = 248
local MAIN_H = 382

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, MAIN_W, 0, MAIN_H)
mainFrame.Position = UDim2.new(0, 14, 0.16, 0)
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
titleLbl.Size = UDim2.new(1, -68, 1, 0)
titleLbl.Position = UDim2.new(0, 10, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "تحديد اسم عضو"
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.TextColor3 = Color3.fromRGB(245, 248, 255)
titleLbl.TextSize = 13
titleLbl.Font = Enum.Font.GothamBold
titleLbl.Parent = header

local refreshBtn = Instance.new("TextButton")
refreshBtn.Size = UDim2.new(0, 24, 0, 24)
refreshBtn.Position = UDim2.new(1, -56, 0.5, -12)
refreshBtn.BackgroundColor3 = Color3.fromRGB(55, 70, 105)
refreshBtn.BorderSizePixel = 0
refreshBtn.Text = "↻"
refreshBtn.TextColor3 = Color3.new(1, 1, 1)
refreshBtn.TextSize = 14
refreshBtn.Font = Enum.Font.GothamBold
refreshBtn.Parent = header
Instance.new("UICorner", refreshBtn).CornerRadius = UDim.new(0, 6)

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

local selectedLbl = Instance.new("TextLabel")
selectedLbl.Size = UDim2.new(1, -16, 0, 22)
selectedLbl.Position = UDim2.new(0, 8, 0, 6)
selectedLbl.BackgroundColor3 = Color3.fromRGB(28, 33, 46)
selectedLbl.BorderSizePixel = 0
selectedLbl.Text = "العضو المحدد: لا يوجد"
selectedLbl.TextColor3 = Color3.fromRGB(160, 200, 255)
selectedLbl.TextSize = 11
selectedLbl.Font = Enum.Font.GothamBold
selectedLbl.Parent = body
Instance.new("UICorner", selectedLbl).CornerRadius = UDim.new(0, 6)

local listScroll = Instance.new("ScrollingFrame")
listScroll.Size = UDim2.new(1, -16, 0, 134)
listScroll.Position = UDim2.new(0, 8, 0, 33)
listScroll.BackgroundColor3 = Color3.fromRGB(15, 18, 26)
listScroll.BorderSizePixel = 0
listScroll.ScrollBarThickness = 4
listScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
listScroll.Parent = body
Instance.new("UICorner", listScroll).CornerRadius = UDim.new(0, 8)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 5)
layout.SortOrder = Enum.SortOrder.Name
layout.Parent = listScroll

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -16, 0, 18)
statusLbl.Position = UDim2.new(0, 8, 0, 171)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "اختر عضواً مع صورة سكنه أولاً"
statusLbl.TextColor3 = Color3.fromRGB(185, 195, 215)
statusLbl.TextSize = 10
statusLbl.Font = Enum.Font.Gotham
statusLbl.Parent = body

local function makeActionBtn(text, xScale, xOffset, wScale, wOffset, yPos, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(wScale, wOffset, 0, 27)
	b.Position = UDim2.new(xScale, xOffset, 0, yPos)
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Text = text
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextSize = 11
	b.Font = Enum.Font.GothamBold
	b.Parent = body
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	return b
end

local followBtn = makeActionBtn("لحق عضو: OFF", 0, 8, 0.5, -11, 192, Color3.fromRGB(35, 145, 85))
local spectateBtn = makeActionBtn("مراقبة عضو: OFF", 0.5, 3, 0.5, -11, 192, Color3.fromRGB(55, 110, 190))

local hitBtn = makeActionBtn("ضرب عضو", 0, 8, 0.5, -11, 224, Color3.fromRGB(185, 95, 30))
local flingBtn = makeActionBtn("طيران العضو: OFF", 0.5, 3, 0.5, -11, 224, Color3.fromRGB(155, 45, 75))

-- خيارات إضافية مقترحة: العودة لمكانك + إيقاف الكل
local returnBtn = makeActionBtn("العودة لمكاني", 0, 8, 0.5, -11, 256, Color3.fromRGB(80, 75, 165))
local stopAllBtn = makeActionBtn("إيقاف الكل", 0.5, 3, 0.5, -11, 256, Color3.fromRGB(120, 45, 55))

-- حالة التحكم
local selectedPlayer = nil
local followActive = false
local spectateActive = false
local flingActive = false
local flingToken = 0
local savedCFrame = nil
local minimized = false

local function getTargetParts(plr)
	if not plr or not plr.Parent then return nil end
	local char = plr.Character
	if not char then return nil end
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return nil end
	return char, root, hum
end

local function captureMySpot()
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if myRoot and not followActive and not flingActive then
		savedCFrame = myRoot.CFrame
	end
end

local function setFlingState(state)
	flingActive = state
	if not state then
		flingToken += 1
	end
	flingBtn.Text = flingActive and "طيران العضو: ON" or "طيران العضو: OFF"
	flingBtn.BackgroundColor3 = flingActive and Color3.fromRGB(220, 55, 95) or Color3.fromRGB(155, 45, 75)
end

local function setSpectateState(state)
	spectateActive = state
	spectateBtn.Text = spectateActive and "مراقبة عضو: ON" or "مراقبة عضو: OFF"
	spectateBtn.BackgroundColor3 = spectateActive and Color3.fromRGB(70, 145, 240) or Color3.fromRGB(55, 110, 190)

	if not spectateActive then
		local myChar = player.Character
		local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
		if myHum then
			camera.CameraType = Enum.CameraType.Custom
			camera.CameraSubject = myHum
		end
	end
end

local function stopAllActions(reasonText)
	followActive = false
	followBtn.Text = "لحق عضو: OFF"
	followBtn.BackgroundColor3 = Color3.fromRGB(35, 145, 85)
	setFlingState(false)
	setSpectateState(false)
	if reasonText then
		statusLbl.Text = reasonText
	end
end

local function selectMember(plr)
	selectedPlayer = plr
	if plr then
		selectedLbl.Text = "العضو المحدد: " .. plr.Name
		statusLbl.Text = "تم تحديد " .. plr.DisplayName
		if spectateActive then
			local _, _, tHum = getTargetParts(plr)
			if tHum then
				camera.CameraType = Enum.CameraType.Custom
				camera.CameraSubject = tHum
			end
		end
	else
		selectedLbl.Text = "العضو المحدد: لا يوجد"
		stopAllActions("تم إلغاء تحديد العضو")
	end
end

local function loadAvatarImage(imgLabel, userId)
	task.spawn(function()
		local ok, content = pcall(function()
			return Players:GetUserThumbnailAsync(
				userId,
				Enum.ThumbnailType.AvatarBust,
				Enum.ThumbnailSize.Size100x100
			)
		end)
		if ok and content and imgLabel and imgLabel.Parent then
			imgLabel.Image = content
		end
	end)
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
			local isSelected = (selectedPlayer == plr)

			local itemBtn = Instance.new("TextButton")
			itemBtn.Size = UDim2.new(1, -8, 0, 34)
			itemBtn.BackgroundColor3 = isSelected and Color3.fromRGB(55, 115, 210) or Color3.fromRGB(28, 33, 47)
			itemBtn.BorderSizePixel = 0
			itemBtn.Text = ""
			itemBtn.Parent = listScroll
			Instance.new("UICorner", itemBtn).CornerRadius = UDim.new(0, 7)

			local avatarImg = Instance.new("ImageLabel")
			avatarImg.Size = UDim2.new(0, 26, 0, 26)
			avatarImg.Position = UDim2.new(0, 4, 0.5, -13)
			avatarImg.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
			avatarImg.BorderSizePixel = 0
			avatarImg.Parent = itemBtn
			Instance.new("UICorner", avatarImg).CornerRadius = UDim.new(1, 0)
			loadAvatarImage(avatarImg, plr.UserId)

			local nameTxt = Instance.new("TextLabel")
			nameTxt.Size = UDim2.new(1, -38, 1, 0)
			nameTxt.Position = UDim2.new(0, 34, 0, 0)
			nameTxt.BackgroundTransparency = 1
			nameTxt.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
			nameTxt.TextXAlignment = Enum.TextXAlignment.Left
			nameTxt.TextColor3 = Color3.new(1, 1, 1)
			nameTxt.TextSize = 11
			nameTxt.Font = Enum.Font.GothamBold
			nameTxt.TextTruncate = Enum.TextTruncate.AtEnd
			nameTxt.Parent = itemBtn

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

minBtn.Activated:Connect(function()
	minimized = not minimized
	body.Visible = not minimized
	minBtn.Text = minimized and "+" or "-"
	mainFrame.Size = minimized and UDim2.new(0, MAIN_W, 0, 34) or UDim2.new(0, MAIN_W, 0, MAIN_H)
end)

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
	if not followActive then
		captureMySpot()
	end
	followActive = not followActive
	followBtn.Text = followActive and "لحق عضو: ON" or "لحق عضو: OFF"
	followBtn.BackgroundColor3 = followActive and Color3.fromRGB(25, 180, 95) or Color3.fromRGB(35, 145, 85)
	statusLbl.Text = followActive and ("جاري لحاق " .. selectedPlayer.Name) or "تم إيقاف اللحاق"
end)

spectateBtn.Activated:Connect(function()
	if not selectedPlayer then
		statusLbl.Text = "اختر عضواً أولاً لمراقبته"
		return
	end
	setSpectateState(not spectateActive)
	statusLbl.Text = spectateActive and ("جاري مراقبة " .. selectedPlayer.Name) or "تم إيقاف المراقبة"
end)

hitBtn.Activated:Connect(function()
	local _, tRoot, tHum = getTargetParts(selectedPlayer)
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not tRoot or not myRoot then
		statusLbl.Text = "العضو غير متاح حالياً"
		return
	end

	captureMySpot()
	local dir = (tRoot.Position - myRoot.Position)
	if dir.Magnitude < 0.1 then
		dir = myRoot.CFrame.LookVector
	else
		dir = dir.Unit
	end

	myRoot.CFrame = CFrame.new(tRoot.Position - dir * 3, tRoot.Position)
	myRoot.AssemblyLinearVelocity = dir * 95 + Vector3.new(0, 22, 0)

	pcall(function()
		tRoot.AssemblyLinearVelocity = dir * 110 + Vector3.new(0, 30, 0)
		if tHum then
			tHum.Sit = true
		end
	end)

	statusLbl.Text = "تم تنفيذ ضرب على " .. selectedPlayer.Name
end)

flingBtn.Activated:Connect(function()
	if flingActive then
		setFlingState(false)
		statusLbl.Text = "تم إيقاف طيران العضو"
		return
	end

	if not selectedPlayer then
		statusLbl.Text = "اختر عضواً أولاً لتشغيل طيران العضو"
		return
	end

	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then
		statusLbl.Text = "شخصيتك غير جاهزة حالياً"
		return
	end

	captureMySpot()
	local returnCFrame = savedCFrame or myRoot.CFrame
	setFlingState(true)
	flingToken += 1
	local currentToken = flingToken
	statusLbl.Text = "جاري إطارة " .. selectedPlayer.Name .. " تلقائياً..."

	task.spawn(function()
		while flingActive and currentToken == flingToken do
			local _, tRoot, tHum = getTargetParts(selectedPlayer)
			local charNow = player.Character
			local rootNow = charNow and charNow:FindFirstChild("HumanoidRootPart")
			if not tRoot or not rootNow then
				break
			end

			local launchVel = Vector3.new(0, 220, 0) + (tRoot.CFrame.LookVector * 180)
			for _ = 1, 5 do
				if not flingActive or currentToken ~= flingToken or not tRoot.Parent or not rootNow.Parent then
					break
				end
				rootNow.CFrame = tRoot.CFrame * CFrame.new(0, 0, -1.5)
				rootNow.AssemblyLinearVelocity = launchVel
				rootNow.AssemblyAngularVelocity = Vector3.new(0, 260, 0)
				pcall(function()
					tRoot.AssemblyLinearVelocity = launchVel
					if tHum then
						tHum.PlatformStand = true
					end
				end)
				RunService.Heartbeat:Wait()
			end

			pcall(function()
				rootNow.AssemblyAngularVelocity = Vector3.zero
				rootNow.AssemblyLinearVelocity = Vector3.zero
				rootNow.CFrame = returnCFrame
			end)
			task.wait(0.15)
		end

		local charEnd = player.Character
		local rootEnd = charEnd and charEnd:FindFirstChild("HumanoidRootPart")
		if rootEnd then
			pcall(function()
				rootEnd.AssemblyAngularVelocity = Vector3.zero
				rootEnd.AssemblyLinearVelocity = Vector3.zero
				rootEnd.CFrame = returnCFrame
			end)
		end
		setFlingState(false)
	end)
end)

returnBtn.Activated:Connect(function()
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then return end
	stopAllActions()
	if savedCFrame then
		myRoot.AssemblyLinearVelocity = Vector3.zero
		myRoot.AssemblyAngularVelocity = Vector3.zero
		myRoot.CFrame = savedCFrame
		statusLbl.Text = "تمت العودة لمكانك المحفوظ"
	else
		statusLbl.Text = "لا يوجد موقع محفوظ بعد"
	end
end)

stopAllBtn.Activated:Connect(function()
	stopAllActions("تم إيقاف جميع الأوضاع")
end)

RunService.RenderStepped:Connect(function()
	if not spectateActive or not selectedPlayer then return end
	local _, _, tHum = getTargetParts(selectedPlayer)
	if tHum then
		camera.CameraType = Enum.CameraType.Custom
		camera.CameraSubject = tHum
	end
end)

RunService.Heartbeat:Connect(function()
	if not followActive or not selectedPlayer or flingActive then return end
	local _, tRoot = getTargetParts(selectedPlayer)
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not tRoot or not myRoot then return end

	local behindPos = tRoot.Position - (tRoot.CFrame.LookVector * 4) + Vector3.new(0, 1.5, 0)
	myRoot.CFrame = CFrame.new(behindPos, tRoot.Position)
	myRoot.AssemblyLinearVelocity = Vector3.zero
end)

player.CharacterAdded:Connect(function()
	stopAllActions()
	savedCFrame = nil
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
