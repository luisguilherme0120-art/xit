local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer

local THEME = {
	Neon = Color3.fromRGB(0, 174, 255),
	NeonSoft = Color3.fromRGB(145, 226, 255),
	NeonDeep = Color3.fromRGB(10, 42, 74),
	BgTop = Color3.fromRGB(14, 22, 36),
	BgBottom = Color3.fromRGB(8, 12, 20),
	CardOff = Color3.fromRGB(21, 31, 46),
	CardOn = Color3.fromRGB(16, 56, 92),
	Text = Color3.fromRGB(235, 245, 255),
	Muted = Color3.fromRGB(156, 184, 210),
	OffBg = Color3.fromRGB(54, 20, 28),
	OffFg = Color3.fromRGB(255, 145, 155),
}

local CFG = {
	ESP = true,
	RivalOnly = true,
	Dist = true,
	MaxDist = 600,
	MinForwardDot = 0.05,
	FullScreenArea = true, -- cobre a tela inteira para reagir na hora
	AutoShoot = false,
	FPSBoost = false,
}

pcall(function()
	RunService:UnbindFromRenderStep("XitMobileAim")
	RunService:UnbindFromRenderStep("BandidoFastAim")
	RunService:UnbindFromRenderStep("BandidoCamAssist")
end)

local GuiParent = (gethui and gethui()) or CoreGui
local oldGui = GuiParent:FindFirstChild("BandidoDanca_Gui")
if oldGui then
	oldGui:Destroy()
end

-- ================= UI AZUL (bandido não dança dança) =================
local Gui = Instance.new("ScreenGui")
Gui.Name = "BandidoDanca_Gui"
Gui.ResetOnSpawn = false
Gui.Parent = GuiParent

local function round(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = inst
	return c
end

local function stroke(inst, col, th)
	local s = Instance.new("UIStroke")
	s.Color = col
	s.Thickness = th or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

-- Botão pequeno OFF / ON (arrastável)
local QuickAutoBtn = Instance.new("TextButton")
QuickAutoBtn.Name = "QuickAutoOffOn"
QuickAutoBtn.Size = UDim2.new(0, 56, 0, 28)
QuickAutoBtn.Position = UDim2.new(0.5, -28, 0.78, 0)
QuickAutoBtn.Font = Enum.Font.GothamBold
QuickAutoBtn.TextSize = 11
QuickAutoBtn.Text = "OFF"
QuickAutoBtn.Active = true
QuickAutoBtn.Draggable = true
QuickAutoBtn.Parent = Gui
round(QuickAutoBtn, 7)
local QuickStroke = stroke(QuickAutoBtn, THEME.OffFg, 1.2)

-- Botão MENU (arrastável)
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "MenuToggle"
ToggleBtn.Size = UDim2.new(0, 82, 0, 32)
ToggleBtn.Position = UDim2.new(0, 12, 0.5, -16)
ToggleBtn.BackgroundColor3 = THEME.BgTop
ToggleBtn.TextColor3 = THEME.NeonSoft
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 11
ToggleBtn.Text = "MENU"
ToggleBtn.Active = true
ToggleBtn.Draggable = true
ToggleBtn.Parent = Gui
round(ToggleBtn, 8)
stroke(ToggleBtn, THEME.Neon, 1.2)

-- Janela principal
local Main = Instance.new("Frame")
Main.Name = "MainPanel"
Main.Size = UDim2.new(0, 246, 0, 268)
Main.Position = UDim2.new(0, 104, 0.5, -134)
Main.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Main.BorderSizePixel = 0
Main.Visible = false
Main.Active = true
Main.Draggable = true
Main.Parent = Gui
round(Main, 12)
stroke(Main, THEME.Neon, 1.4)

local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, THEME.BgTop),
	ColorSequenceKeypoint.new(1, THEME.BgBottom),
})
grad.Rotation = 90
grad.Parent = Main

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, -16, 0, 42)
Header.Position = UDim2.new(0, 8, 0, 6)
Header.BackgroundColor3 = THEME.NeonDeep
Header.BackgroundTransparency = 0.35
Header.BorderSizePixel = 0
Header.Parent = Main
round(Header, 9)
stroke(Header, Color3.fromRGB(45, 130, 210), 1)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -14, 0, 22)
Title.Position = UDim2.new(0, 7, 0, 3)
Title.BackgroundTransparency = 1
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Text = "bandido não dança dança"
Title.TextColor3 = THEME.NeonSoft
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 13
Title.Parent = Header

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(1, -14, 0, 16)
StatusLbl.Position = UDim2.new(0, 7, 0, 22)
StatusLbl.BackgroundTransparency = 1
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.Text = "Tela cheia | Auto: OFF"
StatusLbl.TextColor3 = THEME.Muted
StatusLbl.Font = Enum.Font.GothamMedium
StatusLbl.TextSize = 10
StatusLbl.Parent = Header

