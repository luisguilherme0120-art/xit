local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer
local HAS_D = type(Drawing) == "table" and type(Drawing.new) == "function"

local CFG = {
    MenuKey = Enum.KeyCode.RightShift,
    ESP = true,
    TeamCheck = true,
    Box = true,
    Dist = true,
    MaxDist = 800,
    Aimbot = false,
    AimFOV = 150,
    AimSmooth = 0.25,
    FPSBoost = false,
    Col = Color3.fromRGB(0, 255, 140)
}

-- ================= MENU =================
local GuiParent = (gethui and gethui()) or CoreGui
local Gui = Instance.new("ScreenGui")
Gui.Name = "XitHub_Gui"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.Parent = GuiParent

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 210, 0, 260)
Main.Position = UDim2.new(0, 15, 0.35, 0)
Main.BackgroundColor3 = Color3.fromRGB(20, 24, 28)
Main.Active = true
Main.Draggable = true
Main.Parent = Gui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 8)

local Stroke = Instance.new("UIStroke")
Stroke.Color = CFG.Col
Stroke.Thickness = 1
Stroke.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 32)
Title.BackgroundTransparency = 1
Title.Text = "Xit Hub 3 em 1 (RightShift)"
Title.TextColor3 = CFG.Col
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.Parent = Main

local function addToggle(label, key, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -20, 0, 28)
    b.Position = UDim2.new(0, 10, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(32, 38, 44)
    b.TextColor3 = CFG[key] and CFG.Col or Color3.fromRGB(200, 200, 200)
    b.Font = Enum.Font.Gotham
    b.TextSize = 12
    b.Text = label .. ": " .. (CFG[key] and "ON" or "OFF")
    b.Parent = Main
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

    b.MouseButton1Click:Connect(function()
        CFG[key] = not CFG[key]
        b.Text = label .. ": " .. (CFG[key] and "ON" or "OFF")
        b.TextColor3 = CFG[key] and CFG.Col or Color3.fromRGB(200, 200, 200)
        if callback then callback(CFG[key]) end
    end)
end

-- ================= MÓDULO 3: FPS BOOST =================
local fpsApplied = false
local function applyFPSBoost()
    if fpsApplied then return end
    fpsApplied = true
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") then
                v.Material = Enum.Material.SmoothPlastic
                v.Reflectance = 0
            elseif v:IsA("Decal") or v:IsA("Texture") then
                v.Transparency = 1
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
                v.Enabled = false
            end
        end
    end)
end

addToggle("ESP", "ESP", 40)
addToggle("Aimbot (Segure RMB)", "Aimbot", 74)
addToggle("Team Check", "TeamCheck", 108)
addToggle("Box", "Box", 142)
addToggle("Distância", "Dist", 176)
addToggle("FPS Boost", "FPSBoost", 210, function(state)
    if state then applyFPSBoost() end
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == CFG.MenuKey then
        Main.Visible = not Main.Visible
    end
end)

-- ================= MÓDULO 1: ESP =================
local ESP = {}

local function makeESP(p)
    if p == LP or ESP[p] then return end
    local ok, box, lbl = false, nil, nil

    if HAS_D then
        ok = pcall(function()
            box = Drawing.new("Square")
            box.Thickness = 1.5
            box.Filled = false
            box.Color = CFG.Col
            box.Visible = false

            lbl = Drawing.new("Text")
            lbl.Size = 13
            lbl.Center = true
            lbl.Outline = true
            lbl.Color = Color3.new(1, 1, 1)
            lbl.Visible = false
        end)
    end

    if not ok then
        box = Instance.new("Frame")
        box.BackgroundTransparency = 1
        box.BorderSizePixel = 0
        box.Visible = false
        box.Parent = Gui

        local s = Instance.new("UIStroke")
        s.Color = CFG.Col
        s.Thickness = 1.5
        s.Parent = box

        lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1
        lbl.AnchorPoint = Vector2.new(0.5, 1)
        lbl.Size = UDim2.new(0, 200, 0, 18)
        lbl.TextSize = 12
        lbl.Font = Enum.Font.GothamBold
        lbl.TextColor3 = Color3.new(1, 1, 1)
        lbl.TextStrokeTransparency = 0.3
        lbl.Visible = false
        lbl.Parent = Gui
    end

    ESP[p] = { b = box, l = lbl, d = ok }
