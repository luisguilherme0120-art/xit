local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer

if shared._GhostKhad_Cleanup then
	pcall(shared._GhostKhad_Cleanup)
end
if shared._GhostKhadPC_Cleanup then
	pcall(shared._GhostKhadPC_Cleanup)
end
if shared._GhostKhadMobile_Cleanup then
	pcall(shared._GhostKhadMobile_Cleanup)
end

local CFG = {
	ESP = true,
	RivalOnly = true,
	MaxDist = 450,
	MinForwardDot = 0.15,
	FovRadius = 260,
	AimPart = "Head",
	ProjectileSpeed = 0,
	PredictionLead = 1.0,
	AimAssist = true,
	SnapDirect = true,
	AimSmooth = 100,
	FireCooldown = 0.14,
	AutoShoot = true,
	ForceMouseClick = true,
	IgnoreLOS = false,
	ThirdPersonSafeCam = true,
	CrosshairGatePx = 24,
	FpsBoost = true,
	MenuOpen = true,
	ToggleMenuKey = Enum.KeyCode.F6,
	ToggleAutoShootKey = Enum.KeyCode.G,
	ToggleAimAssistKey = Enum.KeyCode.V,
	Col = Color3.fromRGB(68, 92, 255),
	Outline = Color3.fromRGB(168, 128, 255),
	AccentBlue = Color3.fromRGB(52, 118, 255),
	AccentPurple = Color3.fromRGB(154, 88, 255),
	TextSoft = Color3.fromRGB(224, 214, 255),
	OffBgB = Color3.fromRGB(42, 24, 64),
	PanelBg = Color3.fromRGB(15, 14, 29),
	RowBg = Color3.fromRGB(24, 22, 46),
	TargetScanInterval = 0.015,
	IdleScanInterval = 0.05,
	EspUpdateInterval = 0.05,
	FpsBoostTargetInterval = 0.03,
	FpsBoostIdleInterval = 0.12,
	FpsBoostEspInterval = 0.14,
}

local function resolveGuiParent()
	local ok, hui = pcall(function()
		return gethui and gethui()
	end)
	if ok and typeof(hui) == "Instance" then
		return hui
	end
	local okCore, cg = pcall(function()
		return CoreGui
	end)
	if okCore and cg then
		local testOk = pcall(function()
			local f = Instance.new("Folder")
			f.Parent = cg
			f:Destroy()
		end)
		if testOk then return cg end
	end
	return LP:FindFirstChildOfClass("PlayerGui") or LP:WaitForChild("PlayerGui", 5)
end

local GuiParent = resolveGuiParent()
if GuiParent then
	for _, name in ipairs({ "GhostKhad_Gui", "GhostKhad_MobileGui" }) do
		local oldGui = GuiParent:FindFirstChild(name)
		if oldGui then oldGui:Destroy() end
	end
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "GhostKhad_MobileGui"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.DisplayOrder = 999999
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = GuiParent

local conns = {}

local function makeDraggable(frame, handle)
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	table.insert(conns, handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			dragInput = input

			table.insert(conns, input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end))
		end
	end))

	table.insert(conns, handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end))

	table.insert(conns, UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end))
end

local MiniBtn = Instance.new("TextButton")
MiniBtn.Name = "MiniMenuBtn"
MiniBtn.Size = UDim2.new(0, 56, 0, 26)
MiniBtn.Position = UDim2.new(0, 12, 0.5, -13)
MiniBtn.BackgroundColor3 = CFG.PanelBg
MiniBtn.BorderSizePixel = 0
MiniBtn.Font = Enum.Font.GothamBold
MiniBtn.TextSize = 10
MiniBtn.TextColor3 = CFG.TextSoft
MiniBtn.Text = "MENU"
MiniBtn.ZIndex = 40
MiniBtn.Parent = Gui
Instance.new("UICorner", MiniBtn).CornerRadius = UDim.new(0, 7)

local miniStroke = Instance.new("UIStroke")
miniStroke.Thickness = 1.2
miniStroke.Color = CFG.Outline
miniStroke.Transparency = 0.25
miniStroke.Parent = MiniBtn