local List = Instance.new("Frame")
List.Size = UDim2.new(1, -16, 1, -60)
List.Position = UDim2.new(0, 8, 0, 54)
List.BackgroundTransparency = 1
List.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 6)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = List

local function syncAutoBtn()
	local on = CFG.AutoShoot
	QuickAutoBtn.Text = on and "ON" or "OFF"
	QuickAutoBtn.BackgroundColor3 = on and THEME.CardOn or THEME.OffBg
	QuickAutoBtn.TextColor3 = on and THEME.NeonSoft or THEME.OffFg
	QuickStroke.Color = on and THEME.Neon or THEME.OffFg
end

QuickAutoBtn.MouseButton1Click:Connect(function()
	CFG.AutoShoot = not CFG.AutoShoot
	syncAutoBtn()
end)

ToggleBtn.MouseButton1Click:Connect(function()
	Main.Visible = not Main.Visible
end)

local function addToggle(key, labelText, order)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.LayoutOrder = order
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.Parent = List
	round(btn, 8)
	local s = stroke(btn, THEME.CardOff, 1)

	local function refresh()
		local active = CFG[key]
		btn.Text = string.format("%s  •  %s", labelText, active and "ON" or "OFF")
		btn.BackgroundColor3 = active and THEME.CardOn or THEME.CardOff
		btn.TextColor3 = active and THEME.NeonSoft or THEME.Muted
		s.Color = active and THEME.Neon or Color3.fromRGB(40, 56, 76)
	end

	btn.MouseButton1Click:Connect(function()
		CFG[key] = not CFG[key]
		refresh()
	end)
	refresh()
end

addToggle("ESP", "ESP Rival Neon", 1)
addToggle("RivalOnly", "Filtro Rival", 2)
addToggle("Dist", "Distância", 3)
addToggle("FullScreenArea", "Área Tela Cheia", 4)
addToggle("FPSBoost", "FPS Boost", 5)
syncAutoBtn()

-- ================= FILTRO DE RIVAL =================
local function getRoleTag(player)
	local char = player.Character
	local bp = player:FindFirstChildOfClass("Backpack")
	local function scan(box)
		if not box then return nil end
		for _, item in ipairs(box:GetChildren()) do
			if item:IsA("Tool") then
				local n = string.lower(item.Name)
				if string.find(n, "knife") or string.find(n, "faca") or string.find(n, "murder") then
					return "murder"
				end
				if string.find(n, "gun") or string.find(n, "revolver") or string.find(n, "sheriff") or string.find(n, "pistol") then
					return "sheriff"
				end
			end
		end
		return nil
	end
	return scan(char) or scan(bp)
end

local function isRival(player)
	if not player or player == LP then return false end
	if not CFG.RivalOnly then return true end

	if LP.Team and player.Team then
		return LP.Team ~= player.Team
	end

	local myRole = getRoleTag(LP)
	local theirRole = getRoleTag(player)
	if myRole and theirRole then
		return myRole ~= theirRole
	end

	return true
end

local function getAliveParts(player)
	local char = player.Character
	if not char then return nil, nil, nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	local head = char:FindFirstChild("Head") or root
	if not hum or hum.Health <= 0 or not root or not head then
		return nil, nil, nil
	end
	return char, root, head
end

