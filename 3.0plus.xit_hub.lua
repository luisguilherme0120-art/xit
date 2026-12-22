local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer
local HAS_DRAWING = (type(Drawing) == "table") and (type(Drawing.new) == "function")

local CFG = {
	ESP = true,
	TeamCheck = true,
	Box = true,
	Dist = true,
	MaxDist = 800,
	Aimbot = false,
	AimFOV = 280,
	AimSmooth = 0.65,
	AutoShoot = false,
	TriggerDelay = 0,
	HitboxRadius = 48,
	FPSBoost = false,
	Col = Color3.fromRGB(0, 255, 140),
	AimCol = Color3.fromRGB(255, 80, 80),
}

-- Evita duplicar GUI em reexecuções
local GuiParent = (gethui and gethui()) or CoreGui
local oldGui = GuiParent:FindFirstChild("XitHub_Gui")
if oldGui then
	oldGui:Destroy()
end

-- ================= MENU PRINCIPAL + JANELA LATERAL =================
local Gui = Instance.new("ScreenGui")
Gui.Name = "XitHub_Gui"
Gui.ResetOnSpawn = false
Gui.Parent = GuiParent

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "MobileToggle"
ToggleBtn.Size = UDim2.new(0, 84, 0, 34)
ToggleBtn.Position = UDim2.new(0, 12, 0.5, -17)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(20, 24, 28)
ToggleBtn.TextColor3 = Color3.fromRGB(0, 255, 140)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 12
ToggleBtn.Text = "MENU"
ToggleBtn.Active = true
ToggleBtn.Draggable = true
ToggleBtn.Parent = Gui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 8)

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 236, 0, 310)
Main.Position = UDim2.new(0, 106, 0.5, -155)
Main.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = Gui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(0, 255, 140)
Stroke.Thickness = 1.5
Stroke.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -16, 0, 34)
Title.Position = UDim2.new(0, 8, 0, 6)
Title.BackgroundTransparency = 1
Title.Text = "Xit Hub 3 em 1 (Mobile)"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = Main

local List = Instance.new("Frame")
List.Size = UDim2.new(1, -16, 1, -48)
List.Position = UDim2.new(0, 8, 0, 42)
List.BackgroundTransparency = 1
List.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 6)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = List

ToggleBtn.MouseButton1Click:Connect(function()
	Main.Visible = not Main.Visible
end)

-- Janela lateral do Auto Shoot
local ShootWin = Instance.new("Frame")
ShootWin.Name = "AutoShootWindow"
ShootWin.Size = UDim2.new(0, 204, 0, 136)
ShootWin.Position = UDim2.new(0, 352, 0.5, -68)
ShootWin.BackgroundColor3 = Color3.fromRGB(18, 21, 26)
ShootWin.BorderSizePixel = 0
ShootWin.Visible = false
ShootWin.Active = true
ShootWin.Draggable = true
ShootWin.Parent = Gui
Instance.new("UICorner", ShootWin).CornerRadius = UDim.new(0, 10)

local ShootStroke = Instance.new("UIStroke")
ShootStroke.Color = Color3.fromRGB(255, 80, 80)
ShootStroke.Thickness = 1.5
ShootStroke.Parent = ShootWin

local ShootTitle = Instance.new("TextLabel")
ShootTitle.Size = UDim2.new(1, -42, 0, 30)
ShootTitle.Position = UDim2.new(0, 10, 0, 4)
ShootTitle.BackgroundTransparency = 1
ShootTitle.TextXAlignment = Enum.TextXAlignment.Left
ShootTitle.Text = "Auto Shoot"
ShootTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
ShootTitle.Font = Enum.Font.GothamBold
ShootTitle.TextSize = 13
ShootTitle.Parent = ShootWin