end

local function hideESP(o)
    o.b.Visible = false
    o.l.Visible = false
end

local function dropESP(p)
    local o = ESP[p]
    if not o then return end
    pcall(function()
        if o.d then
            o.b:Remove()
            o.l:Remove()
        else
            o.b:Destroy()
            o.l:Destroy()
        end
    end)
    ESP[p] = nil
end

for _, p in ipairs(Players:GetPlayers()) do makeESP(p) end
Players.PlayerAdded:Connect(makeESP)
Players.PlayerRemoving:Connect(dropESP)

-- ================= MÓDULO 2: AIMBOT =================
local function getClosestTarget(cam)
    local closest = nil
    local shortestDist = CFG.AimFOV
    local mousePos = UserInputService:GetMouseLocation()

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and (not CFG.TeamCheck or p.Team ~= LP.Team) then
            local char = p.Character
            local head = char and char:FindFirstChild("Head")
            local hum = char and char:FindFirstChildOfClass("Humanoid")

            if head and hum and hum.Health > 0 then
                local screenPos, onScreen = cam:WorldToViewportPoint(head.Position)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                    if dist < shortestDist then
                        shortestDist = dist
                        closest = head
                    end
                end
            end
        end
    end
    return closest
end

-- ================= LOOP PRINCIPAL =================
RunService.RenderStepped:Connect(function()
    local cam = workspace.CurrentCamera
    if not cam then return end

    -- Aimbot (ativa enquanto segura botão direito)
    if CFG.Aimbot and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local target = getClosestTarget(cam)
        if target then
            local targetCF = CFrame.new(cam.CFrame.Position, target.Position)
            cam.CFrame = cam.CFrame:Lerp(targetCF, CFG.AimSmooth)
        end
    end

    -- ESP
    local myChar = LP.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

    for p, o in pairs(ESP) do
        local show = false
        if CFG.ESP and p ~= LP and (not CFG.TeamCheck or p.Team ~= LP.Team) then
            local char = p.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")

            if root and hum and hum.Health > 0 then
                local dist = myRoot and (root.Position - myRoot.Position).Magnitude or (root.Position - cam.CFrame.Position).Magnitude
                if dist <= CFG.MaxDist then
                    local pos, onScreen = cam:WorldToViewportPoint(root.Position)
                    if onScreen then
                        local top = cam:WorldToViewportPoint(root.Position + Vector3.new(0, 2.5, 0))
                        local bot = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
                        local h = math.max(10, math.abs(bot.Y - top.Y))
                        local w = h * 0.6

                        if o.d then
                            if CFG.Box then
                                o.b.Size = Vector2.new(w, h)
                                o.b.Position = Vector2.new(pos.X - w / 2, top.Y)
                                o.b.Color = CFG.Col
                                o.b.Visible = true
                            else
                                o.b.Visible = false
                            end

                            if CFG.Dist then
                                o.l.Text = string.format("%s [%.0fm]", p.Name, dist)
                                o.l.Position = Vector2.new(pos.X, top.Y - 16)
                                o.l.Visible = true
                            else
                                o.l.Visible = false
                            end
                        else
                            if CFG.Box then
                                o.b.Size = UDim2.new(0, w, 0, h)
                                o.b.Position = UDim2.new(0, pos.X - w / 2, 0, top.Y)
                                o.b.Visible = true
                            else
                                o.b.Visible = false
                            end

                            if CFG.Dist then
                                o.l.Text = string.format("%s [%.0fm]", p.Name, dist)
                                o.l.Position = UDim2.new(0, pos.X, 0, top.Y - 2)
                                o.l.Visible = true
                            else
                                o.l.Visible = false
                            end
                        end

                        show = true
                    end
                end
            end
        end

        if not show then
            hideESP(o)
        end
    end
end)