local Menu = Instance.new("Frame")
Menu.Name = "GhostKhad_Menu"
Menu.AnchorPoint = Vector2.new(0.5, 0.5)
Menu.Size = UDim2.new(0, 264, 0, 360)
Menu.Position = UDim2.new(0.5, 0, 0.5, 0)
Menu.BackgroundColor3 = CFG.PanelBg
Menu.BorderSizePixel = 0
Menu.Visible = CFG.MenuOpen
Menu.ZIndex = 25
Menu.Parent = Gui
Instance.new("UICorner", Menu).CornerRadius = UDim.new(0, 12)

local menuStroke = Instance.new("UIStroke")
menuStroke.Thickness = 1.3
menuStroke.Color = CFG.Outline
menuStroke.Transparency = 0.2
menuStroke.Parent = Menu

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 36)
Header.BackgroundColor3 = Color3.fromRGB(36, 30, 88)
Header.BorderSizePixel = 0
Header.ZIndex = 26
Header.Parent = Menu
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -46, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextColor3 = Color3.fromRGB(240, 238, 255)
Title.Text = "GhostKhad  •  Mobile"
Title.ZIndex = 27
Title.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseX"
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -32, 0.5, -13)
CloseBtn.BackgroundColor3 = CFG.OffBgB
CloseBtn.BorderSizePixel = 0
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Text = "X"
CloseBtn.ZIndex = 28
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

makeDraggable(Menu, Header)
makeDraggable(MiniBtn, MiniBtn)

local Body = Instance.new("ScrollingFrame")
Body.Size = UDim2.new(1, -12, 1, -46)
Body.Position = UDim2.new(0, 6, 0, 42)
Body.BackgroundTransparency = 1
Body.BorderSizePixel = 0
Body.ScrollBarThickness = 3
Body.ScrollBarImageColor3 = CFG.Outline
Body.ScrollingDirection = Enum.ScrollingDirection.Y
Body.AutomaticCanvasSize = Enum.AutomaticSize.None
Body.CanvasSize = UDim2.new(0, 0, 0, 520)
Body.ZIndex = 26
Body.Parent = Menu

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 5)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = Body

local refreshUI = {}
local hideAllESP = nil
local setFpsBoost = nil

local function setMenuOpen(state)
	CFG.MenuOpen = state
	Menu.Visible = state
	MiniBtn.BackgroundColor3 = state and Color3.fromRGB(36, 30, 88) or CFG.PanelBg
end

setMenuOpen(CFG.MenuOpen)

table.insert(conns, CloseBtn.MouseButton1Click:Connect(function()
	setMenuOpen(false)
end))

table.insert(conns, MiniBtn.MouseButton1Click:Connect(function()
	setMenuOpen(not CFG.MenuOpen)
end))

local function makeToggle(order, label, key, onChange)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 30)
	row.BackgroundColor3 = CFG.RowBg
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.ZIndex = 27
	row.Parent = Body
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.62, -8, 1, 0)
	lbl.Position = UDim2.new(0, 8, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = CFG.TextSoft
	lbl.Text = label
	lbl.ZIndex = 28
	lbl.Parent = row

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 66, 0, 22)
	btn.Position = UDim2.new(1, -72, 0.5, -11)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 10
	btn.TextColor3 = Color3.fromRGB(240, 240, 255)
	btn.BorderSizePixel = 0
	btn.ZIndex = 28
	btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

	local function paint()
		local active = CFG[key]
		btn.Text = active and "ON" or "OFF"
		btn.BackgroundColor3 = active and CFG.AccentBlue or CFG.OffBgB
	end
	paint()
	table.insert(refreshUI, paint)

	table.insert(conns, btn.MouseButton1Click:Connect(function()
		CFG[key] = not CFG[key]
		paint()
		if onChange then onChange(CFG[key]) end
	end))
end

