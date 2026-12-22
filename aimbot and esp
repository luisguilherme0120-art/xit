local Players, RunService = game:GetService("Players"), game:GetService("RunService")
local LP = Players.LocalPlayer
local CFG = { On = true, Team = true, Box = true, Dist = true, Max = 800, Col = Color3.fromRGB(0,255,140) }
local HAS_D = type(Drawing) == "table" and type(Drawing.new) == "function"

local Gui = Instance.new("ScreenGui", (gethui and gethui()) or game:GetService("CoreGui"))
Gui.ResetOnSpawn, Gui.IgnoreGuiInset = false, true

local Btn = Instance.new("TextButton", Gui)
Btn.Size, Btn.Position = UDim2.new(0,96,0,32), UDim2.new(0,10,0.5,0)
Btn.Text, Btn.Active, Btn.Draggable = "ESP: ON", true, true
Btn.BackgroundColor3, Btn.TextColor3 = Color3.fromRGB(20,24,28), CFG.Col
Instance.new("UICorner", Btn).CornerRadius = UDim.new(0,8)
Btn.MouseButton1Click:Connect(function()
	CFG.On = not CFG.On
	Btn.Text = CFG.On and "ESP: ON" or "ESP: OFF"
end)

local ESP = {}
local function make(p)
	if p == LP or ESP[p] then return end
	local ok, box, lbl
	if HAS_D then
		ok = pcall(function()
			box = Drawing.new("Square"); box.Thickness, box.Filled, box.Color = 1.5, false, CFG.Col
			lbl = Drawing.new("Text"); lbl.Size, lbl.Center, lbl.Outline, lbl.Color = 13, true, true, Color3.new(1,1,1)
		end)
	end
	if not ok then
		box = Instance.new("Frame", Gui); box.BackgroundTransparency, box.BorderSizePixel = 1, 0
		Instance.new("UIStroke", box).Color = CFG.Col
		lbl = Instance.new("TextLabel", Gui); lbl.BackgroundTransparency, lbl.AnchorPoint = 1, Vector2.new(0.5,1)
		lbl.Size, lbl.TextSize, lbl.TextColor3, lbl.TextStrokeTransparency = UDim2.new(0,200,0,18), 11, Color3.new(1,1,1), 0.3
	end
	ESP[p] = { b = box, l = lbl, d = ok }
end

local function hide(o)
	o.b.Visible, o.l.Visible = false, false
end

local function drop(p)
	local o = ESP[p]; if not o then return end
	pcall(function() if o.d then o.b:Remove(); o.l:Remove() else o.b:Destroy(); o.l:Destroy() end end)
	ESP[p] = nil
end

for _, p in ipairs(Players:GetPlayers()) do make(p) end
Players.PlayerAdded:Connect(make)
Players.PlayerRemoving:Connect(drop)

RunService.RenderStepped:Connect(function()
	local cam = workspace.CurrentCamera
	local root0 = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	local orig = root0 and root0.Position or (cam and cam.CFrame.Position)
	for p, o in pairs(ESP) do
		local c = p.Character
		local r, h, hum = c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChild("Head"), c and c:FindFirstChildOfClass("Humanoid")
		local team = CFG.Team and p.Team and p.Team == LP.Team
		local dist = (r and orig) and (orig - r.Position).Magnitude or 9e9
		local pos, vis = cam and r and cam:WorldToViewportPoint(r.Position)
		if not CFG.On or not r or not h or not hum or hum.Health <= 0 or team or dist > CFG.Max or not vis or pos.Z <= 0 then
			hide(o)
		else
			local top = cam:WorldToViewportPoint((h.CFrame * CFrame.new(0,0.7,0)).Position)
			local bot = cam:WorldToViewportPoint((r.CFrame * CFrame.new(0,-3,0)).Position)
			local ht = math.clamp(math.abs(bot.Y - top.Y), 12, 600)
			local wd = ht * 0.55
			local x, y = pos.X - wd * 0.5, top.Y
			o.b.Visible = CFG.Box
			if CFG.Box then
				if o.d then o.b.Size, o.b.Position = Vector2.new(wd,ht), Vector2.new(x,y)
				else o.b.Size, o.b.Position = UDim2.fromOffset(wd,ht), UDim2.fromOffset(x,y) end
			end
			o.l.Visible = CFG.Dist
			if CFG.Dist then
				local txt = string.format("%s [%.0fm]", p.DisplayName, dist)
				if o.d then o.l.Text, o.l.Position = txt, Vector2.new(pos.X, y - 4)
				else o.l.Text, o.l.Position = txt, UDim2.fromOffset(pos.X, y - 4) end
			end
		end
	end
end)