local CloseShootBtn = Instance.new("TextButton")
CloseShootBtn.Size = UDim2.new(0, 28, 0, 28)
CloseShootBtn.Position = UDim2.new(1, -34, 0, 5)
CloseShootBtn.BackgroundColor3 = Color3.fromRGB(55, 24, 28)
CloseShootBtn.TextColor3 = Color3.fromRGB(255, 120, 120)
CloseShootBtn.Font = Enum.Font.GothamBold
CloseShootBtn.TextSize = 13
CloseShootBtn.Text = "X"
CloseShootBtn.Parent = ShootWin
Instance.new("UICorner", CloseShootBtn).CornerRadius = UDim.new(0, 6)

local ShootStateBtn = Instance.new("TextButton")
ShootStateBtn.Size = UDim2.new(1, -20, 0, 38)
ShootStateBtn.Position = UDim2.new(0, 10, 0, 44)
ShootStateBtn.Font = Enum.Font.GothamBold
ShootStateBtn.TextSize = 12
ShootStateBtn.Parent = ShootWin
Instance.new("UICorner", ShootStateBtn).CornerRadius = UDim.new(0, 7)

local ShootInfo = Instance.new("TextLabel")
ShootInfo.Size = UDim2.new(1, -20, 0, 36)
ShootInfo.Position = UDim2.new(0, 10, 0, 90)
ShootInfo.BackgroundTransparency = 1
ShootInfo.TextWrapped = true
ShootInfo.Text = "Sem delay (Tool:Activate)"
ShootInfo.TextColor3 = Color3.fromRGB(185, 195, 205)
ShootInfo.Font = Enum.Font.Gotham
ShootInfo.TextSize = 11
ShootInfo.Parent = ShootWin

local refreshAutoShootUI

local function setAutoShoot(state)
	CFG.AutoShoot = state
	if refreshAutoShootUI then
		refreshAutoShootUI()
	end
end

CloseShootBtn.MouseButton1Click:Connect(function()
	setAutoShoot(false)
	ShootWin.Visible = false
end)

ShootStateBtn.MouseButton1Click:Connect(function()
	setAutoShoot(not CFG.AutoShoot)
end)

local function addToggle(key, labelText, order)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 36)
	btn.LayoutOrder = order
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 12
	btn.Parent = List
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

	local function refresh()
		local active = CFG[key]
		btn.Text = string.format("%s: %s", labelText, active and "ON" or "OFF")
		btn.BackgroundColor3 = active and Color3.fromRGB(24, 52, 40) or Color3.fromRGB(34, 38, 46)
		btn.TextColor3 = active and Color3.fromRGB(0, 255, 140) or Color3.fromRGB(210, 215, 220)
	end

	btn.MouseButton1Click:Connect(function()
		CFG[key] = not CFG[key]
		refresh()
	end)

	refresh()
end

addToggle("ESP", "ESP", 1)
addToggle("Aimbot", "Aimbot (Auto)", 2)

local AutoShootBtn = Instance.new("TextButton")
AutoShootBtn.Size = UDim2.new(1, 0, 0, 36)
AutoShootBtn.LayoutOrder = 3
AutoShootBtn.Font = Enum.Font.GothamBold
AutoShootBtn.TextSize = 12
AutoShootBtn.Parent = List
Instance.new("UICorner", AutoShootBtn).CornerRadius = UDim.new(0, 7)

refreshAutoShootUI = function()
	local active = CFG.AutoShoot
	AutoShootBtn.Text = active and "Auto Shoot: ON" or "Auto Shoot"
	AutoShootBtn.BackgroundColor3 = active and Color3.fromRGB(66, 26, 30) or Color3.fromRGB(34, 38, 46)
	AutoShootBtn.TextColor3 = active and Color3.fromRGB(255, 110, 110) or Color3.fromRGB(230, 235, 240)

	ShootStateBtn.Text = active and "ATIVADO (Desativar)" or "DESATIVADO (Ativar)"
	ShootStateBtn.BackgroundColor3 = active and Color3.fromRGB(32, 92, 58) or Color3.fromRGB(78, 30, 34)
	ShootStateBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
