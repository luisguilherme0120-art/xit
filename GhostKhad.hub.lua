local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer

local CFG = {
	ESP = true,
	RivalOnly = true,
	MaxDist = 450,
	MinForwardDot = 0.45,
	FovRadius = 180, -- raio em pixels a partir do centro da tela
	AimPart = "Head", -- "Head" ou "HumanoidRootPart"
	ProjectileSpeed = 0, -- 0 = hitscan; > 0 ativa predição balística (studs/s)
	PredictionLead = 1.0, -- multiplicador da estimativa de tempo de voo
	AimAssist = false, -- soft lock suave na câmera (client)
	AimSmooth = 14, -- intensidade por segundo (usando deltaTime)
	FireCooldown = 0.14, -- evita spam cego em cada Heartbeat
	AutoShoot = false,
	-- Paleta sofisticada: azul royal/cobalto com roxo violeta
	Col = Color3.fromRGB(68, 92, 255),
	Outline = Color3.fromRGB(168, 128, 255),
	AccentBlue = Color3.fromRGB(52, 118, 255),
	AccentPurple = Color3.fromRGB(154, 88, 255),
	TextSoft = Color3.fromRGB(224, 214, 255),
	OffBgA = Color3.fromRGB(22, 20, 42),
	OffBgB = Color3.fromRGB(42, 24, 64),
	OnBgA = Color3.fromRGB(24, 58, 148),
	OnBgB = Color3.fromRGB(98, 52, 196),
	-- Ajustes de pacing para mobile
	TargetScanInterval = 0, -- 0 = todo frame (zero delay na mira e no AutoShoot)
	EspUpdateInterval = 0.05, -- 20 atualizações/s no texto/Highlight (economiza CPU/GPU no mobile)
}

local GuiParent = (gethui and gethui()) or CoreGui
local oldGui = GuiParent:FindFirstChild("GhostKhad_Gui")
if oldGui then oldGui:Destroy() end

local Gui = Instance.new("ScreenGui")
Gui.Name = "GhostKhad_Gui"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.Parent = GuiParent

local QuickBtn = Instance.new("TextButton")
QuickBtn.Name = "QuickAutoOffOn"
QuickBtn.Size = UDim2.new(0, 74, 0, 32)
QuickBtn.Position = UDim2.new(0.82, 0, 0.56, 0)
QuickBtn.Font = Enum.Font.GothamBold
QuickBtn.TextSize = 11
QuickBtn.Text = "OFF"
QuickBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
QuickBtn.TextColor3 = CFG.TextSoft
QuickBtn.Active = true
QuickBtn.Draggable = true
QuickBtn.Parent = Gui
Instance.new("UICorner", QuickBtn).CornerRadius = UDim.new(0, 8)

local btnGrad = Instance.new("UIGradient")
btnGrad.Rotation = 135
btnGrad.Parent = QuickBtn

local btnStroke = Instance.new("UIStroke")
btnStroke.Thickness = 1.15
btnStroke.Transparency = 0.25
btnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
btnStroke.Parent = QuickBtn

local strokeGrad = Instance.new("UIGradient")
strokeGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, CFG.AccentBlue),
	ColorSequenceKeypoint.new(1, CFG.AccentPurple),
})
strokeGrad.Parent = btnStroke

local function syncBtn()
	local on = CFG.AutoShoot
	QuickBtn.Text = on and "ON" or "OFF"
	btnGrad.Color = on
		and ColorSequence.new({
			ColorSequenceKeypoint.new(0, CFG.OnBgA),
			ColorSequenceKeypoint.new(1, CFG.OnBgB),
		})
		or ColorSequence.new({
			ColorSequenceKeypoint.new(0, CFG.OffBgA),
			ColorSequenceKeypoint.new(1, CFG.OffBgB),
		})
	QuickBtn.TextColor3 = on and Color3.fromRGB(232, 238, 255) or CFG.Outline
	btnStroke.Transparency = on and 0.08 or 0.42
