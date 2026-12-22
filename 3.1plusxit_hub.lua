local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer

local THEME = {
	Accent = Color3.fromRGB(0, 170, 255),
	AccentSoft = Color3.fromRGB(140, 220, 255),
	PanelBg = Color3.fromRGB(13, 19, 28),
	BtnOffBg = Color3.fromRGB(24, 32, 44),
	BtnOnBg = Color3.fromRGB(18, 48, 76),
	TextMuted = Color3.fromRGB(185, 208, 228),
	Alert = Color3.fromRGB(255, 80, 80),
	AlertSoft = Color3.fromRGB(255, 190, 190),
	AlertBg = Color3.fromRGB(58, 22, 28),
}

local CFG = {
	ESP = true,
	TeamCheck = true,
	Dist = true,
	MaxDist = 800,
	MinForwardDot = 0.55,
	AutoShoot = false,
	HitboxRadius = 26,
	StickTime = 0.08,
	FPSBoost = false,
	Col = THEME.Accent,
	AimCol = THEME.Alert,
}

pcall(function()
	RunService:UnbindFromRenderStep("XitMobileAim")
end)

local GuiParent = (gethui and gethui()) or CoreGui
local oldGui = GuiParent:FindFirstChild("XitHub_Gui")
if oldGui then
	oldGui:Destroy()
end

-- ================= GUI AZUL + BOTÃO PEQUENO OFF/ON =================
local Gui = Instance.new("ScreenGui")
Gui.Name = "XitHub_Gui"
Gui.ResetOnSpawn = false
Gui.Parent = GuiParent

local QuickAutoBtn = Instance.new("TextButton")
QuickAutoBtn.Name = "QuickAutoOffOn"
QuickAutoBtn.Size = UDim2.new(0, 56, 0, 28)
QuickAutoBtn.Position = UDim2.new(0.5, -28, 0.78, 0)
QuickAutoBtn.BackgroundColor3 = THEME.AlertBg
QuickAutoBtn.TextColor3 = THEME.AlertSoft
QuickAutoBtn.Font = Enum.Font.GothamBold
QuickAutoBtn.TextSize = 11
QuickAutoBtn.Text = "OFF"
QuickAutoBtn.Active = true
QuickAutoBtn.Draggable = true
QuickAutoBtn.Parent = Gui
Instance.new("UICorner", QuickAutoBtn).CornerRadius = UDim.new(0, 6)
local QuickStroke = Instance.new("UIStroke", QuickAutoBtn)
QuickStroke.Thickness = 1
QuickStroke.Color = THEME.Alert

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "MobileToggle"
ToggleBtn.Size = UDim2.new(0, 74, 0, 30)
ToggleBtn.Position = UDim2.new(0, 12, 0.5, -15)
ToggleBtn.BackgroundColor3 = THEME.PanelBg
ToggleBtn.TextColor3 = THEME.Accent
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 11
ToggleBtn.Text = "MENU"
ToggleBtn.Active = true
ToggleBtn.Draggable = true
ToggleBtn.Parent = Gui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 7)
Instance.new("UIStroke", ToggleBtn).Color = THEME.Accent

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 216, 0, 228)
Main.Position = UDim2.new(0, 96, 0.5, -114)
Main.BackgroundColor3 = THEME.PanelBg
Main.BorderSizePixel = 0
Main.Visible = false
Main.Active = true
Main.Draggable = true
Main.Parent = Gui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", Main).Color = THEME.Accent

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -16, 0, 30)
Title.Position = UDim2.new(0, 8, 0, 4)
Title.BackgroundTransparency = 1
Title.Text = "khadija xit"
Title.TextColor3 = THEME.AccentSoft
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = Main

local List = Instance.new("Frame")
List.Size = UDim2.new(1, -16, 1, -42)
List.Position = UDim2.new(0, 8, 0, 36)
List.BackgroundTransparency = 1
List.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 6)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = List

local function syncAutoUI()
	local on = CFG.AutoShoot
	QuickAutoBtn.Text = on and "ON" or "OFF"
	QuickAutoBtn.BackgroundColor3 = on and THEME.BtnOnBg or THEME.AlertBg
	QuickAutoBtn.TextColor3 = on and THEME.AccentSoft or THEME.AlertSoft
	QuickStroke.Color = on and THEME.Accent or THEME.Alert