local function makeNumber(order, label, key, step, minVal, maxVal, fmt)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 30)
	row.BackgroundColor3 = CFG.RowBg
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.ZIndex = 27
	row.Parent = Body
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.48, -6, 1, 0)
	lbl.Position = UDim2.new(0, 8, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = CFG.TextSoft
	lbl.Text = label
	lbl.ZIndex = 28
	lbl.Parent = row

	local minus = Instance.new("TextButton")
	minus.Size = UDim2.new(0, 24, 0, 22)
	minus.Position = UDim2.new(1, -102, 0.5, -11)
	minus.Font = Enum.Font.GothamBold
	minus.TextSize = 12
	minus.Text = "-"
	minus.BackgroundColor3 = CFG.OffBgB
	minus.TextColor3 = CFG.TextSoft
	minus.BorderSizePixel = 0
	minus.ZIndex = 28
	minus.Parent = row
	Instance.new("UICorner", minus).CornerRadius = UDim.new(0, 6)

	local valLbl = Instance.new("TextLabel")
	valLbl.Size = UDim2.new(0, 46, 0, 22)
	valLbl.Position = UDim2.new(1, -76, 0.5, -11)
	valLbl.BackgroundTransparency = 1
	valLbl.Font = Enum.Font.GothamBold
	valLbl.TextSize = 10
	valLbl.TextColor3 = CFG.Outline
	valLbl.ZIndex = 28
	valLbl.Parent = row

	local plus = Instance.new("TextButton")
	plus.Size = UDim2.new(0, 24, 0, 22)
	plus.Position = UDim2.new(1, -28, 0.5, -11)
	plus.Font = Enum.Font.GothamBold
	plus.TextSize = 12
	plus.Text = "+"
	plus.BackgroundColor3 = CFG.AccentPurple
	plus.TextColor3 = Color3.fromRGB(255, 255, 255)
	plus.BorderSizePixel = 0
	plus.ZIndex = 28
	plus.Parent = row
	Instance.new("UICorner", plus).CornerRadius = UDim.new(0, 6)

	local function paint()
		valLbl.Text = string.format(fmt or "%.0f", CFG[key])
	end
	paint()
	table.insert(refreshUI, paint)

	table.insert(conns, minus.MouseButton1Click:Connect(function()
		CFG[key] = math.clamp(CFG[key] - step, minVal, maxVal)
		paint()
	end))
	table.insert(conns, plus.MouseButton1Click:Connect(function()
		CFG[key] = math.clamp(CFG[key] + step, minVal, maxVal)
		paint()
	end))
end

makeToggle(1, "ESP", "ESP", function(active)
	if not active and hideAllESP then
		hideAllESP()
	end
end)
makeToggle(2, "Rival Only", "RivalOnly")
makeToggle(3, "Aimbot / Puxar", "AimAssist")
makeToggle(4, "Snap Direct", "SnapDirect")
makeToggle(5, "3P Safe Cam", "ThirdPersonSafeCam")
makeToggle(6, "Auto Shoot", "AutoShoot")
makeToggle(7, "Force Mouse Click", "ForceMouseClick")
makeToggle(8, "Ignore Wall / LOS", "IgnoreLOS")

do
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 30)
	row.BackgroundColor3 = CFG.RowBg
	row.BorderSizePixel = 0
	row.LayoutOrder = 9
	row.ZIndex = 27
	row.Parent = Body
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.5, -8, 1, 0)
	lbl.Position = UDim2.new(0, 8, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = CFG.TextSoft
	lbl.Text = "Aim Part"
	lbl.ZIndex = 28
	lbl.Parent = row

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 102, 0, 22)
	btn.Position = UDim2.new(1, -108, 0.5, -11)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 10
	btn.BackgroundColor3 = CFG.AccentBlue
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.BorderSizePixel = 0
	btn.ZIndex = 28
	btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

	local function paint()
		btn.Text = CFG.AimPart
	end
	paint()
	table.insert(refreshUI, paint)

	table.insert(conns, btn.MouseButton1Click:Connect(function()
		CFG.AimPart = (CFG.AimPart == "Head") and "HumanoidRootPart" or "Head"
		paint()
	end))
end

makeNumber(10, "FOV Radius", "FovRadius", 20, 40, 600, "%.0f")
makeNumber(11, "Max Dist", "MaxDist", 50, 100, 1500, "%.0f")
makeNumber(12, "Aim Smooth", "AimSmooth", 5, 2, 100, "%.0f")
makeNumber(13, "Fire Cooldown", "FireCooldown", 0.02, 0.02, 1.0, "%.2f")
makeNumber(14, "Proj Speed", "ProjectileSpeed", 50, 0, 2000, "%.0f")
makeToggle(15, "FPS Boost (Potato)", "FpsBoost", function(active)
	if setFpsBoost then
		setFpsBoost(active)
	end
end)