end

AutoShootBtn.MouseButton1Click:Connect(function()
	ShootWin.Visible = not ShootWin.Visible
	if ShootWin.Visible then
		setAutoShoot(true)
	end
end)

refreshAutoShootUI()

addToggle("TeamCheck", "Team Check", 4)
addToggle("Box", "Box", 5)
addToggle("Dist", "Distância", 6)
addToggle("FPSBoost", "FPS Boost", 7)

-- Indicador central de mira
local AimDot = Instance.new("Frame")
AimDot.Size = UDim2.new(0, 12, 0, 12)
AimDot.AnchorPoint = Vector2.new(0.5, 0.5)
AimDot.Position = UDim2.new(0.5, 0, 0.5, 0)
AimDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
AimDot.BackgroundTransparency = 0.55
AimDot.BorderSizePixel = 0
AimDot.Parent = Gui
Instance.new("UICorner", AimDot).CornerRadius = UDim.new(1, 0)

-- ================= ESP (1 ENTRADA POR JOGADOR) =================
local ESP = {}

local function clearESP(player)
	local entry = ESP[player]
	if not entry then return end
	if entry.highlight then entry.highlight:Destroy() end
	if entry.billboard then entry.billboard:Destroy() end
	if entry.box then pcall(function() entry.box:Remove() end) end
	ESP[player] = nil
end

local function ensureESP(player)
	if player == LP or ESP[player] then return end

	local highlight = Instance.new("Highlight")
	highlight.Name = "XitHL_" .. player.Name
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.FillTransparency = 0.72
	highlight.OutlineTransparency = 0
	highlight.FillColor = CFG.Col
	highlight.OutlineColor = CFG.Col
	highlight.Enabled = false
	highlight.Parent = Gui

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "XitESP_" .. player.Name
	billboard.AlwaysOnTop = true
	billboard.Size = UDim2.new(0, 150, 0, 30)
	billboard.StudsOffset = Vector3.new(0, 3.3, 0)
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

	local box = nil
	if HAS_DRAWING then
		box = Drawing.new("Square")
		box.Thickness = 1.5
		box.Filled = false
		box.Visible = false
		box.Color = CFG.Col
	end

	ESP[player] = {
		highlight = highlight,
		billboard = billboard,
		label = label,
		box = box,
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

-- ================= MIRA / AUTO SHOOT SEM DELAY =================
local function isEnemy(player)
	if not player or player == LP then return false end
	if CFG.TeamCheck and LP.Team and player.Team and player.Team == LP.Team then
		return false
	end
	return true
end

local function getBestAimPart(cam)
	local bestPart = nil
	local bestDist = CFG.AimFOV
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)

	for _, p in ipairs(Players:GetPlayers()) do
		if isEnemy(p) then
			local char = p.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local part = char and (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
			if hum and hum.Health > 0 and part then
				local dist3D = (part.Position - cam.CFrame.Position).Magnitude
				if dist3D <= CFG.MaxDist then
					local pos, onScreen = cam:WorldToViewportPoint(part.Position)
					if onScreen and pos.Z > 0 then
						local dist2D = (Vector2.new(pos.X, pos.Y) - center).Magnitude
						if dist2D < bestDist then
							bestDist = dist2D
							bestPart = part
						end
					end
				end
			end
		end
	end

	return bestPart
end

local function getQuickEnemy(cam)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { LP.Character }

	local hit = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * CFG.MaxDist, params)
	if hit and hit.Instance then
		local model = hit.Instance:FindFirstAncestorOfClass("Model")
		local p = model and Players:GetPlayerFromCharacter(model)
		local hum = model and model:FindFirstChildOfClass("Humanoid")
		if isEnemy(p) and hum and hum.Health > 0 then
			return p
		end
	end

	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	for _, p in ipairs(Players:GetPlayers()) do
		if isEnemy(p) then
			local char = p.Character
			local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if root and hum and hum.Health > 0 then
				local dist3D = (root.Position - cam.CFrame.Position).Magnitude
				if dist3D <= CFG.MaxDist then
					local pos, onScreen = cam:WorldToViewportPoint(root.Position)
					if onScreen and pos.Z > 0 then
						local dist2D = (Vector2.new(pos.X, pos.Y) - center).Magnitude
						if dist2D <= CFG.HitboxRadius then
							return p
						end
					end
				end
			end
		end
	end

	return nil