end

QuickAutoBtn.MouseButton1Click:Connect(function()
	CFG.AutoShoot = not CFG.AutoShoot
	syncAutoUI()
end)

ToggleBtn.MouseButton1Click:Connect(function()
	Main.Visible = not Main.Visible
end)

local function addToggle(key, labelText, order)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.LayoutOrder = order
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 12
	btn.Parent = List
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

	local function refresh()
		local active = CFG[key]
		btn.Text = string.format("%s: %s", labelText, active and "ON" or "OFF")
		btn.BackgroundColor3 = active and THEME.BtnOnBg or THEME.BtnOffBg
		btn.TextColor3 = active and THEME.AccentSoft or THEME.TextMuted
	end

	btn.MouseButton1Click:Connect(function()
		CFG[key] = not CFG[key]
		refresh()
	end)

	refresh()
end

addToggle("ESP", "ESP Neon", 1)
addToggle("TeamCheck", "Team Check", 2)
addToggle("Dist", "Distância", 3)
addToggle("FPSBoost", "FPS Boost", 4)
syncAutoUI()

-- ================= ESP NEON AZUL =================
local ESP = {}

local function clearESP(player)
	local entry = ESP[player]
	if not entry then return end
	if entry.highlight then entry.highlight:Destroy() end
	if entry.billboard then entry.billboard:Destroy() end
	ESP[player] = nil
end

local function ensureESP(player)
	if player == LP or ESP[player] then return end

	local highlight = Instance.new("Highlight")
	highlight.Name = "KhadijaHL_" .. player.Name
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.FillTransparency = 0.25
	highlight.OutlineTransparency = 0
	highlight.FillColor = CFG.Col
	highlight.OutlineColor = THEME.AccentSoft
	highlight.Enabled = false
	highlight.Parent = Gui

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "KhadijaESP_" .. player.Name
	billboard.AlwaysOnTop = true
	billboard.Size = UDim2.new(0, 150, 0, 28)
	billboard.StudsOffset = Vector3.new(0, 3.2, 0)
	billboard.Enabled = false
	billboard.Parent = Gui

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 12
	label.TextStrokeTransparency = 0.15
	label.TextColor3 = CFG.Col
	label.Parent = billboard

	ESP[player] = {
		highlight = highlight,
		billboard = billboard,
		label = label,
	}
end

for _, p in ipairs(Players:GetPlayers()) do
	if p ~= LP then ensureESP(p) end
end
Players.PlayerAdded:Connect(ensureESP)
Players.PlayerRemoving:Connect(clearESP)

-- ================= FPS BOOST =================
local fpsApplied = false
local savedLighting = {}

local function setFPSBoost(enabled)
	if enabled and not fpsApplied then
		savedLighting = {
			GlobalShadows = Lighting.GlobalShadows,
			FogEnd = Lighting.FogEnd,
		}
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 1e6
		for _, v in ipairs(workspace:GetDescendants()) do
			if v:IsA("BasePart") then
				v.Material = Enum.Material.SmoothPlastic
				v.Reflectance = 0
			elseif v:IsA("Decal") or v:IsA("Texture") then
				v.Transparency = 1
			end
		end
		fpsApplied = true
	elseif not enabled and fpsApplied then
		Lighting.GlobalShadows = savedLighting.GlobalShadows or true
		Lighting.FogEnd = savedLighting.FogEnd or 100000
		fpsApplied = false
	end
end

-- ================= AUTO SHOOT PRECISO (SEM PUXAR TELA) =================
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local function isEnemy(player)
	if not player or player == LP then return false end
	if CFG.TeamCheck and LP.Team and player.Team and player.Team == LP.Team then
		return false
	end
	return true
end

local function getEquippedTool()
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not hum or hum.Health <= 0 then return nil end
	return char:FindFirstChildOfClass("Tool")
end