local function syncCanvas()
	Body.CanvasSize = UDim2.new(0, 0, 0, Layout.AbsoluteContentSize.Y + 12)
end
syncCanvas()
table.insert(conns, Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncCanvas))

local lastToggleClock = 0
local function tryToggleMenu()
	local now = os.clock()
	if (now - lastToggleClock) < 0.15 then return end
	lastToggleClock = now
	setMenuOpen(not CFG.MenuOpen)
end

table.insert(conns, UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if input.KeyCode == CFG.ToggleMenuKey or input.KeyCode == Enum.KeyCode.Insert then
		tryToggleMenu()
		return
	end
	if gameProcessed then return end
	if input.KeyCode == CFG.ToggleAutoShootKey then
		CFG.AutoShoot = not CFG.AutoShoot
		for _, fn in ipairs(refreshUI) do fn() end
	elseif input.KeyCode == CFG.ToggleAimAssistKey then
		CFG.AimAssist = not CFG.AimAssist
		for _, fn in ipairs(refreshUI) do fn() end
	end
end))

pcall(function()
	ContextActionService:UnbindAction("GhostKhad_ToggleMenu")
	ContextActionService:BindActionAtPriority(
		"GhostKhad_ToggleMenu",
		function(_, inputState)
			if inputState == Enum.UserInputState.Begin then
				tryToggleMenu()
			end
		end,
		false,
		Enum.ContextActionPriority.High.Value,
		CFG.ToggleMenuKey,
		Enum.KeyCode.Insert
	)
end)

local fpsBackup = {
	applied = false,
	lighting = {},
	effects = {},
	emitters = {},
	parts = {},
	terrain = {},
}

setFpsBoost = function(enabled)
	if enabled then
		if fpsBackup.applied then return end
		fpsBackup.applied = true

		fpsBackup.lighting = {
			GlobalShadows = Lighting.GlobalShadows,
			FogEnd = Lighting.FogEnd,
			Brightness = Lighting.Brightness,
		}
		pcall(function()
			Lighting.GlobalShadows = false
			Lighting.FogEnd = 1e9
		end)

		for _, obj in ipairs(Lighting:GetDescendants()) do
			if obj:IsA("PostEffect") then
				fpsBackup.effects[obj] = obj.Enabled
				obj.Enabled = false
			end
		end

		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			fpsBackup.terrain = {
				WaterWaveSize = terrain.WaterWaveSize,
				WaterReflectance = terrain.WaterReflectance,
				WaterTransparency = terrain.WaterTransparency,
			}
			pcall(function()
				terrain.WaterWaveSize = 0
				terrain.WaterReflectance = 0
				terrain.WaterTransparency = 1
			end)
		end

		local myChar = LP.Character
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
				if obj.Enabled then
					fpsBackup.emitters[obj] = true
					obj.Enabled = false
				end
			elseif obj:IsA("BasePart") and (not myChar or not obj:IsDescendantOf(myChar)) then
				local model = obj:FindFirstAncestorOfClass("Model")
				local isPlayerChar = model and Players:GetPlayerFromCharacter(model) ~= nil
				if not isPlayerChar and obj.Material ~= Enum.Material.SmoothPlastic then
					fpsBackup.parts[obj] = obj.Material
					pcall(function() obj.Material = Enum.Material.SmoothPlastic end)
				end
			end
		end
	else
		if not fpsBackup.applied then return end
		fpsBackup.applied = false

		for prop, val in pairs(fpsBackup.lighting) do
			pcall(function() Lighting[prop] = val end)
		end
		table.clear(fpsBackup.lighting)

		for obj, wasEnabled in pairs(fpsBackup.effects) do
			if obj and obj.Parent then
				pcall(function() obj.Enabled = wasEnabled end)
			end
		end
		table.clear(fpsBackup.effects)

		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			for prop, val in pairs(fpsBackup.terrain) do
				pcall(function() terrain[prop] = val end)
			end
		end
		table.clear(fpsBackup.terrain)

		for obj in pairs(fpsBackup.emitters) do
			if obj and obj.Parent then
				pcall(function() obj.Enabled = true end)
			end
		end
		table.clear(fpsBackup.emitters)

		for obj, mat in pairs(fpsBackup.parts) do
			if obj and obj.Parent then
				pcall(function() obj.Material = mat end)
			end
		end
		table.clear(fpsBackup.parts)
	end