end

local lastShot = 0
local function fireInstantMobile()
	if CFG.TriggerDelay > 0 and (os.clock() - lastShot) < CFG.TriggerDelay then
		return
	end
	lastShot = os.clock()

	local char = LP.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if not tool then return end

	pcall(function()
		tool:Activate()
	end)
end

-- ================= AIMBOT (PRIORIDADE APÓS A CÂMARA) =================
pcall(function() RunService:UnbindFromRenderStep("XitMobileAim") end)
RunService:BindToRenderStep("XitMobileAim", Enum.RenderPriority.Camera.Value + 1, function()
	if not CFG.Aimbot then return end
	local cam = workspace.CurrentCamera
	if not cam then return end

	local target = getBestAimPart(cam)
	if not target then return end

	local desired = CFrame.lookAt(cam.CFrame.Position, target.Position)
	cam.CFrame = cam.CFrame:Lerp(desired, math.clamp(CFG.AimSmooth, 0.1, 1))
end)

-- ================= AUTO SHOOT (SEM DELAY NO HEARTBEAT) =================
local currentAimed = nil

RunService.Heartbeat:Connect(function()
	local cam = workspace.CurrentCamera
	if not cam or not CFG.AutoShoot then
		currentAimed = nil
		return
	end

	local aimed = getQuickEnemy(cam)
	currentAimed = aimed

	if aimed then
		AimDot.BackgroundColor3 = CFG.AimCol
		AimDot.BackgroundTransparency = 0.05
		ShootInfo.Text = "PEGOU: " .. aimed.DisplayName
		fireInstantMobile()
	else
		AimDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		AimDot.BackgroundTransparency = 0.65
		ShootInfo.Text = "SEM DELAY - mirando..."
	end
end)

-- ================= ESP + FPS BOOST (RENDERSTEPPED) =================
RunService.RenderStepped:Connect(function()
	local cam = workspace.CurrentCamera
	if not cam then return end

	setFPSBoost(CFG.FPSBoost)

	if not CFG.AutoShoot then
		AimDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		AimDot.BackgroundTransparency = 0.65
		ShootInfo.Text = "Desativado"
	end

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
					local color = (currentAimed == p) and CFG.AimCol or CFG.Col

					o.highlight.Adornee = char
					o.highlight.Enabled = CFG.Box
					o.highlight.FillColor = color
					o.highlight.OutlineColor = color

					o.billboard.Adornee = root
					o.billboard.Enabled = true
					o.label.Text = CFG.Dist and string.format("%s [%.0fm]", p.DisplayName, dist) or p.DisplayName
					o.label.TextColor3 = color

					if o.box then
						local sizeY = math.clamp(2200 / math.max(pos.Z, 1), 24, 240)
						local sizeX = sizeY * 0.6
						o.box.Visible = CFG.Box
						o.box.Size = Vector2.new(sizeX, sizeY)
						o.box.Position = Vector2.new(pos.X - sizeX * 0.5, pos.Y - sizeY * 0.5)
						o.box.Color = color
					end
				end
			end
		end

		if not show then
			o.highlight.Enabled = false
			o.highlight.Adornee = nil
			o.billboard.Enabled = false
			o.billboard.Adornee = nil
			if o.box then
				o.box.Visible = false
			end
		end
	end
end)