end
syncBtn()

local conns = {}
table.insert(conns, QuickBtn.MouseButton1Click:Connect(function()
	CFG.AutoShoot = not CFG.AutoShoot
	syncBtn()
end))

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
		return cached or nil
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

local function unpackAlive(p)
	local entry = aliveCache[p]
	if entry == false then return nil end
	if not entry then
		local c, root, head, aimPart = getAlive(p)
		if not c then return nil end
		return c, root, head, aimPart
	end
	return entry[1], entry[2], entry[3], entry[4]
end

local ESP = {}
local function clearESP(p)
	local e = ESP[p]
	if not e then return end
	if e.hl then e.hl:Destroy() end
	if e.bb then e.bb:Destroy() end
	ESP[p] = nil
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
	bb.Size = UDim2.new(0, 150, 0, 24)
	bb.StudsOffset = Vector3.new(0, 1.4, 0)
	bb.Enabled = false
	bb.Parent = Gui

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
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

local function hasLOS(cam, targetChar, aimPos, origin, lookVec)
	local delta = aimPos - origin
	local dist = delta.Magnitude
	local maxDist = CFG.MaxDist
	if dist <= 0.05 or dist > maxDist then return false end
	if lookVec:Dot(delta / dist) < CFG.MinForwardDot then return false end

	filterList[1] = LP.Character
	filterList[2] = cam
	rayParams.FilterDescendantsInstances = filterList

	local hit = workspace:Raycast(origin, delta, rayParams)
	return (not hit) or hit.Instance:IsDescendantOf(targetChar)
end

local function getBestTarget(cam)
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
			local c, root, head, aimPart = unpackAlive(p)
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
							if screenDist <= fovRadius and hasLOS(cam, c, aimPos, origin, lookVec) then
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
	local espEnabled = CFG.ESP

	for p, e in pairs(ESP) do
		local show = false
		local c, root, head = nil, nil, nil
		if espEnabled and isRival(p) then
			c, root, head = unpackAlive(p)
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

table.insert(conns, RunService.Heartbeat:Connect(function()
	if not CFG.AutoShoot then return end
	local now = os.clock()
	if (now - lastShot) < CFG.FireCooldown then return end

	table.clear(aliveCache)
	local cam = workspace.CurrentCamera
	local myChar = unpackAlive(LP)
	local tool = myChar and myChar:FindFirstChildOfClass("Tool")
	if not cam or not myChar or not tool then return end

	if cachedTarget then
		lastShot = now
		pcall(function() tool:Activate() end)
	end
end))

table.insert(conns, RunService.RenderStepped:Connect(function(dt)
	local cam = workspace.CurrentCamera
	if not cam then return end

	table.clear(aliveCache)
	local _, myRoot = unpackAlive(LP)

	if CFG.AimAssist or CFG.AutoShoot then
		scanAccum = 0
		cachedTarget = getBestTarget(cam)
	else
		local interval = (CFG.TargetScanInterval > 0) and CFG.TargetScanInterval or 0.08
		scanAccum += dt
		if scanAccum >= interval then
			scanAccum = 0
			cachedTarget = getBestTarget(cam)
		end
	end

	if CFG.AimAssist and cachedTarget then
		local target = cachedTarget
		if target.player.Parent and target.aimPos then
			local origin = cam.CFrame.Position
			local desired = CFrame.lookAt(origin, target.aimPos)
			local alpha = math.clamp(dt * CFG.AimSmooth, 0, 1)
			cam.CFrame = cam.CFrame:Lerp(desired, alpha)
		else
			cachedTarget = nil
		end
	end

	espAccum += dt
	if espAccum >= CFG.EspUpdateInterval then
		espAccum = 0
		local bestPlayer = cachedTarget and cachedTarget.player or nil
		updateESP(cam, myRoot, bestPlayer)
	end
end))