end

if CFG.FpsBoost then
	task.defer(function()
		pcall(setFpsBoost, true)
	end)
end

local function isRival(p)
	if not p or p == LP then return false end
	if not CFG.RivalOnly then return true end
	local lpTeam, pTeam = LP.Team, p.Team
	if lpTeam and pTeam then return lpTeam ~= pTeam end
	return true
end

local aliveCache = {}
local function getAlive(p)
	local cached = aliveCache[p]
	if cached ~= nil then
		if cached == false then return nil end
		return cached[1], cached[2], cached[3], cached[4]
	end

	local c = p.Character
	if not c then
		aliveCache[p] = false
		return nil
	end

	local h = c:FindFirstChildOfClass("Humanoid")
	local root = c:FindFirstChild("HumanoidRootPart")
	local head = c:FindFirstChild("Head") or root
	if not h or h.Health <= 0 or not root or not head then
		aliveCache[p] = false
		return nil
	end

	local aimPart = (CFG.AimPart == "HumanoidRootPart") and root or head
	local entry = { c, root, head, aimPart }
	aliveCache[p] = entry
	return c, root, head, aimPart
end

local ESP = {}
local function clearESP(p)
	local e = ESP[p]
	if not e then return end
	if e.hl then e.hl:Destroy() end
	if e.bb then e.bb:Destroy() end
	ESP[p] = nil
end

hideAllESP = function()
	for _, e in pairs(ESP) do
		if e.hl then
			e.hl.Enabled = false
			e.hl.Adornee = nil
		end
		if e.bb then
			e.bb.Enabled = false
			e.bb.Adornee = nil
		end
		e.lastAdornee = nil
		e.lastBest = nil
		e.lastText = ""
	end
end

local function ensureESP(p)
	if p == LP or ESP[p] then return end
	local hl = Instance.new("Highlight")
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.FillTransparency = 0.28
	hl.OutlineTransparency = 0.08
	hl.FillColor = CFG.Col
	hl.OutlineColor = CFG.Outline
	hl.Enabled = false
	hl.Parent = Gui

	local bb = Instance.new("BillboardGui")
	bb.AlwaysOnTop = true
	bb.Size = UDim2.new(0, 140, 0, 22)
	bb.StudsOffset = Vector3.new(0, 1.4, 0)
	bb.Enabled = false
	bb.Parent = Gui

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.Parent = bb

	local lblGrad = Instance.new("UIGradient")
	lblGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, CFG.AccentBlue),
		ColorSequenceKeypoint.new(1, CFG.AccentPurple),
	})
	lblGrad.Parent = lbl

	local lblStroke = Instance.new("UIStroke")
	lblStroke.Thickness = 1
	lblStroke.Color = Color3.fromRGB(16, 14, 34)
	lblStroke.Transparency = 0.2
	lblStroke.Parent = lbl

	ESP[p] = {
		hl = hl,
		bb = bb,
		lbl = lbl,
		lastAdornee = nil,
		lastBest = nil,
		lastText = "",
	}
end

for _, p in ipairs(Players:GetPlayers()) do ensureESP(p) end
table.insert(conns, Players.PlayerAdded:Connect(ensureESP))
table.insert(conns, Players.PlayerRemoving:Connect(clearESP))

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true
local filterList = table.create(2)

local function predictAimPos(origin, part, root)
	local basePos = part.Position
	local delta = basePos - origin
	local distSq = delta.Magnitude * delta.Magnitude
	local speed = CFG.ProjectileSpeed
	if speed <= 0 or distSq <= 0.0025 then
		return basePos, math.sqrt(distSq)
	end

	local vel = root.AssemblyLinearVelocity
	local lead = CFG.PredictionLead
	local dist = math.sqrt(distSq)
	local t1 = (dist / speed) * lead
	local predicted = basePos + vel * t1
	local t2 = ((predicted - origin).Magnitude / speed) * lead
	predicted = basePos + vel * t2
	return predicted, (predicted - origin).Magnitude
end

local lastVpX, lastVpY = -1, -1
local centerX, centerY = 0, 0