-- ================= ESP NEON AZUL =================
local ESP = {}

local function clearESP(player)
	local e = ESP[player]
	if not e then return end
	if e.highlight then e.highlight:Destroy() end
	if e.billboard then e.billboard:Destroy() end
	ESP[player] = nil
end

local function ensureESP(player)
	if player == LP or ESP[player] then return end

	local hl = Instance.new("Highlight")
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.FillTransparency = 0.25
	hl.OutlineTransparency = 0
	hl.FillColor = THEME.Neon
	hl.OutlineColor = THEME.NeonSoft
	hl.Enabled = false
	hl.Parent = Gui

	local bb = Instance.new("BillboardGui")
	bb.AlwaysOnTop = true
	bb.Size = UDim2.new(0, 150, 0, 26)
	bb.StudsOffset = Vector3.new(0, 3.2, 0)
	bb.Enabled = false
	bb.Parent = Gui

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextStrokeTransparency = 0.15
	lbl.TextColor3 = THEME.NeonSoft
	lbl.Parent = bb

	ESP[player] = { highlight = hl, billboard = bb, label = lbl }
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
		savedLighting = { GlobalShadows = Lighting.GlobalShadows, FogEnd = Lighting.FogEnd }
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

-- ================= AUTO SHOOT INSTANTÂNEO (TELA INTEIRA, SEM PUXAR) =================
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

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

local function findInstantRival(cam)
	local view = cam.ViewportSize
	local bestPlayer, bestDist = nil, math.huge

	for _, p in ipairs(Players:GetPlayers()) do
		if isRival(p) then
			local _, root, head = getAliveParts(p)
			if root and head then
				local pos, onScreen = cam:WorldToViewportPoint(head.Position)
				local insideScreen = onScreen and pos.Z > 0 and pos.X >= 0 and pos.X <= view.X and pos.Y >= 0 and pos.Y <= view.Y
				if (CFG.FullScreenArea and insideScreen) or insideScreen then
					if hasClearLOS(cam, head) then
						local dist3D = (root.Position - cam.CFrame.Position).Magnitude
						if dist3D < bestDist then
							bestDist = dist3D
							bestPlayer = p
						end
					end
				end
			end
		end
	end

	return bestPlayer
end

RunService.Heartbeat:Connect(function()
	local cam = workspace.CurrentCamera
	if not cam then return end

	if not CFG.AutoShoot then
		StatusLbl.Text = "Tela cheia | Auto: OFF"
		return
	end

	local myChar = getAliveParts(LP)
	local tool = myChar and myChar:FindFirstChildOfClass("Tool")
	if not myChar or not tool then
		StatusLbl.Text = "Sem arma | Auto: ON"
		return
	end

	local rival = findInstantRival(cam)
	if rival then
		StatusLbl.Text = "Rival: " .. rival.DisplayName .. " | INSTA"
		pcall(function()
			tool:Activate()
		end)
	else
		StatusLbl.Text = "Aguardando rival | Auto: ON"
	end
end)

-- ESP Neon azul constante
RunService.RenderStepped:Connect(function()
	local cam = workspace.CurrentCamera
	if not cam then return end
	setFPSBoost(CFG.FPSBoost)

	local _, myRoot = getAliveParts(LP)

	for p, o in pairs(ESP) do
		local show = false
		local char, root = getAliveParts(p)

		if CFG.ESP and isRival(p) and char and root then
			local dist = myRoot and (root.Position - myRoot.Position).Magnitude or 0
			if dist <= CFG.MaxDist then
				local pos, onScreen = cam:WorldToViewportPoint(root.Position)
				if onScreen and pos.Z > 0 then
					show = true
					o.highlight.Adornee = char
					o.highlight.Enabled = true
					o.highlight.FillColor = THEME.Neon
					o.highlight.OutlineColor = THEME.NeonSoft

					o.billboard.Adornee = root
					o.billboard.Enabled = true
					o.label.Text = CFG.Dist and string.format("%s [%.0fm]", p.DisplayName, dist) or p.DisplayName
					o.label.TextColor3 = THEME.NeonSoft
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