local function hasClearLOS(cam, part)
	local origin = cam.CFrame.Position
	local delta = part.Position - origin
	local dist = delta.Magnitude
	if dist <= 0.05 or dist > CFG.MaxDist then return false end
	if cam.CFrame.LookVector:Dot(delta / dist) < CFG.MinForwardDot then return false end

	rayParams.FilterDescendantsInstances = { LP.Character, cam }
	local hit = workspace:Raycast(origin, delta, rayParams)
	if not hit then return true end
	return hit.Instance:IsDescendantOf(part.Parent)
end

local lockedPlayer = nil
local lockedUntil = 0
local currentAimed = nil

local function pickTarget(cam)
	local now = os.clock()

	if lockedPlayer and now < lockedUntil and isEnemy(lockedPlayer) then
		local char = lockedPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local part = char and (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
		if hum and hum.Health > 0 and part and hasClearLOS(cam, part) then
			local pos, onScreen = cam:WorldToViewportPoint(part.Position)
			if onScreen and pos.Z > 0 then
				local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
				if (Vector2.new(pos.X, pos.Y) - center).Magnitude <= (CFG.HitboxRadius * 1.35) then
					return lockedPlayer, part
				end
			end
		end
	end

	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local bestPlayer, bestPart, bestScore = nil, nil, math.huge

	for _, p in ipairs(Players:GetPlayers()) do
		if isEnemy(p) then
			local char = p.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local part = char and (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
			if hum and hum.Health > 0 and part then
				local pos, onScreen = cam:WorldToViewportPoint(part.Position)
				if onScreen and pos.Z > 0 then
					local dist2D = (Vector2.new(pos.X, pos.Y) - center).Magnitude
					if dist2D <= CFG.HitboxRadius and hasClearLOS(cam, part) then
						local dist3D = (part.Position - cam.CFrame.Position).Magnitude
						local score = dist2D + (dist3D * 0.12)
						if score < bestScore then
							bestScore = score
							bestPlayer = p
							bestPart = part
						end
					end
				end
			end
		end
	end

	if bestPlayer then
		lockedPlayer = bestPlayer
		lockedUntil = now + CFG.StickTime
	else
		lockedPlayer = nil
	end

	return bestPlayer, bestPart
end

local lastToolRef = nil
RunService.Heartbeat:Connect(function()
	if not CFG.AutoShoot then
		currentAimed = nil
		lockedPlayer = nil
		return
	end

	local cam = workspace.CurrentCamera
	local tool = getEquippedTool()
	if not cam or not tool then
		currentAimed = nil
		return
	end

	local targetPlayer = pickTarget(cam)
	currentAimed = targetPlayer

	if targetPlayer then
		lastToolRef = tool
		pcall(function()
			tool:Activate()
		end)
	elseif lastToolRef and lastToolRef.Parent ~= LP.Character then
		lastToolRef = nil
	end
end)

-- ================= ESP NEON + FPS BOOST =================
RunService.RenderStepped:Connect(function()
	local cam = workspace.CurrentCamera
	if not cam then return end

	setFPSBoost(CFG.FPSBoost)

	local myChar = LP.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

	for p, o in pairs(ESP) do
		local show = false
		local char = p.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")

		if CFG.ESP and isEnemy(p) and char and root and hum and hum.Health > 0 then
			local dist = myRoot and (root.Position - myRoot.Position).Magnitude or 0
			if dist <= CFG.MaxDist then
				local pos, onScreen = cam:WorldToViewportPoint(root.Position)
				if onScreen and pos.Z > 0 then
					show = true
					local isTarget = (currentAimed == p)
					local color = isTarget and CFG.AimCol or CFG.Col

					o.highlight.Adornee = char
					o.highlight.Enabled = true
					o.highlight.FillColor = color
					o.highlight.OutlineColor = isTarget and THEME.AlertSoft or THEME.AccentSoft

					o.billboard.Adornee = root
					o.billboard.Enabled = true
					o.label.Text = CFG.Dist and string.format("%s [%.0fm]", p.DisplayName, dist) or p.DisplayName
					o.label.TextColor3 = color
				end
			end
		end

		if not show then
			o.highlight.Enabled = false
			o.highlight.Adornee = nil
			o.billboard.Enabled = false
			o.billboard.Adornee = nil
		end
	end
end)