local function updateCenter(cam)
	local vp = cam.ViewportSize
	if vp.X ~= lastVpX or vp.Y ~= lastVpY then
		lastVpX, lastVpY = vp.X, vp.Y
		centerX, centerY = vp.X * 0.5, vp.Y * 0.5
	end
end

local function isSolidHit(hit, targetChar)
	if not hit then return false end
	if targetChar and hit.Instance:IsDescendantOf(targetChar) then return false end
	if hit.Instance.Transparency >= 0.9 or not hit.Instance.CanCollide then
		return false
	end
	return true
end

local function hasLOS(cam, targetChar, aimPos, origin, lookVec, myHead)
	if CFG.IgnoreLOS then return true end
	local delta = aimPos - origin
	local dist = delta.Magnitude
	if dist <= 0.05 or dist > CFG.MaxDist then return false end
	if lookVec:Dot(delta / dist) < CFG.MinForwardDot then return false end

	filterList[1] = LP.Character
	filterList[2] = cam
	rayParams.FilterDescendantsInstances = filterList

	local hitCam = workspace:Raycast(origin, delta, rayParams)
	if not isSolidHit(hitCam, targetChar) then return true end

	if myHead then
		local hOrigin = myHead.Position
		local hDelta = aimPos - hOrigin
		local hDist = hDelta.Magnitude
		if hDist > 0.05 then
			local hitHead = workspace:Raycast(hOrigin, hDelta, rayParams)
			if not isSolidHit(hitHead, targetChar) then
				return true
			end
		end
	end
	return false
end

local function resolveSafeCameraCFrame(cam, myHead, desired)
	if not CFG.ThirdPersonSafeCam or not myHead then
		return desired
	end
	local pivot = myHead.Position + Vector3.new(0, 0.35, 0)
	local toCam = desired.Position - pivot
	local dist = toCam.Magnitude
	local isFirstPerson = (cam.CFrame.Position - pivot).Magnitude < 1.25
	if isFirstPerson or dist <= 0.2 then
		return desired
	end

	filterList[1] = LP.Character
	filterList[2] = cam
	rayParams.FilterDescendantsInstances = filterList

	local hit = workspace:Raycast(pivot, toCam, rayParams)
	if hit and isSolidHit(hit, nil) then
		local safeDist = math.max(0.6, (hit.Position - pivot).Magnitude - 0.35)
		local safePos = pivot + toCam.Unit * safeDist
		return CFrame.lookAt(safePos, desired.Position)
	end
	return desired
end

local function getBestTarget(cam, myHead)
	updateCenter(cam)
	local camCf = cam.CFrame
	local origin = camCf.Position
	local lookVec = camCf.LookVector
	local maxDist = CFG.MaxDist
	local maxDistSq = maxDist * maxDist
	local fovRadius = CFG.FovRadius

	local best = nil
	local bestScore = math.huge

	for _, p in ipairs(Players:GetPlayers()) do
		if isRival(p) then
			local c, root, head, aimPart = getAlive(p)
			if c then
				local rawDelta = aimPart.Position - origin
				local rawDistSq = rawDelta.X * rawDelta.X + rawDelta.Y * rawDelta.Y + rawDelta.Z * rawDelta.Z
				if rawDistSq <= maxDistSq * 1.35 then
					local aimPos, dist = predictAimPos(origin, aimPart, root)
					if dist <= maxDist then
						local sp, onScreen = cam:WorldToViewportPoint(aimPos)
						if onScreen and sp.Z > 0 then
							local dx = sp.X - centerX
							local dy = sp.Y - centerY
							local screenDist = math.sqrt(dx * dx + dy * dy)
							if screenDist <= fovRadius and hasLOS(cam, c, aimPos, origin, lookVec, myHead) then
								local score = screenDist + (dist * 0.15)
								if score < bestScore then
									bestScore = score
									best = {
										player = p,
										character = c,
										root = root,
										head = head,
										aimPos = aimPos,
										dist = dist,
										screenDist = screenDist,
									}
								end
							end
						end
					end
				end
			end
		end
	end

	return best
end

local cachedTarget = nil
local lastShot = 0
local scanAccum = 0
local espAccum = 0

local function updateESP(cam, myRoot, bestPlayer)
	local maxDist = CFG.MaxDist
	if not CFG.ESP then
		hideAllESP()
		return
	end

	for p, e in pairs(ESP) do
		local show = false
		local c, root, head = nil, nil, nil
		if isRival(p) then
			c, root, head = getAlive(p)
			if c then
				local dist = myRoot and (root.Position - myRoot.Position).Magnitude or 0
				if dist <= maxDist then
					local pos, onScreen = cam:WorldToViewportPoint(head.Position)
					if onScreen and pos.Z > 0 then
						show = true
						local isBest = (bestPlayer == p)
						if e.lastAdornee ~= c then
							e.hl.Adornee = c
							e.lastAdornee = c
						end
						if e.lastBest ~= isBest then
							e.hl.FillColor = isBest and CFG.AccentPurple or CFG.Col
							e.hl.OutlineColor = isBest and CFG.TextSoft or CFG.Outline
							e.lastBest = isBest
						end
						e.hl.Enabled = true

						if e.bb.Adornee ~= head then
							e.bb.Adornee = head
						end
						e.bb.Enabled = true

						local txt = string.format("%s [%.0fm]", p.DisplayName, dist)
						if e.lastText ~= txt then
							e.lbl.Text = txt
							e.lastText = txt
						end
					end
				end
			end
		end

		if not show then
			if e.hl.Enabled then e.hl.Enabled = false end
			if e.lastAdornee ~= nil then
				e.hl.Adornee = nil
				e.lastAdornee = nil
				e.lastBest = nil
			end
			if e.bb.Enabled then e.bb.Enabled = false end
			if e.bb.Adornee ~= nil then e.bb.Adornee = nil end
			e.lastText = ""
		end
	end
end

local canMouseClick = (type(mouse1press) == "function" and type(mouse1release) == "function")
local mouseHeld = false
local fireLockUntil = 0

local function triggerFire(tool)
	if not tool then return end
	fireLockUntil = os.clock() + 0.08
	pcall(function() tool:Activate() end)
	if CFG.ForceMouseClick and canMouseClick then
		pcall(mouse1press)
		mouseHeld = true
		task.delay(0.035, function()
			if mouseHeld then
				mouseHeld = false
				pcall(mouse1release)
			end
		end)
	end
end

local function isTargetAlignedForAuto(cam, target, myHead)
	if not cam or not target or not target.aimPos then return false end
	if not target.player or not target.player.Parent then return false end

	local sp, onScreen = cam:WorldToViewportPoint(target.aimPos)
	if not onScreen or sp.Z <= 0 then return false end
	updateCenter(cam)

	local dx = sp.X - centerX
	local dy = sp.Y - centerY
	if math.sqrt(dx * dx + dy * dy) > CFG.CrosshairGatePx then return false end

	if not CFG.IgnoreLOS then
		local origin = cam.CFrame.Position
		local lookVec = cam.CFrame.LookVector
		if not hasLOS(cam, target.character, target.aimPos, origin, lookVec, myHead) then
			return false
		end
	end

	return true
end

table.insert(conns, RunService.Heartbeat:Connect(function()
	if not CFG.AutoShoot then
		if mouseHeld and canMouseClick then
			mouseHeld = false
			pcall(mouse1release)
		end
		return
	end

	local now = os.clock()
	if (now - lastShot) < CFG.FireCooldown then return end

	local cam = workspace.CurrentCamera
	local myChar, _, myHead = getAlive(LP)
	local tool = myChar and myChar:FindFirstChildOfClass("Tool")
	if not tool then
		if mouseHeld and canMouseClick then
			mouseHeld = false
			pcall(mouse1release)
		end
		return
	end

	if cachedTarget and isTargetAlignedForAuto(cam, cachedTarget, myHead) then
		lastShot = now
		triggerFire(tool)
	elseif mouseHeld and canMouseClick then
		mouseHeld = false
		pcall(mouse1release)
	end
end))

table.insert(conns, RunService.RenderStepped:Connect(function(dt)
	local cam = workspace.CurrentCamera
	if not cam then return end

	table.clear(aliveCache)
	local _, myRoot, myHead = getAlive(LP)

	local activeScan = CFG.FpsBoost and CFG.FpsBoostTargetInterval or CFG.TargetScanInterval
	local idleScan = CFG.FpsBoost and CFG.FpsBoostIdleInterval or CFG.IdleScanInterval
	local espInterval = CFG.FpsBoost
